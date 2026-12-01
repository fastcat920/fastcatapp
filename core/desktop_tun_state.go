package main

import (
	"net"
	"os"
	"runtime"
	"strconv"
	"strings"

	"github.com/metacubex/mihomo/listener"
)

func desktopTunState() map[string]any {
	privileged := os.Geteuid() == 0
	if runtime.GOOS == "linux" {
		status, _ := os.ReadFile("/proc/self/status")
		privileged = hasNetAdminCapability(string(status))
	}
	device, probe := listener.ActiveTunRoute()
	up := false
	if device != "" {
		iface, err := net.InterfaceByName(device)
		up = err == nil && iface.Flags&net.FlagUp != 0
	}
	return map[string]any{"privileged": privileged, "device": device, "up": up, "routeProbe": probe}
}

func hasNetAdminCapability(status string) bool {
	for _, line := range strings.Split(status, "\n") {
		if mask, ok := strings.CutPrefix(line, "CapEff:"); ok {
			caps, err := strconv.ParseUint(strings.TrimSpace(mask), 16, 64)
			return err == nil && caps&(1<<12) != 0 // CAP_NET_ADMIN
		}
	}
	return false
}
