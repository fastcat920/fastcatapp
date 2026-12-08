package main

import (
	"bufio"
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"io"
	"net"
	"net/http"
	"net/netip"
	"net/url"
	"os"
	"path/filepath"
	"slices"
	"sort"
	"strings"
	"time"

	"fastcat-router/internal/coreconfig"
)

type selector struct {
	Name string   `json:"name"`
	Now  string   `json:"now"`
	All  []string `json:"all"`
	Type string   `json:"type,omitempty"`
}

type controlRequest struct {
	Action string `json:"action"`
	Group  string `json:"group"`
	Node   string `json:"node"`
	IP     string `json:"ip"`
	Policy string `json:"policy"`
	Mode   string `json:"mode"`
}

func control(directory, core, runtimeHome string) error {
	var request controlRequest
	if err := json.NewDecoder(io.LimitReader(os.Stdin, 16<<10)).Decode(&request); err != nil {
		return errors.New("invalid control request")
	}
	profile := filepath.Join(directory, "runtime.yaml")
	if request.Action == "prepare-runtime" {
		active, err := os.ReadFile(profile)
		if err != nil {
			return err
		}
		next, changed, err := coreconfig.EnableUnifiedDelay(active)
		if err != nil || !changed {
			return err
		}
		ctx, cancel := context.WithTimeout(context.Background(), 30*time.Second)
		defer cancel()
		if err := coreconfig.Validate(ctx, core, runtimeHome, next); err != nil {
			return err
		}
		return writePrivate(directory, "runtime.yaml", next)
	}
	if request.Action == "settings" {
		active, err := os.ReadFile(profile)
		if err != nil {
			return err
		}
		next, err := coreconfig.SetMode(active, request.Mode)
		if err != nil {
			return err
		}
		ctx, cancel := context.WithTimeout(context.Background(), 30*time.Second)
		defer cancel()
		if err := coreconfig.Validate(ctx, core, runtimeHome, next); err != nil {
			return err
		}
		if err := writePrivate(directory, "runtime.next.yaml", next); err != nil {
			return err
		}
		return json.NewEncoder(os.Stdout).Encode(map[string]any{"ok": true, "mode": request.Mode})
	}
	switch request.Action {
	case "devices", "device":
		active, err := os.ReadFile(profile)
		if err != nil {
			return err
		}
		if request.Action == "devices" {
			policies, err := coreconfig.DevicePolicies(active)
			if err != nil {
				return err
			}
			return json.NewEncoder(os.Stdout).Encode(map[string]any{"policies": policies, "leases": dhcpLeases()})
		}
		next, err := coreconfig.SetDevicePolicy(active, request.IP, request.Policy)
		if err != nil {
			return err
		}
		ctx, cancel := context.WithTimeout(context.Background(), 30*time.Second)
		defer cancel()
		if err := coreconfig.Validate(ctx, core, runtimeHome, next); err != nil {
			return err
		}
		return writePrivate(directory, "runtime.next.yaml", next)
	}

	client := &http.Client{
		Timeout: 6 * time.Second,
		Transport: &http.Transport{DialContext: func(ctx context.Context, _, _ string) (net.Conn, error) {
			return (&net.Dialer{}).DialContext(ctx, "unix", filepath.Join(runtimeHome, "control.sock"))
		}},
	}
	var reply struct {
		Proxies map[string]selector `json:"proxies"`
	}
	if err := coreRequest(client, "GET", "/proxies", nil, &reply); err != nil {
		return err
	}
	if request.Action == "nodes" {
		groups := make([]selector, 0)
		protocols := make(map[string]string)
		for name, group := range reply.Proxies {
			if group.Type == "Selector" && name != "GLOBAL" && len(group.All) > 0 {
				group.Name, group.Type = name, ""
				groups = append(groups, group)
				for _, node := range group.All {
					protocols[node] = reply.Proxies[node].Type
				}
			}
		}
		sort.Slice(groups, func(i, j int) bool {
			if (groups[i].Name == "快猫") != (groups[j].Name == "快猫") {
				return groups[i].Name == "快猫"
			}
			return groups[i].Name < groups[j].Name
		})
		return json.NewEncoder(os.Stdout).Encode(map[string]any{"groups": groups, "protocols": protocols, "displayNumber": cachedPlatformConfig(directory).ShowsNumericDelay()})
	}

	group, exists := reply.Proxies[request.Group]
	valid := exists && request.Group != "GLOBAL" && group.Type == "Selector" && slices.Contains(group.All, request.Node)
	if request.Action == "restore" {
		stored, err := os.ReadFile(filepath.Join(directory, "node-selections.json"))
		if errors.Is(err, os.ErrNotExist) {
			return nil
		}
		var selection map[string]string
		if err != nil || json.Unmarshal(stored, &selection) != nil {
			return errors.New("could not restore saved node")
		}
		for name, node := range selection {
			group := reply.Proxies[name]
			if group.Type == "Selector" && name != "GLOBAL" && slices.Contains(group.All, node) {
				if err := selectNode(client, name, node); err != nil {
					return err
				}
			}
		}
		return nil
	}
	if !valid {
		return errors.New("node is not available in this selector")
	}
	switch request.Action {
	case "select":
		path := filepath.Join(directory, "node-selections.json")
		selection := make(map[string]string)
		if stored, err := os.ReadFile(path); err == nil {
			if json.Unmarshal(stored, &selection) != nil || selection == nil {
				return errors.New("invalid saved node selections")
			}
		} else if !errors.Is(err, os.ErrNotExist) {
			return err
		}
		if err := selectNode(client, request.Group, request.Node); err != nil {
			return err
		}
		selection[request.Group] = request.Node
		if err := writeJSON(directory, "node-selections.json", selection); err != nil {
			_ = selectNode(client, request.Group, group.Now)
			return err
		}
		return nil
	case "delay":
		var delay struct {
			Delay        int `json:"delay"`
			DisplayDelay int `json:"displayDelay"`
		}
		path := "/proxies/" + url.PathEscape(request.Node) + "/delay?timeout=5000&url=" +
			url.QueryEscape("https://www.gstatic.com/generate_204")
		if err := coreRequest(client, "GET", path, nil, &delay); err != nil {
			return err
		}
		delay.DisplayDelay = cachedPlatformConfig(directory).DisplayDelay(delay.Delay)
		return json.NewEncoder(os.Stdout).Encode(delay)
	default:
		return errors.New("unknown control action")
	}
}

func selectNode(client *http.Client, group, node string) error {
	return coreRequest(client, "PUT", "/proxies/"+url.PathEscape(group), map[string]string{"name": node}, nil)
}

func coreRequest(client *http.Client, method, path string, payload, result any) error {
	var body io.Reader
	if payload != nil {
		data, err := json.Marshal(payload)
		if err != nil {
			return err
		}
		body = bytes.NewReader(data)
	}
	request, err := http.NewRequest(method, "http://mihomo"+path, body)
	if err != nil {
		return err
	}
	request.Header.Set("Content-Type", "application/json")
	response, err := client.Do(request)
	if err != nil {
		return err
	}
	defer response.Body.Close()
	if response.StatusCode < 200 || response.StatusCode >= 300 {
		return errors.New("Mihomo rejected the request")
	}
	if result != nil {
		return json.NewDecoder(io.LimitReader(response.Body, 16<<20)).Decode(result)
	}
	return nil
}

func dhcpLeases() map[string]string {
	leases := make(map[string]string)
	file, err := os.Open("/tmp/dhcp.leases")
	if err != nil {
		return leases
	}
	defer file.Close()
	scanner := bufio.NewScanner(io.LimitReader(file, 256<<10))
	for scanner.Scan() {
		fields := strings.Fields(scanner.Text())
		if len(fields) < 4 {
			continue
		}
		if ip, err := netip.ParseAddr(fields[2]); err == nil {
			name := fields[3]
			if name == "*" {
				name = ""
			}
			leases[ip.String()] = name
		}
	}
	return leases
}
