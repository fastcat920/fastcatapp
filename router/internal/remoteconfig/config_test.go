package remoteconfig

import (
	"crypto/ed25519"
	"encoding/base64"
	"encoding/json"
	"testing"
)

func TestVerifiedGatewayConfig(t *testing.T) {
	key, private, err := ed25519.GenerateKey(nil)
	if err != nil {
		t.Fatal(err)
	}
	const xorKey = "test-key"
	payload := base64.StdEncoding.EncodeToString(xor([]byte(`{
		"config_version":"10.2", "api_prefix":"/custom",
        "latency":{"display_number":true,"display_discount_percent":20},
		"domains":["https://business.example"],
		"gateway_urls":["https://gateway.example", "http://backup.example:4321", "https://user:pass@invalid.example"]
	}`), xorKey))
	envelope := map[string]string{
		"_format": "fastcat-config-v2", "algorithm": "Ed25519", "encoding": "xor+base64",
		"payload": payload, "signature": base64.StdEncoding.EncodeToString(ed25519.Sign(private, []byte(payload))),
	}
	raw, _ := json.Marshal(envelope)
	config, err := Decode(raw, key, xorKey)
	if err != nil {
		t.Fatal(err)
	}
	if len(config.Gateways) != 2 || config.Gateways[0] != "https://gateway.example/custom" ||
		config.Gateways[1] != "http://backup.example:4321/custom" {
		t.Fatalf("incorrect gateways: %v", config.Gateways)
	}
	if got := config.DisplayDelay(100); got != 80 {
		t.Fatalf("display delay got %d, want 80", got)
	}
	config.displayNumber = false
	if got := config.DisplayDelay(100); got != 100 {
		t.Fatalf("non-numeric policy changed raw delay to %d", got)
	}
	envelope["payload"] = base64.StdEncoding.EncodeToString(xor([]byte(`{"gateway_url":"https://substitute.example"}`), xorKey))
	tampered, _ := json.Marshal(envelope)
	if _, err := Decode(tampered, key, xorKey); err == nil {
		t.Fatal("accepted an altered payload")
	}
}
