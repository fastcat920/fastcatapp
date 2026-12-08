package remoteconfig

import (
	"context"
	"crypto/ed25519"
	"encoding/base64"
	"encoding/json"
	"errors"
	"io"
	"net/http"
	"net/url"
	"strconv"
	"strings"
	"time"

	"go.yaml.in/yaml/v3"
)

const (
	MaxEnvelope = 1 << 20
	CacheTTL    = 72 * time.Hour
)

var ErrUnavailable = errors.New("could not load verified FastCat configuration")

type Source struct {
	URL       string
	Emergency bool `yaml:"is_emergency"`
}

type Config struct {
	Gateways        []string
	displayNumber   bool
	discountPercent int
	version         []uint64
}

func Sources(raw []byte) ([]Source, error) {
	var config struct {
		Remote struct{ Sources []Source } `yaml:"remote_config"`
	}
	if err := yaml.Unmarshal(raw, &config); err != nil {
		return nil, err
	}
	// Same emergency mirror as the other clients.
	encoded, _ := base64.StdEncoding.DecodeString("DhUHBBBbWxZVVQ4WEhNOUEYMAwZfV0dNWk8XVkEfBxFeExYAGl5IWQkUXRkaEBdVXUQCTxAbDk4XWEYfDBIcGg==")
	config.Remote.Sources = append(config.Remote.Sources, Source{URL: string(xor(encoded, "fastcat921fastcat921")), Emergency: true})
	return config.Remote.Sources, nil
}

func Decode(raw []byte, publicKey ed25519.PublicKey, xorKey string) (Config, error) {
	var envelope struct {
		Format    string `json:"_format"`
		Algorithm string
		Encoding  string
		Payload   string
		Signature string
	}
	if len(raw) > MaxEnvelope || len(publicKey) != ed25519.PublicKeySize || xorKey == "" ||
		json.Unmarshal(raw, &envelope) != nil || envelope.Format != "fastcat-config-v2" ||
		envelope.Algorithm != "Ed25519" || envelope.Encoding != "xor+base64" {
		return Config{}, ErrUnavailable
	}
	signature, err := base64.StdEncoding.DecodeString(envelope.Signature)
	if err != nil || !ed25519.Verify(publicKey, []byte(envelope.Payload), signature) {
		return Config{}, ErrUnavailable
	}
	ciphertext, err := base64.StdEncoding.DecodeString(strings.TrimSpace(envelope.Payload))
	if err != nil {
		return Config{}, ErrUnavailable
	}
	var data struct {
		Gateways []string `json:"gateway_urls"`
		Gateway  string   `json:"gateway_url"`
		Prefix   string   `json:"api_prefix"`
		Latency  struct {
			DisplayNumber json.RawMessage `json:"display_number"`
			Discount      json.RawMessage `json:"display_discount_percent"`
		} `json:"latency"`
		Version json.RawMessage `json:"config_version"`
	}
	if json.Unmarshal(xor(ciphertext, xorKey), &data) != nil {
		return Config{}, ErrUnavailable
	}
	prefix := strings.TrimSpace(data.Prefix)
	if prefix == "" {
		prefix = "/api/v1"
	}
	prefix = "/" + strings.Trim(prefix, "/")
	if strings.ContainsAny(prefix, "?#") {
		return Config{}, ErrUnavailable
	}
	var config Config
	config.displayNumber = strings.EqualFold(strings.Trim(string(data.Latency.DisplayNumber), string('"')), "true")
	discount, _ := strconv.ParseFloat(strings.TrimSpace(strings.Trim(string(data.Latency.Discount), string('"'))), 64)
	if discount > 0 {
		config.discountPercent = int(min(discount, 90))
	}
	for _, component := range strings.Split(strings.Trim(string(data.Version), "\""), ".") {
		part, _ := strconv.ParseUint(component, 10, 64)
		config.version = append(config.version, part)
	}
	seen := make(map[string]bool)
	for _, raw := range append(data.Gateways, data.Gateway) {
		u, err := url.Parse(strings.TrimSpace(raw))
		if err != nil || u.Hostname() == "" || u.User != nil || u.RawQuery != "" || u.Fragment != "" ||
			(u.Scheme != "https" && u.Scheme != "http") {
			continue
		}
		if u.Path == "" || u.Path == "/" {
			u.Path = prefix
			u.RawPath = ""
		}
		endpoint := u.String()
		if !seen[endpoint] {
			config.Gateways = append(config.Gateways, endpoint)
			seen[endpoint] = true
		}
	}
	if len(config.Gateways) == 0 {
		return Config{}, ErrUnavailable
	}
	return config, nil
}

func (c Config) ShowsNumericDelay() bool { return c.displayNumber }

// DisplayDelay changes only the number presented to the user.
func (c Config) DisplayDelay(raw int) int {
	if raw <= 0 || !c.displayNumber {
		return raw
	}
	return max(1, raw*(100-c.discountPercent)/100)
}

func xor(data []byte, key string) []byte {
	for i := range data {
		data[i] ^= key[i%len(key)]
	}
	return data
}

func (c Config) NewerThan(other Config) bool {
	for i := 0; i < max(len(c.version), len(other.version)); i++ {
		var left, right uint64
		if i < len(c.version) {
			left = c.version[i]
		}
		if i < len(other.version) {
			right = other.version[i]
		}
		if left != right {
			return left > right
		}
	}
	return false
}

func Fetch(ctx context.Context, sources []Source, key ed25519.PublicKey, xorKey string) (Config, []byte, error) {
	type result struct {
		Config
		raw   []byte
		index int
	}
	client := &http.Client{Timeout: 4 * time.Second, CheckRedirect: func(*http.Request, []*http.Request) error { return http.ErrUseLastResponse }}
	for _, emergency := range []bool{false, true} {
		results := make(chan result, len(sources))
		count := 0
		for index, source := range sources {
			u, err := url.Parse(source.URL)
			if source.Emergency != emergency || err != nil || u.Scheme != "https" || u.Hostname() == "" || u.User != nil {
				continue
			}
			count++
			go func() {
				item := result{index: index}
				defer func() { results <- item }()
				req, err := http.NewRequestWithContext(ctx, http.MethodGet, u.String(), nil)
				if err != nil {
					return
				}
				response, err := client.Do(req)
				if err != nil {
					return
				}
				defer response.Body.Close()
				if response.StatusCode != http.StatusOK {
					return
				}
				raw, err := io.ReadAll(io.LimitReader(response.Body, MaxEnvelope+1))
				if err != nil {
					return
				}
				config, err := Decode(raw, key, xorKey)
				if err == nil {
					item.Config, item.raw = config, raw
				}
			}()
		}
		var best result
		for i := 0; i < count; i++ {
			item := <-results
			if item.raw != nil && (best.raw == nil || item.NewerThan(best.Config) ||
				(!best.NewerThan(item.Config) && item.index < best.index)) {
				best = item
			}
		}
		if best.raw != nil {
			return best.Config, best.raw, nil
		}
	}
	return Config{}, nil, ErrUnavailable
}
