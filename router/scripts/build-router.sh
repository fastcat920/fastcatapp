#!/bin/sh
set -eu
router_dir=$(CDPATH= cd "$(dirname "$0")/.." && pwd)
target=${1:?Specify aarch64 or x86_64}
output=${2:?Specify the output binary path}
version=${3:-$(cat "$router_dir/VERSION")}
case "$target" in
	aarch64) arch=arm64 ;;
	x86_64) arch=amd64 ;;
	*) echo "Unsupported architecture: $target" >&2; exit 2 ;;
esac
case "$output" in /*) ;; *) output="$PWD/$output" ;; esac
client_version=$(awk '/^version:[[:space:]]/ {sub(/\+.*/, "", $2); print $2; exit}' "$router_dir/../pubspec.yaml")
printf '%s\n' "$client_version" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+([.-][A-Za-z0-9.]+)?$'
# Use the same mirrors, verification key and XOR key as the app builds.
: "${XOR_KEY:?Set XOR_KEY to the shared OSS decoding key}"
: "${REMOTE_CONFIG_PUBLIC_KEY:?Set REMOTE_CONFIG_PUBLIC_KEY to the OSS Ed25519 public key}"
sources_b64=$(base64 <"$router_dir/../assets/config/config.yaml" | tr -d '\r\n')
xor_b64=$(printf '%s' "$XOR_KEY" | base64 | tr -d '\r\n')
pubkey=$(printf '%s' "$REMOTE_CONFIG_PUBLIC_KEY" | tr -d '\r\n')
printf '%s\n' "$pubkey" | grep -Eq '^[A-Za-z0-9+/]{43}=$' || {
	echo 'REMOTE_CONFIG_PUBLIC_KEY must be a Base64-encoded 32-byte key' >&2
	exit 2
}
cd "$router_dir"
CGO_ENABLED=0 GOOS=linux GOARCH="$arch" GOAMD64=v1 GOARM64=v8.0 go build -trimpath \
	-ldflags="-s -w -X main.buildVersion=$version -X main.remoteSourcesBase64=$sources_b64 -X main.remoteKeyBase64=$pubkey -X main.remoteXORBase64=$xor_b64 -X fastcat-router/internal/panel.fastCatClientVersion=$client_version" \
	-o "$output" .
