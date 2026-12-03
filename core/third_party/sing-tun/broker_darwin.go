//go:build darwin && !ios

package tun

import (
	"encoding/binary"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net"
	"net/netip"
	"os"
	"syscall"
	"time"

	"golang.org/x/sys/unix"
)

const brokerPath = "/var/run/com.fastcat.app.tun-helper.sock"
const maxRequestSize = 1 << 20

// Only settings needed to configure the new utun. Its gateways are derived
// from the addresses assigned to that interface, never from another adapter.
type deviceRequest struct {
	Name               string
	MTU                uint32
	AutoRoute          bool
	Inet4, Inet6       []netip.Prefix
	Route4, Route6     []netip.Prefix
	Exclude4, Exclude6 []netip.Prefix
}

func requestFor(o Options) deviceRequest {
	return deviceRequest{o.Name, o.MTU, o.AutoRoute, o.Inet4Address, o.Inet6Address,
		o.Inet4RouteAddress, o.Inet6RouteAddress, o.Inet4RouteExcludeAddress, o.Inet6RouteExcludeAddress}
}

func (r deviceRequest) options() (Options, error) {
	if r.MTU < 576 || r.MTU > 65535 || len(r.Inet4)+len(r.Inet6) == 0 || len(r.Inet4)+len(r.Inet6) > 32 {
		return Options{}, errors.New("invalid interface MTU or address count")
	}
	for _, family := range []struct {
		v4                     bool
		addrs, routes, exclude []netip.Prefix
	}{{true, r.Inet4, r.Route4, r.Exclude4}, {false, r.Inet6, r.Route6, r.Exclude6}} {
		for _, p := range family.addrs {
			ip := p.Addr()
			if !p.IsValid() || ip.Is4() != family.v4 || ip.Is4In6() || !ip.IsGlobalUnicast() || p.Bits() == 0 {
				return Options{}, errors.New("invalid interface address")
			}
		}
		for _, prefixes := range [][]netip.Prefix{family.routes, family.exclude} {
			for _, p := range prefixes {
				if !p.IsValid() || p.Addr().Is4() != family.v4 || p.Addr().Is4In6() {
					return Options{}, errors.New("invalid route prefix")
				}
			}
		}
	}
	return Options{Name: r.Name, MTU: r.MTU, AutoRoute: r.AutoRoute, Inet4Address: r.Inet4, Inet6Address: r.Inet6,
		Inet4RouteAddress: r.Route4, Inet6RouteAddress: r.Route6, Inet4RouteExcludeAddress: r.Exclude4, Inet6RouteExcludeAddress: r.Exclude6}, nil
}

// ServeDarwinTunRequest handles exactly one request on a connection whose
// code signature and parent application have already been verified.
func ServeDarwinTunRequest(c *net.UnixConn) error {
	var size uint32
	if err := binary.Read(c, binary.BigEndian, &size); err != nil {
		return err
	}
	if size == 0 || size > maxRequestSize {
		return errors.New("invalid TUN request size")
	}
	body := make([]byte, size)
	if _, err := io.ReadFull(c, body); err != nil {
		return err
	}
	var r deviceRequest
	if err := json.Unmarshal(body, &r); err != nil {
		return err
	}
	o, err := r.options()
	if err != nil {
		return err
	}
	fd, err := openDarwinTun(o)
	if err != nil {
		return err
	}
	defer unix.Close(fd)
	return handoffDarwinTun(c, fd)
}

// Keep the source descriptor alive until the receiver owns it. On Darwin,
// closing the last external reference while SCM_RIGHTS is in transit can let
// Unix socket garbage collection flush the transferred socket's read side.
func handoffDarwinTun(c *net.UnixConn, fd int) error {
	if _, _, err := c.WriteMsgUnix([]byte{1}, unix.UnixRights(fd), nil); err != nil {
		return err
	}
	var ack [1]byte
	if _, err := io.ReadFull(c, ack[:]); err != nil {
		return err
	}
	if ack[0] != 2 {
		return errors.New("invalid TUN descriptor acknowledgement")
	}
	_, err := c.Write([]byte{2})
	return err
}

func validateDarwinTunSocket(fd int) error {
	// utun is an AF_SYSTEM socket. SO_RCVBUF is not a portable validity
	// check for that socket family and can fail even when the descriptor is
	// ready for packet I/O. The old check caused the client to close the
	// handoff socket before acknowledging ownership, which made launchd log a
	// misleading "broken pipe" while sending the ready byte.
	if _, err := unix.FcntlInt(uintptr(fd), unix.F_GETFD, 0); err != nil {
		return err
	}
	if address, err := unix.Getsockname(fd); err == nil {
		if _, ok := address.(*unix.SockaddrCtl); ok {
			return nil
		}
	}
	// Keep the receive-buffer check for ordinary sockets used by the
	// handoff regression tests and for rejecting a flushed descriptor.
	size, err := unix.GetsockoptInt(fd, unix.SOL_SOCKET, unix.SO_RCVBUF)
	if err != nil {
		return err
	}
	if size <= 0 {
		return errors.New("TUN socket receive buffer is unavailable")
	}
	return nil
}

func requestDarwinTun(o Options) (int, error) {
	conn, err := net.DialTimeout("unix", brokerPath, 3*time.Second)
	if err != nil {
		return -1, fmt.Errorf("connect to FastCat TUN helper: %w", err)
	}
	c := conn.(*net.UnixConn)
	defer c.Close()
	if err = c.SetDeadline(time.Now().Add(15 * time.Second)); err != nil {
		return -1, err
	}
	raw, err := c.SyscallConn()
	if err != nil {
		return -1, err
	}
	var rootPeer bool
	if err = raw.Control(func(fd uintptr) {
		cred, e := unix.GetsockoptXucred(int(fd), unix.SOL_LOCAL, unix.LOCAL_PEERCRED)
		rootPeer = e == nil && cred.Uid == 0
	}); err != nil || !rootPeer {
		return -1, errors.New("invalid FastCat TUN helper credentials")
	}

	body, err := json.Marshal(requestFor(o))
	if err != nil {
		return -1, err
	}
	if len(body) > maxRequestSize {
		return -1, errors.New("TUN configuration is too large")
	}
	if err = binary.Write(c, binary.BigEndian, uint32(len(body))); err != nil {
		return -1, err
	}
	if _, err = c.Write(body); err != nil {
		return -1, err
	}
	fd, err := receiveDarwinTun(c, raw)
	if err != nil {
		return -1, err
	}
	if err = validateDarwinTunSocket(fd); err == nil {
		_, err = c.Write([]byte{2})
	}
	if err == nil {
		var ready [1]byte
		_, err = io.ReadFull(c, ready[:])
		if err == nil && ready[0] != 2 {
			err = errors.New("TUN helper did not confirm handoff")
		}
	}
	if err == nil {
		err = validateDarwinTunSocket(fd)
	}
	if err != nil {
		unix.Close(fd)
		return -1, fmt.Errorf("TUN descriptor handoff: %w", err)
	}
	return fd, nil
}

func receiveDarwinTun(c *net.UnixConn, raw syscall.RawConn) (int, error) {
	var status [1]byte
	control := make([]byte, unix.CmsgSpace(4))
	// On Darwin there is no MSG_CMSG_CLOEXEC. Hold ForkLock only for the
	// nonblocking recvmsg and fcntl, so no subprocess inherits the utun fd.
	fd := -1
	var recvErr error
	err := raw.Read(func(s uintptr) bool {
		syscall.ForkLock.RLock()
		defer syscall.ForkLock.RUnlock()
		n, oob, flags, _, e := unix.Recvmsg(int(s), status[:], control, 0)
		if e == unix.EAGAIN {
			return false
		}
		if e != nil {
			recvErr = e
			return true
		}
		if n != 1 {
			recvErr = io.ErrUnexpectedEOF
			return true
		}
		msgs, e := unix.ParseSocketControlMessage(control[:oob])
		if e != nil {
			recvErr = e
			return true
		}
		for _, msg := range msgs {
			rights, e := unix.ParseUnixRights(&msg)
			if e != nil {
				recvErr = e
				continue
			}
			for _, right := range rights {
				if fd >= 0 {
					unix.Close(right)
					recvErr = errors.New("extra TUN descriptor")
					continue
				}
				fd = right
				_, e = unix.FcntlInt(uintptr(fd), unix.F_SETFD, unix.FD_CLOEXEC)
				if e != nil {
					recvErr = e
				}
			}
		}
		if flags&unix.MSG_CTRUNC != 0 {
			recvErr = errors.New("truncated TUN descriptor")
		}
		return true
	})
	if err == nil {
		err = recvErr
	}
	if err == nil && status[0] == 1 && fd >= 0 {
		return fd, nil
	}
	if fd >= 0 {
		unix.Close(fd)
	}
	if err != nil {
		return -1, err
	}
	if status[0] == 0 {
		detail, _ := io.ReadAll(io.LimitReader(c, 1024))
		return -1, fmt.Errorf("TUN helper: %s", detail)
	}
	return -1, errors.New("invalid FastCat TUN helper response")
}

func init() {
	if os.Geteuid() != 0 {
		acquireDarwinTun = requestDarwinTun
	}
}
