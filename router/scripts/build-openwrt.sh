#!/bin/sh
set -eu

router_dir=$(CDPATH= cd "$(dirname "$0")/.." && pwd)
arch=${1:?Specify amd64 or arm64}
case "$arch" in
  amd64) target=x86_64 ;;
  arm64) target=aarch64 ;;
  *) echo "Unsupported architecture: $arch" >&2; exit 2 ;;
esac

output_dir="$router_dir/out/openwrt"
mkdir -p "$output_dir"
stage=$(mktemp -d "$output_dir/.build-$target.XXXXXX")
trap 'rm -rf "$stage"' EXIT
bundle="fastcat-router-openwrt-$target"
mkdir "$stage/$bundle"

export GOOS=linux GOARCH="$arch" CGO_ENABLED=0
case "$arch" in
  amd64) export GOAMD64=v1 ;;
  arm64) export GOARM64=v8.0 ;;
esac
cd "$router_dir"
go build -trimpath -ldflags="-s -w" -o "$stage/$bundle/fastcat-router" .
./scripts/build-core.sh "$stage/$bundle"
cp "$router_dir/../core/Clash.Meta/LICENSE" "$stage/$bundle/Mihomo-LICENSE"
cp "$router_dir/OPENWRT.md" "$stage/$bundle/README.md"
tar -czf "$stage/$bundle.tar.gz" -C "$stage" "$bundle"
mv -f "$stage/$bundle.tar.gz" "$output_dir/"
printf '%s\n' "$output_dir/$bundle.tar.gz"
