package main

import (
	"context"
	"encoding/base64"
	"errors"
	"os"
	"path/filepath"
	"strings"
	"time"

	"fastcat-router/internal/panel"
	"fastcat-router/internal/remoteconfig"
)

// Injected by build-router.sh from the shared Flutter config and build settings.
var remoteSourcesBase64, remoteKeyBase64, remoteXORBase64 string

func configuredGateways(ctx context.Context, directory string) ([]string, error) {
	sourceData, _ := base64.StdEncoding.DecodeString(remoteSourcesBase64)
	key, _ := base64.StdEncoding.DecodeString(remoteKeyBase64)
	xorKey, _ := base64.StdEncoding.DecodeString(remoteXORBase64)
	sources, err := remoteconfig.Sources(sourceData)
	if err != nil || len(key) != 32 || len(xorKey) == 0 {
		return nil, remoteconfig.ErrUnavailable
	}
	cached, age := readCachedPlatform(directory, key, string(xorKey))
	if len(cached.Gateways) > 0 && age < time.Minute {
		return cached.Gateways, nil
	}
	live, raw, err := remoteconfig.Fetch(ctx, sources, key, string(xorKey))
	if err == nil && !cached.NewerThan(live) {
		// A cache write failure must not prevent use of a verified live config.
		_ = writePrivate(directory, remoteCacheName, raw)
		return live.Gateways, nil
	}
	if len(cached.Gateways) > 0 {
		return cached.Gateways, nil
	}
	return nil, remoteconfig.ErrUnavailable
}

const remoteCacheName = "remote-config-v2.json"

func readCachedPlatform(directory string, key []byte, xorKey string) (remoteconfig.Config, time.Duration) {
	cachePath := filepath.Join(directory, remoteCacheName)
	info, err := os.Lstat(cachePath)
	if err != nil || !info.Mode().IsRegular() || info.Size() > remoteconfig.MaxEnvelope {
		return remoteconfig.Config{}, 0
	}
	age := time.Since(info.ModTime())
	if age < 0 || age >= remoteconfig.CacheTTL {
		return remoteconfig.Config{}, age
	}
	raw, err := os.ReadFile(cachePath)
	if err != nil {
		return remoteconfig.Config{}, age
	}
	config, _ := remoteconfig.Decode(raw, key, xorKey)
	return config, age
}

func cachedPlatformConfig(directory string) remoteconfig.Config {
	key, _ := base64.StdEncoding.DecodeString(remoteKeyBase64)
	xorKey, _ := base64.StdEncoding.DecodeString(remoteXORBase64)
	config, _ := readCachedPlatform(directory, key, string(xorKey))
	return config
}

func selectGateway(ctx context.Context, directory, preferred string) (*panel.Client, string, error) {
	addresses, err := configuredGateways(ctx, directory)
	if err != nil {
		return nil, "", err
	}
	// Preserve the existing session's gateway only while OSS still lists it.
	ordered := make([]string, 0, len(addresses))
	for _, addr := range addresses {
		if addr == preferred {
			ordered = append(ordered, addr)
			break
		}
	}
	for _, addr := range addresses {
		if addr != preferred {
			ordered = append(ordered, addr)
		}
	}
	type candidate struct {
		client *panel.Client
		ready  bool
	}
	results := make([]chan candidate, len(ordered))
	probes, cancel := context.WithTimeout(ctx, 3*time.Second)
	defer cancel()
	for i, address := range ordered {
		results[i] = make(chan candidate, 1)
		go func(reply chan candidate) {
			// HTTP is accepted only for routes provided by signed OSS, as on other FastCat clients.
			client, err := panel.New(address, true)
			reply <- candidate{client, err == nil && client.Probe(probes)}
		}(results[i])
	}
	// Prefer HTTPS for a new login when both protocols are configured.
	if preferred == "" {
		for i, addr := range ordered {
			if strings.HasPrefix(addr, "https://") {
				c := <-results[i]
				if c.ready {
					return c.client, addr, nil
				}
			}
		}
	}
	for i, addr := range ordered {
		if preferred == "" && strings.HasPrefix(addr, "https://") {
			continue
		}
		c := <-results[i]
		if c.ready {
			return c.client, addr, nil
		}
	}
	return nil, "", errors.New("could not reach any configured FastCat gateway")
}
