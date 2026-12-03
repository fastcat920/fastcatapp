//go:build darwin && cgo && fastcat_mac_validation

package main

import (
	"context"
	"errors"
	"testing"
	"testing/synctest"
	"time"
)

func TestWaitForRouteRequiresConsecutiveMatches(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		ctx, cancel := context.WithTimeout(t.Context(), time.Second)
		defer cancel()
		samples := []struct {
			device string
			err    error
		}{
			{device: "utun4"},
			{device: "en0"},
			{device: "utun4"},
			{device: "en0"},
			{err: errors.New("temporary route lookup failure")},
			{device: "en0"},
			{device: "en0"},
		}
		calls := 0
		device, err := waitForRoute(ctx, "en0", time.Millisecond, func(context.Context) (string, error) {
			if calls >= len(samples) {
				t.Fatal("continued polling after two consecutive matches")
			}
			sample := samples[calls]
			calls++
			return sample.device, sample.err
		})
		if err != nil || device != "en0" || calls != len(samples) {
			t.Fatalf("got %q, %v after %d lookups; want en0 after %d", device, err, calls, len(samples))
		}
	})
}

func TestWaitForRouteReportsPersistentUnexpectedInterface(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		ctx, cancel := context.WithTimeout(t.Context(), 10*time.Millisecond)
		defer cancel()
		device, err := waitForRoute(ctx, "en0", time.Millisecond, func(context.Context) (string, error) {
			return "utun4", nil
		})
		if err == nil || ctx.Err() != context.DeadlineExceeded || device != "utun4" {
			t.Fatalf("got %q, %v (context %v); want timeout with last interface utun4", device, err, ctx.Err())
		}
	})
}
