package coreconfig

import (
	"slices"
	"testing"

	"go.yaml.in/yaml/v3"
)

func TestRuntimeRefreshKeepsLocalNetworkSettings(t *testing.T) {
	previous := []byte("mixed-port: 7890\nbind-address: 192.168.2.1\ntun: {device: fc-tun}\nproxy-providers: {old: {}}\n")
	candidate := []byte("mixed-port: 8888\nbind-address: '*'\nproxies: [{name: example}]\nrules: [MATCH,example]\n")
	runtime, err := Runtime(candidate, previous)
	if err != nil {
		t.Fatal(err)
	}
	var result map[string]any
	if err := yaml.Unmarshal(runtime, &result); err != nil {
		t.Fatal(err)
	}
	if result["mixed-port"] != 7890 || result["bind-address"] != "192.168.2.1" || result["tun"] == nil ||
		result["proxies"] == nil || result["proxy-providers"] != nil {
		t.Fatal("local settings or refreshed payload were incorrect")
	}
	if _, err := Runtime([]byte("rules: []"), previous); err == nil {
		t.Fatal("empty subscription accepted")
	}
}

func TestDevicePolicySurvivesSubscriptionAndCanBeRemoved(t *testing.T) {
	original := []byte("mode: rule\nproxies: [{name: example}]\nproxy-groups: [{name: 快猫}]\nrules: ['MATCH,快猫']\n")
	config, err := SetDevicePolicy(original, "192.168.2.4", "proxy")
	if err != nil {
		t.Fatal(err)
	}
	config, err = SetDevicePolicy(config, "2001:db8::4", "direct")
	if err != nil {
		t.Fatal(err)
	}
	refreshed, err := Runtime(original, config)
	if err != nil {
		t.Fatal(err)
	}
	policies, err := DevicePolicies(refreshed)
	if err != nil || policies["192.168.2.4"] != "proxy" || policies["2001:db8::4"] != "direct" {
		t.Fatalf("unexpected refreshed policies: %v, %v", policies, err)
	}
	var profile struct{ Rules []string }
	if err := yaml.Unmarshal(refreshed, &profile); err != nil {
		t.Fatal(err)
	}
	want := []string{"SRC-IP-CIDR,192.168.2.4/32,快猫", "SRC-IP-CIDR,2001:db8::4/128,DIRECT", "MATCH,快猫"}
	if !slices.Equal(profile.Rules, want) {
		t.Fatalf("unexpected rule order: %v", profile.Rules)
	}
	removed, err := SetDevicePolicy(refreshed, "192.168.2.4", "smart")
	if err != nil {
		t.Fatal(err)
	}
	policies, err = DevicePolicies(removed)
	if err != nil || len(policies) != 1 || policies["2001:db8::4"] != "direct" {
		t.Fatalf("unexpected remaining policies: %v, %v", policies, err)
	}
	if _, err := SetDevicePolicy(removed, "192.168.2.0/24", "direct"); err == nil {
		t.Fatal("accepted subnet in single-device policy")
	}
}

func TestSetModePreservesRouterSettings(t *testing.T) {
	original := []byte("mode: rule\nmixed-port: 7890\nfastcat-device-policies: {192.168.2.4: proxy}\n")
	updated, err := SetMode(original, "global")
	if err != nil {
		t.Fatal(err)
	}
	var config map[string]any
	if err := yaml.Unmarshal(updated, &config); err != nil {
		t.Fatal(err)
	}
	if config["mode"] != "global" || config["mixed-port"] != 7890 || config["fastcat-device-policies"] == nil {
		t.Fatalf("mode update dropped local settings: %#v", config)
	}
	if _, err := SetMode(original, "invalid"); err == nil {
		t.Fatal("accepted invalid routing mode")
	}
}

func TestEnableUnifiedDelayMigratesExistingConfig(t *testing.T) {
	before := []byte("mode: rule\nunified-delay: false\n")
	updated, changed, err := EnableUnifiedDelay(before)
	if err != nil || !changed {
		t.Fatalf("migration changed=%v err=%v", changed, err)
	}
	repeated, changed, err := EnableUnifiedDelay(updated)
	if err != nil || changed || string(repeated) != string(updated) {
		t.Fatalf("migration must be idempotent: changed=%v err=%v", changed, err)
	}
}
