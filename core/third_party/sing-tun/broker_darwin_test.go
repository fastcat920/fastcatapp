//go:build darwin && !ios

package tun

import (
	"net"
	"net/netip"
	"os"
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
