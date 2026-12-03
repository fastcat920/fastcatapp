package coreconfig

import (
	"context"
	"errors"
	"os"
	"os/exec"
	"path/filepath"
)

// Stage atomically publishes an authenticated, validated candidate. Runtime
// activation and health-check rollback are handled separately.
func Stage(ctx context.Context, binary, directory string, config []byte) error {
	return validate(ctx, binary, directory, config, true)
}

func Validate(ctx context.Context, binary, directory string, config []byte) error {
	return validate(ctx, binary, directory, config, false)
}

func validate(ctx context.Context, binary, directory string, config []byte, publish bool) error {
	if err := os.MkdirAll(directory, 0700); err != nil {
		return err
	}
	directory, err := filepath.Abs(directory)
	if err != nil {
		return err
	}
	file, err := os.CreateTemp(directory, ".candidate-*")
	if err != nil {
		return err
	}
	defer os.Remove(file.Name())
	_, writeErr := file.Write(config)
	syncErr := file.Sync()
	closeErr := file.Close()
	if err := errors.Join(writeErr, syncErr, closeErr); err != nil {
		return err
	}
	check := exec.CommandContext(ctx, binary, "-d", directory, "-t", "-f", file.Name())
	if err := check.Run(); err != nil {
		// Mihomo can print subscription details when parsing fails.
		return errors.New("FastCat core could not validate the configuration")
	}
	if !publish {
		return nil
	}
	return os.Rename(file.Name(), filepath.Join(directory, "candidate.yaml"))
}
