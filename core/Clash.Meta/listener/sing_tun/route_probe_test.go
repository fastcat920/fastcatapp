package sing_tun

import (
	"net/netip"
	"testing"
)

func TestRouteProbeAddressStaysInEffectiveRanges(t *testing.T) {
	for _, tc := range []struct {
		routes []string
		want   string
	}{
		{[]string{"0.0.0.0/0"}, "1.1.1.1"},
		{[]string{"8.0.0.0/8"}, "8.8.8.8"},
		{[]string{"203.0.113.91/32"}, "203.0.113.91"},
		{[]string{"203.0.113.128/25"}, "203.0.113.129"},
		{[]string{"2001:db8:10::/48"}, "2001:db8:10::1"},
		{nil, ""},
	} {
		var ranges []netip.Prefix
		for _, prefix := range tc.routes {
			ranges = append(ranges, netip.MustParsePrefix(prefix))
		}
		if probe := routeProbeAddress(ranges); probe != tc.want {
			t.Errorf("routeProbeAddress(%v) = %q; want %q", tc.routes, probe, tc.want)
		}
	}
}
