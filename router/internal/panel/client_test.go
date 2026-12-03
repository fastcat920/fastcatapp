package panel

import (
	"context"
	"fmt"
	"io"
	"net/http"
	"net/http/httptest"
	"net/url"
	"strings"
	"syscall"
	"testing"
)

func TestLoginAndSubscription(t *testing.T) {
	server := httptest.NewTLSServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if got := r.UserAgent(); got != "FastCat/v3.6.5/openwrt" {
			t.Errorf("%s sent User-Agent %q, want the FastCat OpenWrt UA", r.URL.Path, got)
		}
		switch r.URL.Path {
		case "/api/v1/passport/auth/login":
			if r.Method != http.MethodPost {
				t.Error("wrong login method")
			}
			fmt.Fprint(w, `{"data":{"auth_data":"Bearer fixture"}}`)
		case "/api/v1/user/getSubscribe":
			if r.Header.Get("Authorization") != "Bearer fixture" {
				t.Error("missing API session")
			}
			fmt.Fprintf(w, `{"data":{"subscribe_url":"https://%s/sub?token=fixture&fc_fcn3=1"}}`, r.Host)
		case "/sub":
			q := r.URL.Query()
			if r.Header.Get("Authorization") != "" || q.Get("token") != "fixture" ||
				q.Get("flag") != "fastcat-v1" || q.Has("fc_fcn3") {
				t.Error("unexpected credentials or capability flags on download")
			}
			io.WriteString(w, "fixture-envelope")
		default:
			http.NotFound(w, r)
		}
	}))
	defer server.Close()
	client, err := New(server.URL+"/api/v1", false)
	if err != nil {
		t.Fatal(err)
	}
	client.transport.Transport = server.Client().Transport
	token, err := client.Login(context.Background(), "fixture@example.invalid", "fixture", nil)
	if err != nil {
		t.Fatal(err)
	}
	body, err := client.Subscription(context.Background(), token, url.Values{"flag": {"fastcat-v1"}})
	if err != nil {
		t.Fatal(err)
	}
	if string(body) != "fixture-envelope" {
		t.Fatal("unexpected subscription response")
	}
}

func TestHTTPRequiresOptIn(t *testing.T) {
	if _, err := New("http://panel.invalid/api/v1", false); err == nil {
		t.Fatal("HTTP API accepted without opt-in")
	}
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		switch r.URL.Path {
		case "/api/v1/passport/auth/login":
			fmt.Fprint(w, `{"data":{"auth_data":"Bearer fixture"}}`)
		case "/api/v1/user/getSubscribe":
			fmt.Fprintf(w, `{"data":{"subscribe_url":"http://%s/sub?token=fixture"}}`, r.Host)
		case "/sub":
			if r.Header.Get("Authorization") != "" {
				t.Error("panel auth header leaked to subscription endpoint")
			}
			fmt.Fprint(w, "fixture")
		default:
			http.NotFound(w, r)
		}
	}))
	defer server.Close()
	client, err := New(server.URL+"/api/v1", true)
	if err != nil {
		t.Fatal(err)
	}
	token, err := client.Login(context.Background(), "fixture@example.invalid", "fixture", nil)
	if err != nil {
		t.Fatal(err)
	}
	sub, err := client.Subscription(context.Background(), token, nil)
	if err != nil || string(sub) != "fixture" {
		t.Fatalf("HTTP subscription failed: %v", err)
	}
	client.allowHTTP = false
	if _, err := serviceURL(server.URL, client.allowHTTP); err == nil {
		t.Fatal("HTTP subscription URL accepted by default")
	}
}

type roundTripFunc func(*http.Request) (*http.Response, error)

func (f roundTripFunc) RoundTrip(r *http.Request) (*http.Response, error) { return f(r) }

func TestSubscriptionDownloadErrorOmitsToken(t *testing.T) {
	client, err := New("http://panel.invalid/api/v1", true)
	if err != nil {
		t.Fatal(err)
	}
	client.transport.Transport = roundTripFunc(func(r *http.Request) (*http.Response, error) {
		if r.URL.Path == "/api/v1/user/getSubscribe" {
			return &http.Response{StatusCode: 200, Body: io.NopCloser(strings.NewReader(`{"data":{"subscribe_url":"http://sub.invalid:8080/path?token=secret-value"}}`))}, nil
		}
		return nil, syscall.ECONNREFUSED
	})
	_, err = client.Subscription(context.Background(), "secret-auth", nil)
	if err == nil || err.Error() != "download: http://sub.invalid:8080: connection refused" {
		t.Fatal("unexpected subscription diagnostic")
	}
}

func TestRetryTransientSubscriptionFailureOnly(t *testing.T) {
	client, err := New("https://panel.invalid/api/v1", false)
	if err != nil {
		t.Fatal(err)
	}
	calls := 0
	client.transport.Transport = roundTripFunc(func(r *http.Request) (*http.Response, error) {
		calls++
		status := http.StatusServiceUnavailable
		if calls == 2 && r.Method == http.MethodGet {
			status = http.StatusOK
		}
		return &http.Response{StatusCode: status, Body: io.NopCloser(strings.NewReader("fixture"))}, nil
	})
	if _, err := client.request(context.Background(), http.MethodGet, client.base, "", nil, 1024); err != nil || calls != 2 {
		t.Fatalf("GET recovery: calls=%d, err=%v", calls, err)
	}
	calls = 0
	if _, err := client.Login(context.Background(), "fixture@example.invalid", "fixture", nil); err == nil || calls != 1 {
		t.Fatalf("POST attempts: calls=%d, err=%v", calls, err)
	}
}

func TestSubscriptionOriginOverride(t *testing.T) {
	client, err := New("https://panel.invalid/api/v1", false)
	if err != nil {
		t.Fatal(err)
	}
	if err := client.SetSubscriptionOrigin("https://panel.invalid:678"); err != nil {
		t.Fatal(err)
	}
	client.transport.Transport = roundTripFunc(func(r *http.Request) (*http.Response, error) {
		if r.URL.Path == "/api/v1/user/getSubscribe" {
			return &http.Response{StatusCode: 200, Body: io.NopCloser(strings.NewReader(`{"data":{"subscribe_url":"http://old.invalid/custom?token=fixture"}}`))}, nil
		}
		if r.URL.Scheme != "https" || r.URL.Host != "panel.invalid:678" ||
			r.URL.Path != "/custom" || r.URL.Query().Get("token") != "fixture" ||
			r.URL.Query().Get("flag") != "fastcat-v1" || r.Header.Get("Authorization") != "" {
			t.Error("download origin, subscription path, or credentials were handled incorrectly")
		}
		return &http.Response{StatusCode: 200, Body: io.NopCloser(strings.NewReader("fixture"))}, nil
	})
	if _, err := client.Subscription(context.Background(), "panel-session", url.Values{"flag": {"fastcat-v1"}}); err != nil {
		t.Fatal(err)
	}
}

func TestExplicitDeviceRevocation(t *testing.T) {
	if !explicitDeviceRevocation(strings.NewReader(`{"code":"DEVICE_REVOKED"}`)) {
		t.Fatal("confirmed revocation missed")
	}
	if explicitDeviceRevocation(strings.NewReader(`{"message":"Forbidden"}`)) ||
		explicitDeviceRevocation(strings.NewReader(`{"code":"GATEWAY_UNAVAILABLE"}`)) {
		t.Fatal("unrelated rejection would stop the router")
	}
}
