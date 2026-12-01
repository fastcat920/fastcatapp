package main

import "testing"

func TestDesktopTunCapability(t *testing.T) {
	for status, want := range map[string]bool{
		"CapEff:\t0000000000001000\n":             true,
		"CapEff:\t0000000000002000\n":             false,
		"CapPrm:\t0000000000001000\nCapEff:\t0\n": false,
		"CapEff:\tinvalid":                        false,
	} {
		if got := hasNetAdminCapability(status); got != want {
			t.Errorf("effective network administration permission for %q = %t, want %t", status, got, want)
		}
	}
}
