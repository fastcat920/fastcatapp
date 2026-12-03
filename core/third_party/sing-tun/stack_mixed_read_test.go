//go:build with_gvisor

package tun

import (
	"context"
	"errors"
	"syscall"
	"testing"

	"github.com/metacubex/sing/common/logger"
)

func TestMixedInvalidHandleStopsBatchRead(t *testing.T) {
	device := &invalidPacketHandle{memoryTun: newMemoryTun()}
	var reported error
	mixed := &Mixed{System: &System{
		ctx: context.Background(), mtu: 1500, logger: logger.NOP(),
		onPacketReadFailure: func(err error) { reported = err },
	}}
	mixed.batchLoopDarwin(invalidBatchHandle{device})
	if device.readCount != 1 || !errors.Is(reported, syscall.EBADF) {
		t.Fatalf("read count %d, reported error %v", device.readCount, reported)
	}
}
