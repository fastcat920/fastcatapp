package coreconfig

import (
	"errors"
	"net/netip"
	"sort"

	"go.yaml.in/yaml/v3"
)

// Runtime keeps local listener and network policy while refreshing panel data.
func Runtime(candidate, previous []byte) ([]byte, error) {
	var incoming, active map[string]any
	if yaml.Unmarshal(candidate, &incoming) != nil || yaml.Unmarshal(previous, &active) != nil ||
		incoming == nil || active == nil {
		return nil, errors.New("invalid Router YAML")
	}
	policies, err := devicePolicies(active)
	if err != nil {
		return nil, err
	}
	for _, field := range []string{"proxies", "proxy-groups", "proxy-providers", "rules", "rule-providers"} {
		if value, exists := incoming[field]; exists {
			active[field] = value
		} else {
			delete(active, field)
		}
	}
	if _, exists := active["proxies"]; !exists {
		if _, exists := active["proxy-providers"]; !exists {
			return nil, errors.New("subscription has no proxies")
		}
	}
	active["unified-delay"] = true
	return withDeviceRules(active, policies)
}

// EnableUnifiedDelay upgrades existing runtimes before starting Mihomo.
func EnableUnifiedDelay(runtime []byte) ([]byte, bool, error) {
	var config map[string]any
	if err := yaml.Unmarshal(runtime, &config); err != nil || config == nil {
		return nil, false, errors.New("invalid Router YAML")
	}
	if enabled, ok := config["unified-delay"].(bool); ok && enabled {
		return runtime, false, nil
	}
	config["unified-delay"] = true
	next, err := yaml.Marshal(config)
	return next, err == nil, err
}

const devicePolicyField = "fastcat-device-policies"

func DevicePolicies(runtime []byte) (map[string]string, error) {
	var config map[string]any
	if err := yaml.Unmarshal(runtime, &config); err != nil {
		return nil, err
	}
	return devicePolicies(config)
}

func devicePolicies(config map[string]any) (map[string]string, error) {
	policies := make(map[string]string)
	if entries, ok := config[devicePolicyField].(map[string]any); ok {
		for ip, raw := range entries {
			policy, ok := raw.(string)
			address, err := parseDeviceIP(ip)
			if !ok || err != nil || (policy != "direct" && policy != "proxy") {
				return nil, errors.New("invalid saved device policy")
			}
			policies[address.String()] = policy
		}
	}
	return policies, nil
}

func parseDeviceIP(ip string) (netip.Addr, error) {
	address, err := netip.ParseAddr(ip)
	if err != nil || address.Zone() != "" || !address.IsGlobalUnicast() {
		return netip.Addr{}, errors.New("enter a valid LAN IPv4 or IPv6 address")
	}
	return address.Unmap(), nil
}

func SetDevicePolicy(runtime []byte, ip, policy string) ([]byte, error) {
	address, err := parseDeviceIP(ip)
	if err != nil {
		return nil, err
	}
	var config map[string]any
	if yaml.Unmarshal(runtime, &config) != nil || config == nil {
		return nil, errors.New("invalid Router YAML")
	}
	if config["mode"] != "rule" {
		return nil, errors.New("device policies require rule mode")
	}
	policies, err := devicePolicies(config)
	if err != nil {
		return nil, err
	}
	rules, _ := config["rules"].([]any)
	before, err := policyRules(config, policies)
	if err != nil {
		return nil, err
	}
	for _, rule := range before {
		if len(rules) == 0 {
			return nil, errors.New("saved device rules are missing")
		}
		first, ok := rules[0].(string)
		if !ok || first != rule {
			return nil, errors.New("saved device rules do not match the active configuration")
		}
		rules = rules[1:]
	}
	config["rules"] = rules
	switch policy {
	case "smart":
		delete(policies, address.String())
	case "proxy", "direct":
		policies[address.String()] = policy
	default:
		return nil, errors.New("invalid device policy")
	}
	if len(policies) > 128 {
		return nil, errors.New("at most 128 device policies are supported")
	}
	return withDeviceRules(config, policies)
}

// SetMode changes Mihomo's global routing mode while preserving the panel
// subscription and Router-owned device policy rules.
func SetMode(runtime []byte, mode string) ([]byte, error) {
	if mode != "rule" && mode != "global" && mode != "direct" {
		return nil, errors.New("invalid routing mode")
	}
	var config map[string]any
	if yaml.Unmarshal(runtime, &config) != nil || config == nil {
		return nil, errors.New("invalid Router YAML")
	}
	config["mode"] = mode
	return yaml.Marshal(config)
}

func withDeviceRules(config map[string]any, policies map[string]string) ([]byte, error) {
	if len(policies) == 0 {
		delete(config, devicePolicyField)
		return yaml.Marshal(config)
	}
	local, err := policyRules(config, policies)
	if err != nil {
		return nil, err
	}
	rules, _ := config["rules"].([]any)
	config["rules"] = append(local, rules...)
	config[devicePolicyField] = policies
	return yaml.Marshal(config)
}

func policyRules(config map[string]any, policies map[string]string) ([]any, error) {
	groups, _ := config["proxy-groups"].([]any)
	hasFastCat := false
	for _, entry := range groups {
		group, _ := entry.(map[string]any)
		if group["name"] == "快猫" {
			hasFastCat = true
			break
		}
	}
	ips := make([]string, 0, len(policies))
	for ip := range policies {
		ips = append(ips, ip)
	}
	sort.Strings(ips)
	rules := make([]any, 0, len(ips))
	for _, ip := range ips {
		address := netip.MustParseAddr(ip)
		target := "DIRECT"
		if policies[ip] == "proxy" {
			if !hasFastCat {
				return nil, errors.New("the subscription has no FastCat proxy group")
			}
			target = "快猫"
		}
		rules = append(rules, "SRC-IP-CIDR,"+netip.PrefixFrom(address, address.BitLen()).String()+","+target)
	}
	return rules, nil
}
