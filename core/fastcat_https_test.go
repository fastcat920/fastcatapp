package main

import (
	"github.com/metacubex/mihomo/config"
	C "github.com/metacubex/mihomo/constant"
	"testing"
)

func TestAppleProbeAndTunnelKeepFCNAndOmitRetiredHTTPS(t *testing.T) {
	oldHome := C.Path.HomeDir()
	C.SetHomeDir(t.TempDir())
	defer C.SetHomeDir(oldHome)
	raw := config.DefaultRawConfig()
	raw.Proxy = []map[string]any{{"name": "retired", "type": "fastcat-https", "server": "localhost", "port": 18443, "token": "test-token-at-least-24-bytes"}, {"name": "FastCat v1", "type": "fcn", "version": 1, "server": "localhost", "port": 18443, "uuid": "1ed909de-848b-41e7-943f-0f2d49b35f3a"}}
	raw.ProxyGroup = []map[string]any{{"name": "test-select", "type": "select", "proxies": []string{"DIRECT", "FastCat v1"}}}
	raw.Rule = []string{"MATCH,test-select"}
	for _, candidate := range []*config.RawConfig{raw, probeIOSConfig(raw)} {
		parsed, e := config.ParseRawConfig(candidate)
		if e != nil {
			t.Fatal(e)
		}
		if parsed.Proxies["retired"] != nil {
			t.Fatal("retired HTTPS node was exposed")
		}
		node, ok := parsed.Proxies["FastCat v1"]
		if !ok || node.Type() != C.FCNv1 || node.SupportUDP() {
			t.Fatal("new TCP protocol lost in Apple configuration path")
		}
	}
	if raw.ProxyGroup[0]["proxies"].([]string)[0] != "DIRECT" {
		t.Fatal("default selection changed")
	}
}
