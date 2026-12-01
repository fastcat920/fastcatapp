package tun

import (
	"testing"

	"golang.org/x/sys/unix"
)

func TestDarwinSocketCloseOnExec(t *testing.T) {
	fd, err := openCloseOnExecSocket(unix.AF_UNIX, unix.SOCK_DGRAM, 0)
	if err != nil {
		t.Fatal(err)
	}
	defer unix.Close(fd)
	flags, err := unix.FcntlInt(uintptr(fd), unix.F_GETFD, 0)
	if err != nil {
		t.Fatal(err)
	}
	if flags&unix.FD_CLOEXEC == 0 {
		t.Fatal("socket would be inherited by a child process")
	}
}
