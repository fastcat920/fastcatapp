package main

import (
	"bytes"
	"context"
	"crypto/aes"
	"crypto/cipher"
	"encoding/base64"
	"encoding/json"
	"os"
	"path/filepath"
	"testing"

	"fastcat-router/internal/coreconfig"
	"fastcat-router/internal/subscription"
)

func TestSubscriptionCandidate(t *testing.T) {
	core := os.Getenv("FASTCAT_ROUTER_TEST_CORE")
	if core == "" {
		t.Skip("set FASTCAT_ROUTER_TEST_CORE to the compiled FastCat core")
	}
	dir := t.TempDir()
	const config = `mode: rule
proxies:
  - name: FCN fixture
    type: fcn-v3
    server: 192.0.2.1
    port: 443
    uuid: 6c2ab9bc-9be4-4cb4-98bd-75bb89cb545e
proxy-groups:
  - name: FastCat
    type: select
    proxies: [FCN fixture]
rules:
  - MATCH,FastCat
`
	key := bytes.Repeat([]byte{7}, 32)
	block, err := aes.NewCipher(key)
	if err != nil {
		t.Fatal(err)
	}
	gcm, err := cipher.NewGCM(block)
	if err != nil {
		t.Fatal(err)
	}
	nonce := bytes.Repeat([]byte{1}, gcm.NonceSize())
	sealed := gcm.Seal(nil, nonce, []byte(config), []byte("fastcat-subscription|v1|test|42"))
	encode := base64.RawStdEncoding.EncodeToString
	envelope := map[string]any{"v": 1, "alg": "A256GCM", "kid": "test", "ts": 42, "nonce": encode(nonce), "data": encode(sealed[:len(config)]), "tag": encode(sealed[len(config):])}
	keys := map[string]string{"test": encode(key)}
	body, err := json.Marshal(envelope)
	if err != nil {
		t.Fatal(err)
	}
	decoded, err := subscription.Decode(body, keys)
	if err != nil {
		t.Fatal(err)
	}
	if string(decoded) != config {
		t.Fatal("decoded fixture differs")
	}
	if err := coreconfig.Stage(context.Background(), core, dir, decoded); err != nil {
		t.Fatal(err)
	}

	envelope["ts"] = 43
	body, err = json.Marshal(envelope)
	if err != nil {
		t.Fatal(err)
	}
	if _, err := subscription.Decode(body, keys); err == nil {
		t.Fatal("tampered envelope accepted")
	}
	if _, err := subscription.Decode(decoded, keys); err == nil {
		t.Fatal("plaintext accepted")
	}
	if err := coreconfig.Stage(context.Background(), core, dir, []byte("proxies: [")); err == nil {
		t.Fatal("invalid candidate accepted")
	}
	saved, err := os.ReadFile(filepath.Join(dir, "candidate.yaml"))
	if err != nil {
		t.Fatal(err)
	}
	if string(saved) != config {
		t.Fatal("last validated candidate was replaced")
	}
}
