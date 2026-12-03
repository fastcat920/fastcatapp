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
cd "$router_dir"
CGO_ENABLED=0 GOOS=linux GOARCH="$arch" GOAMD64=v1 GOARM64=v8.0 go build -trimpath \
	-ldflags="-s -w -X main.buildVersion=$version -X fastcat-router/internal/panel.fastCatClientVersion=$client_version" \
	-o "$output" .
