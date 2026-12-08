package panel

import (
	"bytes"
	"context"
	"crypto/tls"
	"crypto/x509"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net"
	"net/http"
	"net/http/httptrace"
	"net/url"
	"strings"
	"sync/atomic"
	"syscall"
	"time"
)

// fastCatClientVersion follows the shared desktop release and is set by the Router builders.
var fastCatClientVersion = "3.6.5"

type Client struct {
	base               *url.URL
	allowHTTP          bool
	transport          *http.Client
	subscriptionOrigin *url.URL
}

var ErrDeviceRevoked = errors.New("FastCat device authorization ended")

func explicitDeviceRevocation(reader io.Reader) bool {
	var body struct {
		Code string `json:"code"`
	}
	if json.NewDecoder(io.LimitReader(reader, 64<<10)).Decode(&body) != nil {
		return false
	}
	switch body.Code {
	case "DEVICE_KICKED_BY_NEW_LOGIN", "DEVICE_REVOKED", "DEVICE_SESSION_EXPIRED", "DEVICE_SESSION_INVALID":
		return true
	default:
		return false
	}
}

func New(raw string, allowHTTP bool) (*Client, error) {
	base, err := serviceURL(raw, allowHTTP)
	if err != nil {
		return nil, fmt.Errorf("panel API: %w", err)
	}
	if base.RawQuery != "" || base.Fragment != "" {
		return nil, errors.New("panel API URL cannot contain a query or fragment")
	}
	return &Client{base: base, allowHTTP: allowHTTP, transport: &http.Client{
		Timeout:       20 * time.Second,
		CheckRedirect: func(*http.Request, []*http.Request) error { return http.ErrUseLastResponse },
	}}, nil
}

// SetSubscriptionOrigin uses an explicit alternate origin while preserving the
// subscription path and token provided by the panel.
func (c *Client) SetSubscriptionOrigin(raw string) error {
	origin, err := serviceURL(raw, c.allowHTTP)
	if err != nil {
		return err
	}
	if (origin.Path != "" && origin.Path != "/") || origin.RawQuery != "" || origin.Fragment != "" {
		return errors.New("subscription origin must contain only scheme and host")
	}
	c.subscriptionOrigin = origin
	return nil
}

func serviceURL(raw string, allowHTTP bool) (*url.URL, error) {
	u, err := url.Parse(strings.TrimSpace(raw))
	if err != nil || u.Hostname() == "" || u.User != nil {
		return nil, errors.New("expected a service URL without embedded credentials")
	}
	switch u.Scheme {
	case "https":
		return u, nil
	case "http":
		if allowHTTP {
			return u, nil
		}
		return nil, errors.New("HTTP URL requires -allow-http")
	default:
		return nil, errors.New("expected an HTTP or HTTPS service URL")
	}
}

type Device struct {
	ID       string `json:"device_id"`
	Name     string `json:"device_name"`
	Platform string `json:"platform"`
}

// Probe checks gateway availability without transmitting credentials.
func (c *Client) Probe(ctx context.Context) bool {
	_, _, err := c.requestOnce(ctx, http.MethodGet, c.base.JoinPath("guest/comm/config"), "", nil, 1<<20)
	return err == nil
}

func (c *Client) Login(ctx context.Context, email, password string, device *Device) (string, error) {
	payload, err := json.Marshal(struct {
		Email    string `json:"email"`
		Password string `json:"password"`
		*Device
	}{email, password, device})
	if err != nil {
		return "", err
	}
	var result struct {
		AuthData string `json:"auth_data"`
		Token    string `json:"token"`
	}
	if err := c.api(ctx, "POST", "passport/auth/login", "", payload, &result); err != nil {
		return "", err
	}
	if result.AuthData != "" {
		return result.AuthData, nil
	}
	if result.Token != "" {
		return result.Token, nil
	}
	return "", errors.New("panel did not issue a session")
}

type Plan struct {
	Upload    int64           `json:"u"`
	Download  int64           `json:"d"`
	Limit     int64           `json:"transfer_enable"`
	Expires   *int64          `json:"expired_at"`
	NextReset *int64          `json:"next_reset_at,omitempty"`
	ResetDay  json.RawMessage `json:"reset_day,omitempty"`
	Details   struct {
		Name string `json:"name"`
	} `json:"plan"`
}
type SubscriptionInfo struct {
	Plan
	URL string `json:"subscribe_url"`
}

func (c *Client) Info(ctx context.Context, token string) (SubscriptionInfo, error) {
	var info SubscriptionInfo
	err := c.api(ctx, "GET", "user/getSubscribe", token, nil, &info)
	if err != nil {
		return info, fmt.Errorf("getSubscribe: %w", err)
	}
	return info, nil
}
func (c *Client) Subscription(ctx context.Context, token string, flags url.Values) ([]byte, error) {
	info, err := c.Info(ctx, token)
	if err != nil {
		return nil, err
	}
	return c.Download(ctx, info, flags)
}
func (c *Client) Heartbeat(ctx context.Context, token string) error {
	var ignored json.RawMessage
	return c.api(ctx, "POST", "user/devices/heartbeat", token, []byte("{}"), &ignored)
}
func (c *Client) Download(ctx context.Context, result SubscriptionInfo, flags url.Values) ([]byte, error) {
	u, err := serviceURL(result.URL, c.allowHTTP || c.subscriptionOrigin != nil)
	if err != nil {
		return nil, fmt.Errorf("panel subscribe_url: %w", err)
	}
	if c.subscriptionOrigin != nil {
		u.Scheme, u.Host = c.subscriptionOrigin.Scheme, c.subscriptionOrigin.Host
	}
	query := u.Query()
	for _, key := range []string{"flag", "fc_fcn", "fc_fcn_pin", "fc_fcn3", "fc_auto", "fc_v2", "fc_transport"} {
		query.Del(key)
		if value := flags.Get(key); value != "" {
			query.Set(key, value)
		}
	}
	u.RawQuery = query.Encode()
	body, err := c.request(ctx, "GET", u, "", nil, 8<<20)
	if err != nil {
		return nil, fmt.Errorf("download: %w", err)
	}
	return body, nil
}

func (c *Client) api(ctx context.Context, method, path, token string, payload []byte, value any) error {
	u := c.base.JoinPath(path)
	body, err := c.request(ctx, method, u, token, payload, 1<<20)
	if err != nil {
		return err
	}
	var response struct {
		Data json.RawMessage `json:"data"`
	}
	if json.Unmarshal(body, &response) != nil || len(response.Data) == 0 ||
		json.Unmarshal(response.Data, value) != nil {
		return errors.New("invalid response from panel API")
	}
	return nil
}

func (c *Client) request(ctx context.Context, method string, u *url.URL, token string, payload []byte, limit int64) ([]byte, error) {
	attempts := 1
	if method == http.MethodGet {
		attempts = 3
	}
	for attempt := 1; ; attempt++ {
		body, retry, err := c.requestOnce(ctx, method, u, token, payload, limit)
		if err == nil || !retry || attempt == attempts {
			return body, err
		}
		timer := time.NewTimer(time.Duration(attempt) * 500 * time.Millisecond)
		select {
		case <-ctx.Done():
			timer.Stop()
			return nil, ctx.Err()
		case <-timer.C:
		}
	}
}

func (c *Client) requestOnce(ctx context.Context, method string, u *url.URL, token string, payload []byte, limit int64) ([]byte, bool, error) {
	var connected atomic.Bool
	trace := &httptrace.ClientTrace{GotConn: func(httptrace.GotConnInfo) { connected.Store(true) }}
	ctx = httptrace.WithClientTrace(ctx, trace)
	req, err := http.NewRequestWithContext(ctx, method, u.String(), bytes.NewReader(payload))
	if err != nil {
		return nil, false, errors.New("invalid panel HTTP request")
	}
	// FCboard entry policies can require an exact match, including the OpenWrt platform.
	req.Header.Set("User-Agent", "FastCat/v"+fastCatClientVersion+"/openwrt")
	if len(payload) > 0 {
		req.Header.Set("Content-Type", "application/json")
	}
	if strings.TrimSpace(token) != "" {
		req.Header.Set("Authorization", token)
	}
	resp, err := c.transport.Do(req)
	if err != nil {
		reason, retry := connectionFailure(err, connected.Load())
		return nil, retry, fmt.Errorf("%s://%s: %s", u.Scheme, u.Host, reason)
	}
	defer resp.Body.Close()
	if resp.StatusCode != http.StatusOK {
		if token != "" && (resp.StatusCode == 401 || resp.StatusCode == 403) && explicitDeviceRevocation(resp.Body) {
			return nil, false, ErrDeviceRevoked
		}
		retry := resp.StatusCode == 502 || resp.StatusCode == 503 || resp.StatusCode == 504
		return nil, retry, fmt.Errorf("FastCat service returned HTTP %d", resp.StatusCode)
	}
	body, err := io.ReadAll(io.LimitReader(resp.Body, limit+1))
	if err != nil {
		return nil, true, errors.New("could not read FastCat response body")
	}
	if int64(len(body)) > limit {
		return nil, false, errors.New("FastCat response exceeds size limit")
	}
	return body, false, nil
}

func connectionFailure(err error, connected bool) (string, bool) {
	var dns *net.DNSError
	var network net.Error
	var certificate *tls.CertificateVerificationError
	var unknownAuthority x509.UnknownAuthorityError
	var wrongHost x509.HostnameError
	switch {
	case errors.As(err, &dns):
		if dns.Timeout() {
			return "DNS lookup timed out", true
		}
		return "DNS lookup failed", dns.Temporary()
	case errors.As(err, &certificate), errors.As(err, &unknownAuthority), errors.As(err, &wrongHost):
		return "TLS certificate verification failed", false
	case errors.Is(err, syscall.ECONNREFUSED):
		return "connection refused", false
	case errors.Is(err, syscall.ENETUNREACH), errors.Is(err, syscall.EHOSTUNREACH):
		return "network or host unreachable", true
	case errors.As(err, &network) && network.Timeout():
		if connected {
			return "timed out waiting for response headers", true
		}
		return "connection timed out before the HTTP request could be sent", true
	default:
		return "request failed before receiving response headers", errors.Is(err, syscall.ECONNRESET) || errors.Is(err, io.EOF) || errors.Is(err, io.ErrUnexpectedEOF)
	}
}
