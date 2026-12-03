//go:build darwin && !ios

package tun

import (
	"fmt"
	"io"
	"net"
	"net/netip"
	"os"
	"path/filepath"
	"testing"
	"time"

	"golang.org/x/sys/unix"
)

func TestBrokerDescriptorHandoff(t *testing.T) {
	pair, err := unix.Socketpair(unix.AF_UNIX, unix.SOCK_STREAM, 0)
	if err != nil {
		t.Fatal(err)
	}
	var sockets []*net.UnixConn
	for _, s := range pair {
		f := os.NewFile(uintptr(s), "pair")
		c, err := net.FileConn(f)
		f.Close()
		if err != nil {
			t.Fatal(err)
		}
		defer c.Close()
		c.SetDeadline(time.Now().Add(2 * time.Second))
		sockets = append(sockets, c.(*net.UnixConn))
	}
	r, w, err := os.Pipe()
	if err != nil {
		t.Fatal(err)
	}
	defer w.Close()
	_, _, err = sockets[0].WriteMsgUnix([]byte{1}, unix.UnixRights(int(r.Fd())), nil)
	r.Close()
	if err != nil {
		t.Fatal(err)
	}

	raw, err := sockets[1].SyscallConn()
	if err != nil {
		t.Fatal(err)
	}
	fd, err := receiveDarwinTun(sockets[1], raw)
	if err != nil {
		t.Fatal(err)
	}
	defer unix.Close(fd)
	flags, err := unix.FcntlInt(uintptr(fd), unix.F_GETFD, 0)
	if err != nil || flags&unix.FD_CLOEXEC == 0 {
		t.Fatalf("flags=%x err=%v", flags, err)
	}
	if _, err := w.Write([]byte{42}); err != nil {
		t.Fatal(err)
	}
	var b [1]byte
	if n, err := unix.Read(fd, b[:]); err != nil || n != 1 || b[0] != 42 {
		t.Fatalf("descriptor lost across handoff: n=%d b=%d err=%v", n, b[0], err)
	}
}

func TestBrokerRejectsMismatchedAddressFamily(t *testing.T) {
	r := deviceRequest{Name: "utun7", MTU: 1500, Inet4: []netip.Prefix{netip.MustParsePrefix("198.18.0.1/30")}, Route4: []netip.Prefix{netip.MustParsePrefix("::/0")}}
	if _, err := r.options(); err == nil {
		t.Fatal("accepted IPv6 prefix in IPv4 routes")
	}
}

// A pipe cannot expose Darwin's socket read-side flush during rights delivery.
// Delay reception, then close the source immediately after ACK and prove the
// received UDP socket still accepts packets after the helper connection closes.
func TestBrokerSocketHandoffWaitsForOwnership(t *testing.T) {
	for attempt := 0; attempt < 8; attempt++ {
		t.Run(fmt.Sprint(attempt), func(t *testing.T) {
			dir, err := os.MkdirTemp("/tmp", "fct-")
			if err != nil {
				t.Fatal(err)
			}
			t.Cleanup(func() { os.RemoveAll(dir) })
			listener, err := net.ListenUnix("unix", &net.UnixAddr{Name: filepath.Join(dir, "broker"), Net: "unix"})
			if err != nil {
				t.Fatal(err)
			}
			defer listener.Close()
			source, err := unix.Socket(unix.AF_INET, unix.SOCK_DGRAM, 0)
			if err != nil {
				t.Fatal(err)
			}
			if err = unix.Bind(source, &unix.SockaddrInet4{Addr: [4]byte{127, 0, 0, 1}}); err != nil {
				unix.Close(source)
				t.Fatal(err)
			}
			addr, err := unix.Getsockname(source)
			if err != nil {
				unix.Close(source)
				t.Fatal(err)
			}
			done := make(chan error, 1)
			go func() {
				c, e := listener.AcceptUnix()
				if e == nil {
					c.SetDeadline(time.Now().Add(2 * time.Second))
					e = handoffDarwinTun(c, source)
					unix.Close(source)
					c.Close()
				} else {
					unix.Close(source)
				}
				done <- e
			}()
			c, err := net.DialUnix("unix", nil, listener.Addr().(*net.UnixAddr))
			if err != nil {
				t.Fatal(err)
			}
			defer c.Close()
			c.SetDeadline(time.Now().Add(2 * time.Second))
			time.Sleep(30 * time.Millisecond)
			raw, err := c.SyscallConn()
			if err != nil {
				t.Fatal(err)
			}
			received, err := receiveDarwinTun(c, raw)
			if err != nil {
				t.Fatal(err)
			}
			defer unix.Close(received)
			if err = validateDarwinTunSocket(received); err != nil {
				t.Fatal(err)
			}
			if _, err = c.Write([]byte{2}); err != nil {
				t.Fatal(err)
			}
			var ready [1]byte
			if _, err = io.ReadFull(c, ready[:]); err != nil || ready[0] != 2 {
				t.Fatalf("ready=%v err=%v", ready, err)
			}
			if err = <-done; err != nil {
				t.Fatal(err)
			}
			if err = validateDarwinTunSocket(received); err != nil {
				t.Fatal(err)
			}
			sender, err := net.DialUDP("udp4", nil, &net.UDPAddr{IP: net.IPv4(127, 0, 0, 1), Port: addr.(*unix.SockaddrInet4).Port})
			if err != nil {
				t.Fatal(err)
			}
			defer sender.Close()
			if _, err = sender.Write([]byte{42}); err != nil {
				t.Fatal(err)
			}
			unix.SetNonblock(received, true)
			deadline := time.Now().Add(time.Second)
			for {
				var b [1]byte
				n, _, e := unix.Recvfrom(received, b[:], 0)
				if e == nil {
					if n != 1 || b[0] != 42 {
						t.Fatalf("lost packet: n=%d value=%v", n, b)
					}
					break
				}
				if e != unix.EAGAIN || time.Now().After(deadline) {
					t.Fatal(e)
				}
				time.Sleep(time.Millisecond)
			}
		})
	}
}

func TestBrokerRejectsDeadSocket(t *testing.T) {
	fd, err := unix.Socket(unix.AF_INET, unix.SOCK_DGRAM, 0)
	if err != nil {
		t.Fatal(err)
	}
	defer unix.Close(fd)
	if err = unix.Connect(fd, &unix.SockaddrInet4{Addr: [4]byte{127, 0, 0, 1}, Port: 9}); err != nil {
		t.Fatal(err)
	}
	if err = unix.Shutdown(fd, unix.SHUT_RD); err != nil {
		t.Fatal(err)
	}
	if err = validateDarwinTunSocket(fd); err == nil {
		t.Fatal("accepted flushed receive buffer")
	}
}
