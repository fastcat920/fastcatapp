//go:build darwin && cgo && fastcat_mac_validation

package main

/*
#cgo LDFLAGS: -framework Security -framework CoreFoundation
#include <launch.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <unistd.h>
#include <stdlib.h>
#include <Security/Security.h>
static int activated(void) {
	int *fds = NULL; size_t n = 0;
	if (launch_activate_socket("Control", &fds, &n) != 0 || n != 1) return -1;
	int fd = fds[0]; free(fds); return fd;
}
static int trustedPeer(int fd) {
	pid_t pid; socklen_t n=sizeof(pid);
	if (getsockopt(fd,SOL_LOCAL,LOCAL_PEERPID,&pid,&n)) return 0;
	CFNumberRef number=CFNumberCreate(NULL,kCFNumberIntType,&pid);
	const void *keys[]={kSecGuestAttributePid}, *values[]={number};
	CFDictionaryRef attrs=CFDictionaryCreate(NULL,keys,values,1,&kCFTypeDictionaryKeyCallBacks,&kCFTypeDictionaryValueCallBacks);
	SecCodeRef code=NULL; SecRequirementRef req=NULL;
	OSStatus s=SecCodeCopyGuestWithAttributes(NULL,attrs,kSecCSDefaultFlags,&code);
	if (!s) s=SecRequirementCreateWithString(CFSTR("anchor apple generic and identifier \"com.fastcat.validation.singlecore\" and certificate leaf[subject.OU] = \"995AQ265K2\""),kSecCSDefaultFlags,&req);
	if (!s) s=SecCodeCheckValidity(code,kSecCSDefaultFlags,req);
	if(req) CFRelease(req); if(code) CFRelease(code); CFRelease(attrs); CFRelease(number);
	return s==errSecSuccess;
}
*/
import "C"
import (
	"bytes"
	"context"
	"fmt"
	"github.com/metacubex/mihomo/config"
	Cst "github.com/metacubex/mihomo/constant"
	LC "github.com/metacubex/mihomo/listener/config"
	"io"
	"net"
	"net/netip"
	"os"
	"os/exec"
	"strings"
	"time"
)

const target = "198.51.100.42"

func routeInterface(parent context.Context) (string, error) {
	ctx, cancel := context.WithTimeout(parent, 2*time.Second)
	defer cancel()
	out, err := exec.CommandContext(ctx, "/sbin/route", "-n", "get", target).Output()
	if err != nil {
		return "", err
	}
	for _, line := range strings.Split(string(out), "\n") {
		k, v, ok := strings.Cut(line, ":")
		if ok && strings.TrimSpace(k) == "interface" {
			return strings.TrimSpace(v), nil
		}
	}
	return "", fmt.Errorf("无法读取测试路由")
}

// Require two successive observations so a single transition sample cannot
// pass or fail a test of the system route.
func waitForRoute(ctx context.Context, want string, poll time.Duration, lookup func(context.Context) (string, error)) (string, error) {
	var last string
	var lastErr error
	matched := false
	for ctx.Err() == nil {
		got, err := lookup(ctx)
		lastErr = err
		if err == nil {
			last = got
		}
		matches := err == nil && got == want
		if matched && matches && ctx.Err() == nil {
			return last, nil
		}
		matched = matches
		select {
		case <-ctx.Done():
		case <-time.After(poll):
		}
	}
	if lastErr != nil {
		return last, fmt.Errorf("路由查询失败：%v（%w）", lastErr, ctx.Err())
	}
	return last, ctx.Err()
}

func checkGreeting(c net.Conn) error {
	c.SetDeadline(time.Now().Add(2 * time.Second))
	if _, err := c.Write([]byte{5, 1, 0}); err != nil {
		return err
	}
	reply := make([]byte, 2)
	if _, err := io.ReadFull(c, reply); err != nil {
		return err
	}
	if !bytes.Equal(reply, []byte{5, 0}) {
		return fmt.Errorf("代理握手失败")
	}
	return nil
}

func exercise(out io.Writer, port int, cycles int) error {
	address := fmt.Sprintf("127.0.0.1:%d", port)
	general := &config.General{}
	general.MixedPort = port
	general.LanAllowedIPs = []netip.Prefix{netip.MustParsePrefix("127.0.0.1/32")}
	general.Tun = LC.Tun{Stack: Cst.TunMixed, AutoRoute: true, MTU: 1500,
		Inet4Address: []netip.Prefix{netip.MustParsePrefix("192.0.2.1/30")},
		RouteAddress: []netip.Prefix{netip.MustParsePrefix(target + "/32")}}
	currentConfig = &config.Config{General: general}
	isInit = true
	defer handleStopListener()
	if err := startListenersChecked(); err != nil {
		return fmt.Errorf("本地端口 %d 不可用：%w", port, err)
	}
	probe := func() error {
		c, e := net.DialTimeout("tcp4", address, time.Second)
		if e != nil {
			return e
		}
		defer c.Close()
		return checkGreeting(c)
	}
	if err := probe(); err != nil {
		return err
	}
	fmt.Fprintf(out, "内核 PID %d，本地代理 %s 已响应。\n", os.Getpid(), address)
	if cycles == 0 {
		return nil
	}
	baseline, err := routeInterface(context.Background())
	if err != nil {
		return err
	}
	fmt.Fprintf(out, "测试地址 %s，初始路由 %s。\n", target, baseline)
	conf := general.Tun
	for i := 1; i <= cycles; i++ {
		for _, on := range []bool{true, false} {
			err = updateConfig(&UpdateParams{Tun: &tunSchema{Enable: on, Device: &conf.Device, Stack: &conf.Stack, AutoRoute: &conf.AutoRoute, RouteAddress: &conf.RouteAddress, DNSHijack: &conf.DNSHijack}})
			if err != nil {
				return err
			}
			state := desktopTunState()
			want := baseline
			if on {
				want, _ = state["device"].(string)
			}
			if state["up"] != on || want == "" {
				return fmt.Errorf("第 %d 轮网卡状态异常：%v", i, state)
			}
			started := time.Now()
			ctx, cancel := context.WithTimeout(context.Background(), 3*time.Second)
			got, err := waitForRoute(ctx, want, 100*time.Millisecond, routeInterface)
			cancel()
			elapsed := time.Since(started).Round(time.Millisecond)
			if err != nil {
				return fmt.Errorf("第 %d 轮 · TUN %t：%s 内未确认路由稳定，预期 %s，最后观测 %q（%w）", i, on, elapsed, want, got, err)
			}
			if err := probe(); err != nil {
				return err
			}
			fmt.Fprintf(out, "第 %d 轮 · TUN %t · %s · 路由确认 %s · 代理握手成功\n", i, on, got, elapsed)
		}
	}
	return nil
}

func main() {
	if len(os.Args) == 2 && os.Args[1] == "--self-test" && os.Geteuid() != 0 {
		res, err := net.Listen("tcp4", "127.0.0.1:0")
		if err != nil {
			panic(err)
		}
		p := res.Addr().(*net.TCPAddr).Port
		res.Close()
		if err := exercise(os.Stdout, p, 0); err != nil {
			panic(err)
		}
		return
	}
	fd := int(C.activated())
	if fd < 0 || os.Geteuid() != 0 {
		return
	}
	f := os.NewFile(uintptr(fd), "launchd")
	l, err := net.FileListener(f)
	f.Close()
	if err != nil {
		return
	}
	defer l.Close()
	ul := l.(*net.UnixListener)
	ul.SetDeadline(time.Now().Add(3 * time.Second))
	c, err := ul.AcceptUnix()
	if err != nil {
		return
	}
	defer c.Close()
	h, err := c.SyscallConn()
	if err != nil {
		return
	}
	trusted := false
	if h.Control(func(s uintptr) { trusted = C.trustedPeer(C.int(s)) != 0 }) != nil || !trusted {
		return
	}
	c.SetWriteDeadline(time.Now().Add(3 * time.Minute))
	if err := exercise(c, 7890, 10); err != nil {
		fmt.Fprintln(c, "失败：", err)
		return
	}
	fmt.Fprintln(c, "通过：10 轮开启和关闭均已验证。")
}
