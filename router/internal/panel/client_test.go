package panel

import (
	"context"
	"fmt"
	"io"
	"net/http"
	"net/http/httptest"
	"net/url"
	"testing"
)

func TestLoginAndSubscription(t *testing.T) {
	server := httptest.NewTLSServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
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
	client, err := New(server.URL + "/api/v1")
	if err != nil {
		t.Fatal(err)
	}
	client.transport.Transport = server.Client().Transport
	token, err := client.Login(context.Background(), "fixture@example.invalid", "fixture")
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
