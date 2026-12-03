package main

import (
	"context"
	_ "embed"
	"encoding/json"
	"errors"
	"flag"
	"fmt"
	"io"
	"net/http"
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

//go:embed VERSION
var sourceVersion string

var buildVersion string

func main() {
	healthProxy := flag.String("health-proxy", "", "local Mihomo proxy URL for a connectivity check")
	core := flag.String("core", "/usr/bin/fastcat-router-core", "path to FastCat Mihomo")
	directory := flag.String("dir", "/etc/fastcat-router", "configuration directory")
	keyPath := flag.String("keys", "", "private JSON file mapping key IDs to encoded keys")
	api := flag.String("api", "", "FCboard API base URL (including /api/v1)")
	allowHTTP := flag.Bool("allow-http", false, "allow plain HTTP for the API and subscription download")
	saveSession := flag.Bool("save-session", false, "save the device session for refresh")
	runtimeHome := flag.String("runtime-home", "", "existing Mihomo data directory for Router runtime validation")
	subscriptionOrigin := flag.String("subscription-origin", "", "override subscription download origin (scheme and host only)")
	email := flag.String("email", "", "FastCat account email for login")
	version := flag.Bool("version", false, "print the FastCat Router version")
	flag.Usage = func() {
		fmt.Fprintln(flag.CommandLine.Output(), "Usage: fastcat-router [options] login | stage | sync | plan | heartbeat | health | control")
		flag.PrintDefaults()
	}
	flag.Parse()
	if *version {
		if buildVersion == "" {
			buildVersion = strings.TrimSpace(sourceVersion)
		}
		fmt.Println(buildVersion)
		return
	}
	if flag.NArg() != 1 {
		flag.Usage()
		os.Exit(2)
	}
	if flag.Arg(0) == "control" {
		if err := control(*directory, *core, *runtimeHome); err != nil {
			fmt.Fprintln(os.Stderr, err)
			os.Exit(1)
		}
		return
	}
	if flag.Arg(0) == "health" {
		if err := checkProxy(*healthProxy); err != nil {
			fmt.Fprintln(os.Stderr, err)
			os.Exit(1)
		}
		return
	}
	if err := run(flag.Arg(0), *core, *directory, *keyPath, *api, *email, *subscriptionOrigin, *runtimeHome, *allowHTTP, *saveSession); err != nil {
		fmt.Fprintln(os.Stderr, err)
		if errors.Is(err, panel.ErrDeviceRevoked) && flag.Arg(0) != "login-web" {
			if markErr := writePrivate(*directory, "device-blocked", []byte("Device authorization ended\n")); markErr != nil {
				fmt.Fprintln(os.Stderr, markErr)
			}
			os.Exit(3)
		}
		os.Exit(1)
	}
}

func run(command, core, directory, keyPath, api, email, origin, runtimeHome string, allowHTTP, saveSession bool) error {
	if command == "plan" || command == "heartbeat" || command == "sync" || command == "platform-status" {
		return savedCommand(command, core, directory, keyPath, runtimeHome)
	}
	var password []byte
	if command == "login-web" {
		var request struct {
			API, Email, Password, Origin string
		}
		if json.NewDecoder(io.LimitReader(os.Stdin, 16<<10)).Decode(&request) != nil ||
			strings.TrimSpace(request.Email) == "" || len(request.Password) == 0 || len(request.Password) > 4096 {
			return errors.New("invalid login request")
		}
		api, email, origin = strings.TrimSpace(request.API), request.Email, strings.TrimSpace(request.Origin)
		password = []byte(request.Password)
		command, allowHTTP, saveSession = "login", false, true
	}
	defer func() { clear(password) }()
	if command != "login" && command != "stage" {
		return errors.New("expected login, stage, sync, plan, or heartbeat")
	}
	keys, err := loadKeys(keyPath)
	if err != nil {
		return err
	}
	var body []byte
	var s session
	var info panel.SubscriptionInfo
	if command == "login" {
		s = session{API: api, Origin: origin, AllowHTTP: allowHTTP}
		client, err := panelClient(s)
		if err != nil {
			return err
		}
		var device *panel.Device
		if saveSession {
			device, err = loadDevice(directory)
			if err != nil {
				return err
			}
		}
		if password == nil {
			password, err = readPassword(email)
			if err != nil {
				return err
			}
		}
		s.Token, err = client.Login(context.Background(), strings.TrimSpace(email), string(password), device)
		if err != nil {
			return fmt.Errorf("login: %w", err)
		}
		info, err = client.Info(context.Background(), s.Token)
		if err != nil {
			return err
		}
		body, err = client.Download(context.Background(), info, subscriptionFlags)
		if err != nil {
			return fmt.Errorf("subscription: %w", err)
		}
	} else {
		body, err = io.ReadAll(io.LimitReader(os.Stdin, maxEnvelope+1))
		if err != nil {
			return err
		}
	}
	if err := stageSubscription(core, directory, runtimeHome, body, keys); err != nil {
		return err
	}
	if command == "login" && saveSession {
		if err := writeJSON(directory, "plan.json", info.Plan); err != nil {
			return err
		}
		if err := writeJSON(directory, "session.json", s); err != nil {
			return err
		}
		if err := os.Remove(filepath.Join(directory, "device-blocked")); err != nil && !errors.Is(err, os.ErrNotExist) {
			return err
		}
	}
	fmt.Println("Validated candidate stored in", filepath.Join(directory, "candidate.yaml"))
	return nil
}

var subscriptionFlags = url.Values{
	"flag": {"fastcat-v1"}, "fc_fcn": {"1"}, "fc_fcn_pin": {"1"}, "fc_fcn3": {"1"},
}

func panelClient(s session) (*panel.Client, error) {
	client, err := panel.New(s.API, s.AllowHTTP)
	if err != nil {
		return nil, err
	}
	if s.Origin != "" {
		if err := client.SetSubscriptionOrigin(s.Origin); err != nil {
			return nil, fmt.Errorf("subscription origin: %w", err)
		}
	}
	return client, nil
}

func savedCommand(command, core, directory, keyPath, runtimeHome string) error {
	s, err := readSession(directory)
	if err != nil {
		return err
	}
	client, err := panelClient(s)
	if err != nil {
		return err
	}
	ctx := context.Background()
	if command == "platform-status" {
		ctx, cancel := context.WithTimeout(ctx, 4*time.Second)
		defer cancel()
		_, err := client.Info(ctx, s.Token)
		return err
	}
	if command == "heartbeat" {
		// FCboard gateway-managed sessions carry the dg_ prefix.
		if strings.HasPrefix(strings.TrimPrefix(s.Token, "Bearer "), "dg_") {
			return client.Heartbeat(ctx, s.Token)
		}
		return nil
	}
	info, err := client.Info(ctx, s.Token)
	if err != nil {
		return err
	}
	if command == "plan" {
		return json.NewEncoder(os.Stdout).Encode(info.Plan)
	}
	keys, err := loadKeys(keyPath)
	if err != nil {
		return err
	}
	body, err := client.Download(ctx, info, subscriptionFlags)
	if err != nil {
		return err
	}
	if err := stageSubscription(core, directory, runtimeHome, body, keys); err != nil {
		return err
	}
	return writeJSON(directory, "plan.json", info.Plan)
}

func stageSubscription(core, directory, runtimeHome string, body []byte, keys map[string]string) error {
	if len(body) > maxEnvelope {
		return errors.New("subscription response exceeds 8 MiB")
	}
	config, err := subscription.Decode(body, keys)
	if err != nil {
		return err
	}
	ctx, cancel := context.WithTimeout(context.Background(), 30*time.Second)
	defer cancel()
	if runtimeHome == "" {
		return coreconfig.Stage(ctx, core, directory, config)
	}
	previous, err := os.ReadFile(filepath.Join(directory, "runtime.yaml"))
	if err != nil {
		return err
	}
	runtime, err := coreconfig.Runtime(config, previous)
	if err != nil {
		return err
	}
	if err := coreconfig.Validate(ctx, core, runtimeHome, runtime); err != nil {
		return err
	}
	if err := writePrivate(directory, "candidate.yaml", config); err != nil {
		return err
	}
	return writePrivate(directory, "runtime.next.yaml", runtime)
}

func readPassword(email string) ([]byte, error) {
	if strings.TrimSpace(email) == "" {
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
	if len(password) == 0 {
		return nil, errors.New("password is required")
	}
	return password, nil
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

func checkProxy(raw string) error {
	proxy, err := url.Parse(raw)
	if err != nil || proxy.Scheme != "http" || proxy.Hostname() == "" {
		return errors.New("invalid local proxy URL")
	}
	client := http.Client{Transport: &http.Transport{Proxy: http.ProxyURL(proxy)}, Timeout: 10 * time.Second}
	response, err := client.Get("https://www.gstatic.com/generate_204")
	if err != nil {
		return errors.New("proxy health request failed")
	}
	defer response.Body.Close()
	if response.StatusCode != http.StatusNoContent {
		return errors.New("proxy health request did not return HTTP 204")
	}
	return nil
}
