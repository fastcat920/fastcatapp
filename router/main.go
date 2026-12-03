package main

import (
	"context"
	"encoding/json"
	"errors"
	"flag"
	"fmt"
	"io"
	"net/url"
	"os"
	"path/filepath"
	"strings"
	"time"

	"fastcat-router/internal/coreconfig"
	"fastcat-router/internal/panel"
	"fastcat-router/internal/subscription"
	"golang.org/x/term"
)

const maxEnvelope = 8 << 20

func main() {
	core := flag.String("core", "/usr/bin/fastcat-router-core", "path to FastCat Mihomo")
	directory := flag.String("dir", "/etc/fastcat-router", "configuration directory")
	keyPath := flag.String("keys", "", "private JSON file mapping key IDs to encoded keys")
	api := flag.String("api", "", "FCboard HTTPS API base URL (including /api/v1)")
	email := flag.String("email", "", "FastCat account email for login")
	flag.Usage = func() {
		fmt.Fprintln(flag.CommandLine.Output(), "Usage: fastcat-router [options] login | stage")
		flag.PrintDefaults()
	}
	flag.Parse()
	if flag.NArg() != 1 || (flag.Arg(0) != "stage" && flag.Arg(0) != "login") || *keyPath == "" {
		flag.Usage()
		os.Exit(2)
	}
	if err := run(flag.Arg(0), *core, *directory, *keyPath, *api, *email); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	fmt.Println("Validated candidate stored in", filepath.Join(*directory, "candidate.yaml"))
}

func run(command, core, directory, keyPath, api, email string) error {
	keys, err := loadKeys(keyPath)
	if err != nil {
		return err
	}
	var body []byte
	if command == "login" {
		body, err = loginAndFetch(api, email)
	} else {
		body, err = io.ReadAll(io.LimitReader(os.Stdin, maxEnvelope+1))
	}
	if err != nil {
		return err
	}
	if len(body) > maxEnvelope {
		return errors.New("subscription response exceeds 8 MiB")
	}
	config, err := subscription.Decode(body, keys)
	if err != nil {
		return err
	}
	ctx, cancel := context.WithTimeout(context.Background(), 30*time.Second)
	defer cancel()
	return coreconfig.Stage(ctx, core, directory, config)
}

func loginAndFetch(api, email string) ([]byte, error) {
	client, err := panel.New(api)
	if err != nil {
		return nil, err
	}
	email = strings.TrimSpace(email)
	if email == "" {
		return nil, errors.New("specify the account with -email")
	}
	tty, err := os.OpenFile("/dev/tty", os.O_RDWR, 0)
	if err != nil {
		return nil, errors.New("login requires an interactive terminal")
	}
	defer tty.Close()
	fmt.Fprint(tty, "FastCat password: ")
	password, err := term.ReadPassword(int(tty.Fd()))
	fmt.Fprintln(tty)
	if err != nil {
		return nil, errors.New("could not read password")
	}
	defer clear(password)
	if len(password) == 0 {
		return nil, errors.New("password is required")
	}
	return fetchSubscription(context.Background(), client, email, string(password))
}

func fetchSubscription(ctx context.Context, client *panel.Client, email, password string) ([]byte, error) {
	token, err := client.Login(ctx, email, password)
	if err != nil {
		return nil, fmt.Errorf("login: %w", err)
	}
	flags := url.Values{
		"flag":       {"fastcat-v1"},
		"fc_fcn":     {"1"},
		"fc_fcn_pin": {"1"},
		"fc_fcn3":    {"1"},
	}
	body, err := client.Subscription(ctx, token, flags)
	if err != nil {
		return nil, fmt.Errorf("subscription: %w", err)
	}
	return body, nil
}

func loadKeys(keyPath string) (map[string]string, error) {
	file, err := os.Open(keyPath)
	if err != nil {
		return nil, err
	}
	defer file.Close()
	info, err := file.Stat()
	if err != nil {
		return nil, err
	}
	if !info.Mode().IsRegular() || info.Mode().Perm()&0077 != 0 || info.Size() > 65536 {
		return nil, errors.New("keys must be in a private regular file of at most 64 KiB")
	}
	var keys map[string]string
	if err := json.NewDecoder(io.LimitReader(file, 65536)).Decode(&keys); err != nil {
		return nil, errors.New("invalid subscription key file")
	}
	if len(keys) == 0 {
		return nil, errors.New("subscription key file is empty")
	}
	return keys, nil
}
