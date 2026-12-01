//go:build darwin && !ios && cgo

package main

import (
	"net"
	"os"
	"testing"

	"golang.org/x/sys/unix"
)

// An arbitrary local process reaching the socket must be rejected before the
// broker attempts to read a request or touch a system interface.
func TestRejectsUnsignedPeer(t *testing.T) {
	pair, err := unix.Socketpair(unix.AF_UNIX, unix.SOCK_STREAM, 0)
	if err != nil {
		t.Fatal(err)
	}
	defer unix.Close(pair[0])
	f := os.NewFile(uintptr(pair[1]), "untrusted")
	c, err := net.FileConn(f)
	f.Close()
	if err != nil {
		t.Fatal(err)
	}
	defer c.Close()
	if err := serve(c.(*net.UnixConn)); err == nil || err.Error() != "FastCat core signature or parent application not authorized" {
		t.Fatalf("unexpected admission result %v", err)
	}
}
