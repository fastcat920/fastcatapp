package main

import (
	"crypto/rand"
	"encoding/hex"
	"encoding/json"
	"errors"
	"os"
	"path/filepath"

	"fastcat-router/internal/panel"
)

type session struct {
	API       string `json:"api"`
	Origin    string `json:"origin,omitempty"`
	AllowHTTP bool   `json:"allow_http,omitempty"`
	Token     string `json:"token"`
}

func readSession(directory string) (session, error) {
	var s session
	path := filepath.Join(directory, "session.json")
	info, err := os.Lstat(path)
	if err != nil {
		return s, err
	}
	if !info.Mode().IsRegular() || info.Mode().Perm()&0077 != 0 || info.Size() > 65536 {
		return s, errors.New("invalid permissions or size for saved session")
	}
	b, err := os.ReadFile(path)
	if err != nil {
		return s, err
	}
	if json.Unmarshal(b, &s) != nil || s.Token == "" {
		return s, errors.New("invalid saved session")
	}
	return s, nil
}

func writePrivate(directory, name string, body []byte) error {
	if err := os.MkdirAll(directory, 0700); err != nil {
		return err
	}
	file, err := os.CreateTemp(directory, ".fastcat-*")
	if err != nil {
		return err
	}
	defer os.Remove(file.Name())
	if _, err = file.Write(body); err != nil {
		file.Close()
		return err
	}
	if err = file.Sync(); err != nil {
		file.Close()
		return err
	}
	if err = file.Close(); err != nil {
		return err
	}
	return os.Rename(file.Name(), filepath.Join(directory, name))
}

func writeJSON(directory, name string, payload any) error {
	body, err := json.Marshal(payload)
	if err != nil {
		return err
	}
	return writePrivate(directory, name, append(body, '\n'))
}

func loadDevice(directory string) (*panel.Device, error) {
	path := filepath.Join(directory, "device-id")
	id, err := os.ReadFile(path)
	if errors.Is(err, os.ErrNotExist) {
		var suffix [16]byte
		if _, err = rand.Read(suffix[:]); err != nil {
			return nil, err
		}
		id = []byte("dev_" + hex.EncodeToString(suffix[:]))
		if err = writePrivate(directory, "device-id", id); err != nil {
			return nil, err
		}
	} else if err != nil {
		return nil, err
	}
	if len(id) != 36 {
		return nil, errors.New("invalid local device identity")
	}
	name, err := os.Hostname()
	if err != nil || name == "" {
		name = "OpenWrt"
	}
	return &panel.Device{ID: string(id), Name: name, Platform: "openwrt"}, nil
}
