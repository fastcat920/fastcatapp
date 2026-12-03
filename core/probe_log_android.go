//go:build android && cgo

package main

/*
#cgo LDFLAGS: -llog
#include <android/log.h>
#include <stdlib.h>

static void logFCNV3Probe(const char *message) {
	__android_log_write(ANDROID_LOG_WARN, "FastCatV3Probe", message);
}
*/
import "C"

import "unsafe"

func init() {
	androidProbeLog = func(message string) {
		value := C.CString(message)
		defer C.free(unsafe.Pointer(value))
		C.logFCNV3Probe(value)
	}
}
