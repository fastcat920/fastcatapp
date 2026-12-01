package main

import (
	b "bytes"
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/inbound"
	"github.com/metacubex/mihomo/adapter/outbound"
	"github.com/metacubex/mihomo/adapter/outboundgroup"
	"github.com/metacubex/mihomo/adapter/provider"
	"github.com/metacubex/mihomo/common/batch"
	"github.com/metacubex/mihomo/component/dialer"
	"github.com/metacubex/mihomo/component/resolver"
	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/constant"
	cp "github.com/metacubex/mihomo/constant/provider"
	"github.com/metacubex/mihomo/hub"
	"github.com/metacubex/mihomo/hub/route"
	"github.com/metacubex/mihomo/listener"
	LC "github.com/metacubex/mihomo/listener/config"
	"github.com/metacubex/mihomo/log"
	rp "github.com/metacubex/mihomo/rules/provider"
	"github.com/metacubex/mihomo/tunnel"
	"os"
	"runtime"
	"sync"
	"time"
)

var (
	currentConfig *config.Config
	version       = 0
	isRunning     = false
	testURL       = constant.DefaultTestURL
	runLock       sync.Mutex
	mBatch, _     = batch.New[bool](context.Background(), batch.WithConcurrencyNum[bool](50))
)

type ExternalProviders []ExternalProvider

func (a ExternalProviders) Len() int           { return len(a) }
func (a ExternalProviders) Less(i, j int) bool { return a[i].Name < a[j].Name }
func (a ExternalProviders) Swap(i, j int)      { a[i], a[j] = a[j], a[i] }

func getExternalProvidersRaw() map[string]cp.Provider {
	eps := make(map[string]cp.Provider)
	for n, p := range tunnel.Providers() {
		if p.VehicleType() != cp.Compatible {
			eps[n] = p
		}
	}
	for n, p := range tunnel.RuleProviders() {
		if p.VehicleType() != cp.Compatible {
			eps[n] = p
		}
	}
	return eps
}

func toExternalProvider(p cp.Provider) (*ExternalProvider, error) {
	switch p.(type) {
	case *provider.ProxySetProvider:
		psp := p.(*provider.ProxySetProvider)
		return &ExternalProvider{
			Name:             psp.Name(),
			Type:             psp.Type().String(),
			VehicleType:      psp.VehicleType().String(),
			Count:            psp.Count(),
			UpdateAt:         psp.UpdatedAt(),
			Path:             psp.Vehicle().Path(),
			SubscriptionInfo: proxySetSubscriptionInfo(psp),
		}, nil
	case *rp.RuleSetProvider:
		rsp := p.(*rp.RuleSetProvider)
		return &ExternalProvider{
			Name:        rsp.Name(),
			Type:        rsp.Type().String(),
			VehicleType: rsp.VehicleType().String(),
			Count:       rsp.Count(),
			UpdateAt:    rsp.UpdatedAt(),
			Path:        rsp.Vehicle().Path(),
		}, nil
	default:
		return nil, errors.New("not external provider")
	}
}

// mihomo v1.19 exposes subscription details through the provider's API JSON,
// rather than a public getter on ProxySetProvider.
func proxySetSubscriptionInfo(psp *provider.ProxySetProvider) *provider.SubscriptionInfo {
	var info struct {
		SubscriptionInfo *provider.SubscriptionInfo `json:"subscriptionInfo"`
	}
	if data, err := json.Marshal(psp); err == nil {
		_ = json.Unmarshal(data, &info)
	}
	return info.SubscriptionInfo
}

func sideUpdateExternalProvider(p cp.Provider, bytes []byte) error {
	switch p.(type) {
	case *provider.ProxySetProvider:
		psp := p.(*provider.ProxySetProvider)
		_, _, err := psp.SideUpdate(bytes)
		if err == nil {
			return err
		}
		return nil
	case rp.RuleSetProvider:
		rsp := p.(*rp.RuleSetProvider)
		_, _, err := rsp.SideUpdate(bytes)
		if err == nil {
			return err
		}
		return nil
	default:
		return errors.New("not external provider")
	}
}

func updateListeners() error {
	if !isRunning {
		if runtime.GOOS != "android" && runtime.GOOS != "ios" {
			stopListeners()
		}
		return nil
	}
	if currentConfig == nil || currentConfig.General == nil {
		return nil
	}
	listeners := currentConfig.Listeners
	general := currentConfig.General
	listener.PatchInboundListeners(listeners, tunnel.Tunnel, true)
	listener.SetAllowLan(general.AllowLan)
	inbound.SetSkipAuthPrefixes(general.SkipAuthPrefixes)
	inbound.SetAllowedIPs(general.LanAllowedIPs)
	inbound.SetDisAllowedIPs(general.LanDisAllowedIPs)
	listener.SetBindAddress(general.BindAddress)
	listener.ReCreateHTTP(general.Port, tunnel.Tunnel)
	listener.ReCreateSocks(general.SocksPort, tunnel.Tunnel)
	listener.ReCreateRedir(general.RedirPort, tunnel.Tunnel)
	listener.ReCreateTProxy(general.TProxyPort, tunnel.Tunnel)
	if err := listener.ReCreateMixed(general.MixedPort, tunnel.Tunnel); err != nil {
		return err
	}
	listener.ReCreateShadowSocks(general.ShadowSocksConfig, tunnel.Tunnel)
	listener.ReCreateVmess(general.VmessConfig, tunnel.Tunnel)
	listener.ReCreateTuic(general.TuicServer, tunnel.Tunnel)
	if runtime.GOOS != "android" {
		if err := listener.ReCreateTun(general.Tun, tunnel.Tunnel); err != nil {
			return fmt.Errorf("TUN_START_FAILED: %w", err)
		}
		if general.Tun.Enable && !listener.TunListenerReady() {
			return errors.New("TUN_START_FAILED: TUN adapter was not created")
		}
	}
	return nil
}

func stopListeners() {
	if runtime.GOOS != "android" && runtime.GOOS != "ios" {
		// Legacy ports and TUN are not members of tunnel.Listeners().
		// Close them explicitly before acknowledging a desktop disconnect.
		listener.ReCreateTun(LC.Tun{}, tunnel.Tunnel)
		listener.ReCreateHTTP(0, tunnel.Tunnel)
		listener.ReCreateSocks(0, tunnel.Tunnel)
		listener.ReCreateRedir(0, tunnel.Tunnel)
		listener.ReCreateTProxy(0, tunnel.Tunnel)
		listener.ReCreateMixed(0, tunnel.Tunnel)
		listener.ReCreateShadowSocks("", tunnel.Tunnel)
		listener.ReCreateVmess("", tunnel.Tunnel)
		listener.ReCreateTuic(LC.TuicServer{}, tunnel.Tunnel)
	}
	for _, inboundListener := range tunnel.Listeners() {
		_ = inboundListener.Close()
	}
	tunnel.UpdateListeners(map[string]constant.InboundListener{})
}

func patchSelectGroup(mapping map[string]string) {
	for name, proxy := range tunnel.Proxies() {
		outbound, ok := proxy.(*adapter.Proxy)
		if !ok {
			continue
		}

		selector, ok := outbound.ProxyAdapter.(outboundgroup.SelectAble)
		if !ok {
			continue
		}

		selected, exist := mapping[name]
		if !exist {
			continue
		}

		selector.ForceSet(selected)
	}
}

func defaultSetupParams() *SetupParams {
	return &SetupParams{
		Config:      config.DefaultRawConfig(),
		TestURL:     "https://www.gstatic.com/generate_204",
		SelectedMap: map[string]string{},
	}
}

func readFile(path string) ([]byte, error) {
	if _, err := os.Stat(path); os.IsNotExist(err) {
		return nil, err
	}
	data, err := os.ReadFile(path)
	if err != nil {
		return nil, err
	}

	return data, err
}

func updateConfig(params *UpdateParams) error {
	runLock.Lock()
	defer runLock.Unlock()
	if params == nil {
		return errors.New("missing configuration update")
	}
	if err := checkSetupDeadline(params.DeadlineUnixMs); err != nil {
		return err
	}
	// The first Flutter frame may change logging before setupConfig has run.
	// Process logging does not depend on a profile and must never create one,
	// dereference an absent one, or reconfigure the VPN/TUN data plane.
	if params.LogLevel != nil && params.Tun == nil && params.AllowLan == nil &&
		params.MixedPort == nil && params.FindProcessMode == nil && params.Mode == nil &&
		params.IPv6 == nil && params.Sniffing == nil && params.TCPConcurrent == nil &&
		params.ExternalController == nil && params.Interface == nil && params.UnifiedDelay == nil {
		log.SetLevel(*params.LogLevel)
		if currentConfig != nil && currentConfig.General != nil {
			currentConfig.General.LogLevel = *params.LogLevel
		}
		return nil
	}
	if currentConfig == nil || currentConfig.General == nil {
		return errors.New("core configuration is not ready; apply a profile before updating it")
	}
	general := currentConfig.General
	if params.MixedPort != nil {
		general.MixedPort = *params.MixedPort
	}
	if params.Sniffing != nil {
		general.Sniffing = *params.Sniffing
		tunnel.SetSniffing(general.Sniffing)
	}
	if params.FindProcessMode != nil {
		general.FindProcessMode = *params.FindProcessMode
		tunnel.SetFindProcessMode(general.FindProcessMode)
	}
	if params.TCPConcurrent != nil {
		general.TCPConcurrent = *params.TCPConcurrent
		dialer.SetTcpConcurrent(general.TCPConcurrent)
	}
	if params.Interface != nil {
		general.Interface = *params.Interface
		dialer.DefaultInterface.Store(general.Interface)
	}
	if params.UnifiedDelay != nil {
		general.UnifiedDelay = *params.UnifiedDelay
		adapter.UnifiedDelay.Store(general.UnifiedDelay)
	}
	if params.Mode != nil {
		general.Mode = *params.Mode
		tunnel.SetMode(general.Mode)
	}
	if params.LogLevel != nil {
		general.LogLevel = *params.LogLevel
		log.SetLevel(general.LogLevel)
	}
	if params.IPv6 != nil {
		general.IPv6 = *params.IPv6
		resolver.DisableIPv6 = !general.IPv6
	}
	if params.ExternalController != nil {
		currentConfig.Controller.ExternalController = *params.ExternalController
		route.ReCreateServer(&route.Config{
			Addr: currentConfig.Controller.ExternalController,
		})
	}

	if params.Tun != nil {
		general.Tun.Enable = params.Tun.Enable
		general.Tun.AutoRoute = *params.Tun.AutoRoute
		general.Tun.Device = *params.Tun.Device
		general.Tun.RouteAddress = *params.Tun.RouteAddress
		general.Tun.DNSHijack = *params.Tun.DNSHijack
		general.Tun.Stack = *params.Tun.Stack
	}

	return updateListeners()
}

func setupConfig(params *SetupParams) error {
	runLock.Lock()
	defer runLock.Unlock()
	if params == nil || params.Config == nil {
		return errors.New("missing configuration")
	}
	if err := checkSetupDeadline(params.DeadlineUnixMs); err != nil {
		return err
	}
	if err := checkGeoHome(constant.Path.HomeDir(), false); err != nil {
		return err
	}
	sampleAppleMemoryStage("config.parse.before")
	nextConfig, err := config.ParseRawConfig(params.Config)
	sampleAppleMemoryStage("config.parse.after")
	if err != nil {
		// A rejected edit must never replace a working profile with an empty one.
		return err
	}
	return commitSetupConfig(params, nextConfig)
}

// Called with runLock held. A timed-out native request must not commit after
// Flutter has already reported failure and restored its previous selection.
func commitSetupConfig(params *SetupParams, nextConfig *config.Config) error {
	if err := checkSetupDeadline(params.DeadlineUnixMs); err != nil {
		return err
	}
	if params.TestURL != "" {
		testURL = params.TestURL
	} else {
		testURL = constant.DefaultTestURL
	}
	outbound.ResetFastCatH2Connections()
	currentConfig = nextConfig
	sampleAppleMemoryStage("config.apply.before")
	hub.ApplyConfig(runtimeConfigForApply(currentConfig))
	sampleAppleMemoryStage("config.apply.after")
	patchSelectGroup(params.SelectedMap)
	return updateListeners()
}

// Loading an offline desktop profile must not install system routes before Connect.
// Preserve the requested TUN flag for the next acknowledged start.
func runtimeConfigForApply(requested *config.Config) *config.Config {
	if isRunning || runtime.GOOS == "android" || runtime.GOOS == "ios" || requested.General == nil {
		return requested
	}
	quiet := *requested
	general := *requested.General
	general.Tun.Enable = false
	general.Port, general.SocksPort, general.MixedPort = 0, 0, 0
	general.RedirPort, general.TProxyPort = 0, 0
	general.ShadowSocksConfig, general.VmessConfig = "", ""
	general.TuicServer = LC.TuicServer{}
	quiet.Listeners = nil
	quiet.General = &general
	return &quiet
}

func checkSetupDeadline(deadlineUnixMs int64) error {
	if deadlineUnixMs > 0 && time.Now().UnixMilli() >= deadlineUnixMs {
		return errors.New("configuration request expired before it could be applied")
	}
	return nil
}

func UnmarshalJson(data []byte, v any) error {
	decoder := json.NewDecoder(b.NewReader(data))
	decoder.UseNumber()
	err := decoder.Decode(v)
	return err
}
