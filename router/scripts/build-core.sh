#!/bin/sh
set -eu
source_dir=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
output_dir=$(CDPATH= cd "${1:?Existing output directory required}" && pwd)
mod_dir=$(mktemp -d)
trap 'rm -f "$mod_dir/router.mod" "$mod_dir/router.sum"; rmdir "$mod_dir"' EXIT
cp "$source_dir/core/go.mod" "$mod_dir/router.mod"
cp "$source_dir/core/go.sum" "$mod_dir/router.sum"
cd "$source_dir/core"
go mod edit -modfile="$mod_dir/router.mod" -require=go.uber.org/automaxprocs@v1.6.0
awk '/^go.uber.org\/automaxprocs v1.6.0[\/ ]/' Clash.Meta/go.sum >> "$mod_dir/router.sum"
CGO_ENABLED=0 go build -modfile="$mod_dir/router.mod" -trimpath -ldflags="-s -w" -tags with_gvisor \
  -o "$output_dir/fastcat-router-core" github.com/metacubex/mihomo
