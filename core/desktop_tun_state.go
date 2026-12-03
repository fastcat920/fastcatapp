package main

import (
	"net"
	"os"
	"runtime"
	"strconv"
	"strings"
	"sync/atomic"

	"github.com/metacubex/mihomo/listener"
	"github.com/metacubex/mihomo/listener/sing_tun"
	"github.com/metacubex/mihomo/log"
)

var desktopTunReadFailed atomic.Bool

func init() {
	switch runtime.GOOS {
	case "darwin", "linux", "windows":
		listener.OnTunReadFailure = handleDesktopTunReadFailure
	}
}

func handleDesktopTunReadFailure(failed *sing_tun.Listener) {
	runLock.Lock()
	if !isRunning || !listener.IsFailedTunCurrent(failed) {
		runLock.Unlock()
		return
	}
	isRunning = false
	desktopTunReadFailed.Store(true)
	stopFastCatStartupWarm()
	stopListeners()
	runLock.Unlock()

	log.Warnln("[TUN] stopped desktop routing after packet reader failure")
	sendMessage(Message{Type: TunReadFailureMessage})
}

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
	return map[string]any{
		"privileged": privileged, "device": device, "up": up, "routeProbe": probe,
		"readFailed": desktopTunReadFailed.Load(),
	}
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
