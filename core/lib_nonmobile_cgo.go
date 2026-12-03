//go:build !android && !ios && !macos_packet_tunnel && cgo

package main

func nextHandle(action *Action, result ActionResult) bool {
	return false
}
