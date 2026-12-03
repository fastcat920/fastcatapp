package tun

import (
	"errors"
	"os"
	"testing"
	"time"

	"github.com/metacubex/sing-tun/internal/rawfile_darwin"
	"github.com/metacubex/sing-tun/internal/stopfd_darwin"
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

func TestDarwinCloseWakesBlockedBatchRead(t *testing.T) {
	fd, err := openCloseOnExecSocket(unix.AF_INET, unix.SOCK_DGRAM, 0)
	if err != nil {
		t.Fatal(err)
	}
	file := os.NewFile(uintptr(fd), "test socket")
	t.Cleanup(func() { _ = file.Close() })
	if err := unix.Bind(fd, &unix.SockaddrInet4{Addr: [4]byte{127, 0, 0, 1}}); err != nil {
		t.Fatal(err)
	}
	stop, err := stopfd.New()
	if err != nil {
		t.Fatal(err)
	}
	device := &NativeTun{
		tunFd:     fd,
		tunFile:   file,
		batchSize: 1,
		iovecs:    []iovecBuffer{newIovecBuffer(1500)},
		msgHdrs:   make([]rawfile.MsgHdrX, 1),
		stopFd:    stop,
	}
	readDone := make(chan error, 1)
	go func() {
		_, err := device.BatchRead()
		readDone <- err
	}()
	deadline := time.After(time.Second)
	for device.batchReadMu.TryLock() {
		device.batchReadMu.Unlock()
		select {
		case err := <-readDone:
			t.Fatalf("read exited before close: %v", err)
		case <-deadline:
			t.Fatal("reader did not enter the batch read")
		case <-time.After(time.Millisecond):
		}
	}
	closeDone := make(chan error, 1)
	go func() { closeDone <- device.Close() }()
	select {
	case err := <-closeDone:
		if err != nil {
			t.Fatal(err)
		}
	case <-time.After(time.Second):
		t.Fatal("close did not wake the reader")
	}
	if err := <-readDone; !errors.Is(err, os.ErrClosed) {
		t.Fatalf("expected a normal close, got %v", err)
	}
	if _, err := device.BatchRead(); !errors.Is(err, os.ErrClosed) {
		t.Fatalf("unexpected read result after close: %v", err)
	}
	if err := device.Close(); err != nil {
		t.Fatalf("second close: %v", err)
	}
}
