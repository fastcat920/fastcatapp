package panel

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/http"
	"net/url"
	"strings"
	"time"
)

type Client struct {
	base      *url.URL
	transport *http.Client
}

func New(raw string) (*Client, error) {
	base, err := httpsURL(raw)
	if err != nil || base.RawQuery != "" || base.Fragment != "" {
		return nil, errors.New("panel API must be an HTTPS URL without credentials, query, or fragment")
	}
	return &Client{base: base, transport: &http.Client{
		Timeout:       20 * time.Second,
		CheckRedirect: func(*http.Request, []*http.Request) error { return http.ErrUseLastResponse },
	}}, nil
}

func httpsURL(raw string) (*url.URL, error) {
	u, err := url.Parse(raw)
	if err != nil || u.Scheme != "https" || u.Hostname() == "" || u.User != nil {
		return nil, errors.New("expected an HTTPS URL without embedded credentials")
	}
	return u, nil
}

func (c *Client) Login(ctx context.Context, email, password string) (string, error) {
	payload, err := json.Marshal(map[string]string{"email": email, "password": password})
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

func (c *Client) Subscription(ctx context.Context, token string, flags url.Values) ([]byte, error) {
	var result struct {
		URL string `json:"subscribe_url"`
	}
	if err := c.api(ctx, "GET", "user/getSubscribe", token, nil, &result); err != nil {
		return nil, err
	}
	u, err := httpsURL(result.URL)
	if err != nil {
		return nil, err
	}
	query := u.Query()
	for _, key := range []string{"flag", "fc_fcn", "fc_fcn_pin", "fc_fcn3", "fc_auto", "fc_v2", "fc_transport"} {
		query.Del(key)
		if value := flags.Get(key); value != "" {
			query.Set(key, value)
		}
	}
	u.RawQuery = query.Encode()
	return c.request(ctx, "GET", u, "", nil, 8<<20)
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
	req, err := http.NewRequestWithContext(ctx, method, u.String(), bytes.NewReader(payload))
	if err != nil {
		return nil, errors.New("invalid panel HTTP request")
	}
	if len(payload) > 0 {
		req.Header.Set("Content-Type", "application/json")
	}
	if strings.TrimSpace(token) != "" {
		req.Header.Set("Authorization", token)
	}
	resp, err := c.transport.Do(req)
	if err != nil {
		return nil, errors.New("could not reach FastCat service")
	}
	defer resp.Body.Close()
	if resp.StatusCode != http.StatusOK {
		return nil, fmt.Errorf("FastCat service returned HTTP %d", resp.StatusCode)
	}
	body, err := io.ReadAll(io.LimitReader(resp.Body, limit+1))
	if err != nil || int64(len(body)) > limit {
		return nil, errors.New("could not read bounded FastCat response")
	}
	return body, nil
}
