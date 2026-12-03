package tun

import (
	"context"
	"errors"
	"syscall"
	"time"

	E "github.com/metacubex/sing/common/exceptions"
	"github.com/metacubex/sing/common/logger"
)

// A failed virtual adapter cannot be repaired by reading the same handle.
// Back off on transient errors and let the owner replace a failed adapter.
func stopPacketReader(ctx context.Context, err error, log logger.Logger, onFailure func(error)) bool {
	if ctx != nil && ctx.Err() != nil {
		return true
	}
	if errors.Is(err, syscall.EINTR) || errors.Is(err, syscall.EAGAIN) || errors.Is(err, syscall.ENOBUFS) {
		if ctx == nil {
			ctx = context.Background()
		}
		timer := time.NewTimer(20 * time.Millisecond)
		defer timer.Stop()
		select {
		case <-timer.C:
			return false
		case <-ctx.Done():
			return true
		}
	}
	if onFailure != nil {
		onFailure(err)
	} else if !E.IsClosed(err) && log != nil {
		log.Warn("TUN packet reader stopped: ", err)
	}
	return true
}
