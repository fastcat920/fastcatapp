//go:build (ios || (darwin && macos_packet_tunnel)) && cgo

package main

/*
#include <stdlib.h>
*/
import "C"
import (
	"core/applepacket"
	"encoding/json"
	"log"
	"os"
	"path/filepath"
	"sync"
	"time"
	"unsafe"

	"github.com/metacubex/mihomo/component/resource"
	"github.com/metacubex/mihomo/config"
	MC "github.com/metacubex/mihomo/constant"
	"go.yaml.in/yaml/v3"
)

//export fastCatSupportsV2
func fastCatSupportsV2() C.int { return 2 }

// ClashCore_init initialises the mihomo core.
// homeDir: path to writable directory for config/cache files.
// config:  raw YAML config string.
// Returns 0 on success, non-zero on failure.
//
// NetworkExtension owns the TUN device. A separate public packetFlow bridge
// connects to the userspace stack; YAML TUN remains disabled so config reloads
// cannot create a second device or take over OS routing inside the sandbox.
//
//export ClashCore_init
func ClashCore_init(homeDir *C.char, configYaml *C.char) C.int {
	return initIOSCore(homeDir, configYaml, false)
}

//export ClashCore_init_probe
func ClashCore_init_probe(homeDir *C.char, configYaml *C.char) C.int {
	return initIOSCore(homeDir, configYaml, true)
}

var iosInitializationError string

//export ClashCore_initialization_error
func ClashCore_initialization_error() *C.char {
	return C.CString(iosInitializationError)
}

func initIOSCore(homeDir *C.char, configYaml *C.char, probe bool) C.int {
	iosInitializationError = ""
	started := time.Now()
	log.Printf("[IOSCore] initialization begin probe=%v", probe)
	defer func() { log.Printf("[IOSCore] initialization returned after %s", time.Since(started)) }()
	configureAppleMemory()
	sampleAppleMemoryStage("init.begin")
	defer sampleAppleMemoryStage("init.return")
	homeDirStr := C.GoString(homeDir)
	configStr := C.GoString(configYaml)
	var cacheOptions struct {
		ProviderCache *resource.CacheEncryption `yaml:"fastcat-provider-cache"`
		SelectedMap   map[string]string         `yaml:"fastcat-selected-map"`
		AddedRules    []string                  `yaml:"fastcat-added-rules"`
	}
	if err := yaml.Unmarshal([]byte(configStr), &cacheOptions); err != nil {
		return 2
	}

	sampleAppleMemoryStage("init.cache_options_parsed")

	// Initialise clash home directory
	initParams := InitParams{
		HomeDir:       homeDirStr,
		ProviderCache: cacheOptions.ProviderCache,
	}
	initData, _ := json.Marshal(initParams)
	if !handleInitClash(string(initData)) {
		log.Print("[IOSCore] home/cache initialization failed")
		return 1
	}
	sampleAppleMemoryStage("init.home_ready")
	// Startup must not depend on downloading routing databases before VPN works.
	// Swift seeds these from the app bundle into the shared container.
	for _, path := range []string{MC.Path.GeoIP(), MC.Path.GeoSite(), MC.Path.ASN(), MC.Path.MMDB()} {
		info, err := os.Stat(path)
		if err != nil || info.Size() == 0 {
			log.Printf("[IOSCore] missing bundled routing database: %s", filepath.Base(path))
			return 6
		}
	}
	log.Print("[IOSCore] home/cache ready; parsing profile")

	if configStr == "" {
		return 2
	}

	// Parse YAML into RawConfig. Previously we passed raw YAML to
	// handleSetupConfig which expects JSON-encoded SetupParams — that
	// caused UnmarshalJson to fail silently, so mihomo never started
	// and all nodes showed timeout.
	rawCfg, err := config.UnmarshalRawConfig([]byte(configStr))
	if err != nil {
		return 2
	}

	sampleAppleMemoryStage("init.yaml_parsed")

	rawCfg.Rule = append(cacheOptions.AddedRules, rawCfg.Rule...)

	// Force iOS-specific config overrides on the parsed config object.
	patchConfigForIOS(rawCfg)
	if probe {
		rawCfg = probeIOSConfig(rawCfg)
	}

	params := &SetupParams{
		Config:      rawCfg,
		TestURL:     "https://www.gstatic.com/generate_204",
		SelectedMap: map[string]string{},
	}
	if err := setupConfig(params); err != nil {
		iosInitializationError = err.Error()
		log.Printf("[IOSCore] configuration initialization failed: %v", err)
		return 3
	}
	sampleAppleMemoryStage("init.config_ready")
	log.Print("[IOSCore] configuration ready")
	if !probe {
		for group, selected := range cacheOptions.SelectedMap {
			if selected == "" {
				continue
			}
			payload, _ := json.Marshal(map[string]string{"group-name": group, "proxy-name": selected})
			done := make(chan string, 1)
			handleChangeProxy(string(payload), func(response string) { done <- response })
			if response := <-done; response != "" {
				log.Print("[IOSCore] saved proxy selection could not be restored")
				return 5
			}
		}
	}

	// Start listener
	if !probe && !handleStartListener() {
		return 4
	}
	return 0
}

// Keep OS device creation disabled: the separately managed packetFlow stack
// forwards packets. Retain a loopback listener for diagnostics and enable DNS.
func patchConfigForIOS(cfg *config.RawConfig) {
	patchAppleMemoryConfig(cfg)
	// The separately managed packetFlow stack survives configuration reloads.
	cfg.Tun.Enable = false

	// Diagnostic proxy must not expose a listener to other LAN devices.
	cfg.AllowLan = false
	cfg.BindAddress = "127.0.0.1"

	// Ensure mixed-port exists (default 7890)
	if cfg.MixedPort == 0 {
		cfg.MixedPort = 7890
	}

	// Enable DNS with fake-ip mode. This is critical for iOS in China:
	// - External DNS (8.8.8.8, 1.1.1.1) are blocked/polluted
	// - fake-ip returns synthetic IPs from 198.18.0.1/16 for all domains
	// - When the proxy connection is made, mihomo resolves the real IP
	//   through the proxy server, bypassing local DNS pollution
	cfg.DNS.Enable = true
	cfg.DNS.Listen = "127.0.0.1:6053"
	cfg.DNS.EnhancedMode = MC.DNSFakeIP
	cfg.DNS.FakeIPRange = "198.18.0.1/16"
	cfg.DNS.FakeIPFilter = []string{
		"*.lan",
		"*.local",
		"localhost",
		"+.msftconnecttest.com",
		"+.msftncsi.com",
	}

	// Nameservers for mihomo's internal resolution.
	// Chinese-accessible DNS for direct/bypass domains.
	if len(cfg.DNS.NameServer) == 0 {
		cfg.DNS.NameServer = []string{
			"223.5.5.5",
			"119.29.29.29",
		}
	}
	// Fallback DNS for foreign domains — resolved through proxy tunnel,
	// so these don't need to be directly reachable from China.
	if len(cfg.DNS.Fallback) == 0 {
		cfg.DNS.Fallback = []string{
			"8.8.8.8",
			"1.1.1.1",
		}
	}
}

// ClashCore_get_mixed_port returns the mixed-port that mihomo is listening on.
// Returns 0 if not yet initialised.
//
//export ClashCore_get_mixed_port
func ClashCore_get_mixed_port() C.int {
	if currentConfig == nil {
		return 0
	}
	return C.int(currentConfig.General.MixedPort)
}

// ClashCore_shutdown stops all listeners and shuts down the core.
//
//export ClashCore_shutdown
func ClashCore_shutdown() {
	ClashCore_stop_packets()
	handleStopListener()
	handleStopLog()
	handleShutdown()
}

// ClashCore_invoke dispatches a method call to the core and returns the result
// as a C string. The caller must free the returned pointer with ClashCore_free.
//
//export ClashCore_invoke
func ClashCore_invoke(method *C.char, data *C.char) *C.char {
	methodStr := C.GoString(method)
	var dataStr string
	if data != nil {
		dataStr = C.GoString(data)
	}

	// Build an Action and dispatch through handleAction
	action := &Action{
		Id:     "ios",
		Method: Method(methodStr),
	}
	if dataStr != "" {
		action.Data = dataStr
	}

	// Synchronous result channel
	ch := make(chan string, 1)
	result := ActionResult{
		Id:     action.Id,
		Method: action.Method,
		Port:   -1,
	}

	// Override the send method to capture the result synchronously
	go func() {
		switch action.Method {
		case initClashMethod:
			data, _ := json.Marshal(handleInitClash(dataStr))
			ch <- string(data)
		case getIsInitMethod:
			data, _ := json.Marshal(handleGetIsInit())
			ch <- string(data)
		case forceGcMethod:
			handleForceGc()
			ch <- "true"
		case shutdownMethod:
			data, _ := json.Marshal(handleShutdown())
			ch <- string(data)
		case validateConfigMethod:
			ch <- handleValidateConfig([]byte(dataStr))
		case checkGeoDataMethod:
			ch <- handleCheckGeoData()
		case updateConfigMethod:
			ch <- handleUpdateConfig([]byte(dataStr))
		case setupConfigMethod:
			params := defaultSetupParams()
			if err := UnmarshalJson([]byte(dataStr), params); err != nil {
				ch <- err.Error()
			} else if params.Config == nil {
				ch <- "missing configuration"
			} else {
				patchConfigForIOS(params.Config)
				if err := setupConfig(params); err != nil {
					ch <- err.Error()
				} else {
					ch <- ""
				}
			}
		case Method("setupConfigYaml"):
			raw, err := config.UnmarshalRawConfig([]byte(dataStr))
			if err != nil {
				ch <- err.Error()
				break
			}
			patchConfigForIOS(raw)
			params := defaultSetupParams()
			params.Config = raw
			if err := setupConfig(params); err != nil {
				ch <- err.Error()
			} else {
				ch <- ""
			}
		case getProxiesMethod:
			data, _ := json.Marshal(handleGetProxies())
			ch <- string(data)
		case changeProxyMethod:
			handleChangeProxy(dataStr, func(value string) {
				ch <- value
			})
		case getTrafficMethod:
			ch <- handleGetTraffic()
		case getTotalTrafficMethod:
			ch <- handleGetTotalTraffic()
		case resetTrafficMethod:
			handleResetTraffic()
			ch <- "true"
		case asyncTestDelayMethod:
			handleAsyncTestDelay(dataStr, func(value string) {
				ch <- value
			})
		case diagnoseProxyMethod:
			ch <- handleDiagnoseProxy(dataStr)
		case cancelStreamingProbesMethod:
			cancelStreamingProbes(dataStr)
			ch <- "ok"
		case streamingProbeMethod:
			ch <- handleStreamingProbe(dataStr)
		case getConnectionsMethod:
			ch <- handleGetConnections()
		case closeConnectionsMethod:
			data, _ := json.Marshal(handleCloseConnections())
			ch <- string(data)
		case resetConnectionsMethod:
			data, _ := json.Marshal(handleResetConnections())
			ch <- string(data)
		case clearNetworkCachesMethod:
			data, _ := json.Marshal(handleClearNetworkCaches())
			ch <- string(data)
		case closeConnectionMethod:
			data, _ := json.Marshal(handleCloseConnection(dataStr))
			ch <- string(data)
		case getExternalProvidersMethod:
			ch <- handleGetExternalProviders()
		case getExternalProviderMethod:
			ch <- handleGetExternalProvider(dataStr)
		case startLogMethod:
			handleStartLog()
			ch <- "true"
		case stopLogMethod:
			handleStopLog()
			ch <- "true"
		case drainLogsMethod:
			ch <- handleDrainLogs()
		case startListenerMethod:
			data, _ := json.Marshal(handleStartListener())
			ch <- string(data)
		case stopListenerMethod:
			data, _ := json.Marshal(handleStopListener())
			ch <- string(data)
		case getConfigMethod:
			config, err := handleGetConfig(dataStr)
			if err != nil {
				ch <- ""
			} else {
				data, _ := json.Marshal(config)
				ch <- string(data)
			}
		case getConfigContentMethod:
			config, err := handleGetConfigContent(dataStr)
			if err != nil {
				ch <- ""
			} else {
				data, _ := json.Marshal(config)
				ch <- string(data)
			}
		case setStateMethod:
			handleSetState(dataStr)
			ch <- "true"
		case getMemoryMethod:
			handleGetMemory(func(value string) {
				ch <- value
			})
		case getCountryCodeMethod:
			handleGetCountryCode(dataStr, func(value string) {
				ch <- value
			})
		default:
			_ = result
			ch <- ""
		}
	}()

	resultStr := <-ch
	return C.CString(resultStr)
}

// ClashCore_free frees a C string returned by ClashCore_invoke.
//
//export ClashCore_free
func ClashCore_free(p *C.char) {
	if p != nil {
		C.free(unsafe.Pointer(p))
	}
}

var applePackets struct {
	sync.Mutex
	bridge     *applepacket.Bridge
	generation uint64
}

//export ClashCore_start_packets
func ClashCore_start_packets() C.ulonglong {
	applePackets.Lock()
	defer applePackets.Unlock()
	if applePackets.bridge != nil {
		return C.ulonglong(applePackets.generation)
	}
	sampleAppleMemoryStage("packet_stack.before")
	defer sampleAppleMemoryStage("packet_stack.after")
	b, err := applepacket.New()
	if err != nil {
		return 0
	}
	applePackets.generation++
	applePackets.bridge = b
	return C.ulonglong(applePackets.generation)
}

func packetBridge(generation C.ulonglong) *applepacket.Bridge {
	applePackets.Lock()
	defer applePackets.Unlock()
	if uint64(generation) != applePackets.generation {
		return nil
	}
	return applePackets.bridge
}

//export ClashCore_stop_packets
func ClashCore_stop_packets() {
	applePackets.Lock()
	b := applePackets.bridge
	applePackets.bridge = nil
	applePackets.Unlock()
	if b != nil {
		_ = b.Close()
	}
}

//export ClashCore_write_packet
func ClashCore_write_packet(generation C.ulonglong, data *C.uint8_t, length C.int) C.int {
	b := packetBridge(generation)
	if b == nil || data == nil || length <= 0 || length > 65535 {
		return -1
	}
	if err := b.Inject(unsafe.Slice((*byte)(unsafe.Pointer(data)), int(length))); err != nil {
		return -1
	}
	return 0
}

//export ClashCore_read_packet
func ClashCore_read_packet(generation C.ulonglong, data *C.uint8_t, capacity C.int) C.int {
	b := packetBridge(generation)
	if b == nil || data == nil || capacity <= 0 || capacity > 65535 {
		return -1
	}
	n, err := b.Receive(unsafe.Slice((*byte)(unsafe.Pointer(data)), int(capacity)))
	if err != nil {
		return -1
	}
	return C.int(n)
}

// sendMessage is a no-op on iOS. Core logs are stored by handleStartLog and
// drained through ClashCore_invoke; other async events use direct IPC calls.
func sendMessage(message Message) {
}

// send — iOS no-op for ActionResult.send(). On non-iOS platforms this
// sends the result back to the Dart isolate via dart-bridge; on iOS
// ClashCore_invoke uses Go channels directly.
func (result ActionResult) send() {
	// Intentionally empty.
}

// nextHandle — iOS doesn't have Android-specific actions
func nextHandle(action *Action, result ActionResult) bool {
	return false
}

//export fastCatSupportsFCN
func fastCatSupportsFCN() C.int { return 3 }
