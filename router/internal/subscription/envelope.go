package subscription

import (
	"crypto/aes"
	"crypto/cipher"
	"encoding/base64"
	"encoding/json"
	"errors"
	"fmt"
	"strings"
	"unicode/utf8"
)

type envelope struct {
	Version   int    `json:"v"`
	Algorithm string `json:"alg"`
	KeyID     string `json:"kid"`
	Timestamp *int64 `json:"ts"`
	Nonce     string `json:"nonce"`
	Data      string `json:"data"`
	Tag       string `json:"tag"`
}

func Decode(body []byte, keys map[string]string) ([]byte, error) {
	var e envelope
	if err := json.Unmarshal(body, &e); err != nil || e.Version != 1 ||
		e.Algorithm != "A256GCM" || e.KeyID == "" || e.Timestamp == nil {
		return nil, errors.New("invalid FastCat subscription envelope")
	}
	encoded, ok := keys[e.KeyID]
	if !ok {
		return nil, errors.New("subscription key ID is not configured")
	}
	key, err := decodeField(encoded, 32)
	if err != nil {
		return nil, err
	}
	nonce, err := decodeField(e.Nonce, 12)
	if err != nil {
		return nil, err
	}
	tag, err := decodeField(e.Tag, 16)
	if err != nil {
		return nil, err
	}
	data, err := decodeField(e.Data, -1)
	if err != nil {
		return nil, err
	}
	block, err := aes.NewCipher(key)
	if err != nil {
		return nil, err
	}
	gcm, err := cipher.NewGCM(block)
	if err != nil {
		return nil, err
	}
	aad := []byte(fmt.Sprintf("fastcat-subscription|v1|%s|%d", e.KeyID, *e.Timestamp))
	config, err := gcm.Open(nil, nonce, append(data, tag...), aad)
	if err != nil {
		return nil, errors.New("subscription authentication failed")
	}
	if !utf8.Valid(config) {
		return nil, errors.New("invalid subscription text")
	}
	return config, nil
}

func decodeField(value string, size int) ([]byte, error) {
	encoding := base64.RawStdEncoding
	if strings.ContainsAny(value, "-_") {
		encoding = base64.RawURLEncoding
	}
	b, err := encoding.Strict().DecodeString(strings.TrimRight(value, "="))
	if err != nil || len(b) == 0 || (size >= 0 && len(b) != size) {
		return nil, errors.New("invalid subscription cryptographic field")
	}
	return b, nil
}
