//go:build darwin && !ios && cgo

// Socket-activated TUN descriptor broker. The ordinary app-owned core keeps
// its listeners, configuration, and the only long-lived copy of the utun fd.
package main

/*
#cgo LDFLAGS: -framework Security -framework CoreFoundation -lbsm
#include <Security/Security.h>
#include <bsm/libbsm.h>
#include <launch.h>
#include <libproc.h>
#include <stdlib.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <unistd.h>

static int listenerFD(void) {
	int *fds = NULL;
	size_t count = 0;
	if (launch_activate_socket("Control", &fds, &count) != 0) return -1;
	int fd = count == 1 ? fds[0] : -1;
	if (count != 1) for (size_t i = 0; i < count; ++i) close(fds[i]);
	free(fds);
	return fd;
}

static int satisfies(CFStringRef key, CFTypeRef value, CFStringRef expression) {
	const void *keys[] = {key}, *values[] = {value};
	CFDictionaryRef attrs = CFDictionaryCreate(NULL, keys, values, 1,
		&kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
	if (!attrs) return 0;
	SecCodeRef code = NULL;
	SecRequirementRef req = NULL;
	OSStatus status = SecCodeCopyGuestWithAttributes(NULL, attrs, 0, &code);
	if (!status) status = SecRequirementCreateWithString(expression, 0, &req);
	if (!status) status = SecCodeCheckValidity(code, kSecCSStrictValidate, req);
	if (req) CFRelease(req);
	if (code) CFRelease(code);
	CFRelease(attrs);
	return status == errSecSuccess;
}

#define TRUSTED_RELEASE "anchor apple generic and certificate leaf[subject.OU] = \"995AQ265K2\" and certificate leaf[field.1.2.840.113635.100.6.1.13] exists and !(entitlement[\"com.apple.security.get-task-allow\"] exists) and identifier "
static int trustedCore(int fd) {
	audit_token_t token;
	socklen_t size = sizeof(token);
	if (getsockopt(fd, SOL_LOCAL, LOCAL_PEERTOKEN, &token, &size) != 0 || size != sizeof(token)) return 0;
	pid_t pid = audit_token_to_pid(token);
	struct proc_bsdinfo before, after;
	if (proc_pidinfo(pid, PROC_PIDTBSDINFO, 0, &before, sizeof(before)) != sizeof(before) ||
	    before.pbi_ppid <= 1 || before.pbi_uid != audit_token_to_euid(token)) return 0;
	pid_t ppid = before.pbi_ppid;
	CFNumberRef parent = CFNumberCreate(NULL, kCFNumberIntType, &ppid);
	if (!parent) return 0;
	int valid = satisfies(kSecGuestAttributePid, parent, CFSTR(TRUSTED_RELEASE "\"com.fastcat.app\""));
	CFRelease(parent);
	if (!valid) return 0;
	CFDataRef peer = CFDataCreate(NULL, (const UInt8*)&token, sizeof(token));
	if (!peer) return 0;
	valid = satisfies(kSecGuestAttributeAudit, peer, CFSTR(TRUSTED_RELEASE "\"com.fastcat.app.core\""));
	CFRelease(peer);
	return valid && proc_pidinfo(pid, PROC_PIDTBSDINFO, 0, &after, sizeof(after)) == sizeof(after) &&
		before.pbi_ppid == after.pbi_ppid && before.pbi_start_tvsec == after.pbi_start_tvsec &&
		before.pbi_start_tvusec == after.pbi_start_tvusec;
}
*/
import "C"

import (
	"errors"
	"fmt"
	"net"
	"os"
	"time"

	tun "github.com/metacubex/sing-tun"
)

func serve(c *net.UnixConn) error {
	raw, err := c.SyscallConn()
	if err != nil {
		return err
	}
	var trusted bool
	if err := raw.Control(func(fd uintptr) { trusted = C.trustedCore(C.int(fd)) != 0 }); err != nil {
		return err
	}
	if !trusted {
		return errors.New("FastCat core signature or parent application not authorized")
	}
	return tun.ServeDarwinTunRequest(c)
}

func run() error {
	if os.Geteuid() != 0 {
		return errors.New("TUN helper requires launchd system context")
	}
	fd := int(C.listenerFD())
	if fd < 0 {
		return errors.New("missing launchd control socket")
	}
	file := os.NewFile(uintptr(fd), "Control")
	listener, err := net.FileListener(file)
	file.Close()
	if err != nil {
		return err
	}
	defer listener.Close()
	l, ok := listener.(*net.UnixListener)
	if !ok {
		return errors.New("invalid launchd socket type")
	}
	for {
		c, err := l.AcceptUnix()
		if err != nil {
			return err
		}
		c.SetDeadline(time.Now().Add(15 * time.Second))
		if err := serve(c); err != nil {
			// Status byte 0, followed by a bounded error and EOF. No caller data
			// is logged or persisted by the daemon.
			_, _ = c.Write(append([]byte{0}, err.Error()...))
		}
		c.Close()
	}
}

func main() {
	// The app checks this after verifying the installed Developer ID signature.
	// Bump it whenever the installed broker needs replacing, including security fixes.
	if len(os.Args) == 2 && os.Args[1] == "--installation-version" {
		fmt.Println("fastcat-tun-helper/2")
		return
	}
	if err := run(); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
}
