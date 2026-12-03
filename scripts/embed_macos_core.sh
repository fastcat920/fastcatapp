#!/usr/bin/env bash
set -euo pipefail

# Xcode also runs this phase when launched from Finder, outside a login shell.
export PATH="$PATH:/opt/homebrew/bin:/usr/local/bin:/usr/local/go/bin"
root="$(cd "$(dirname "$0")/.." && pwd)"
contents="${TARGET_BUILD_DIR:?}/${CONTENTS_FOLDER_PATH:?}"
mkdir -p "$TARGET_BUILD_DIR"
# Stage beside the app so publishing uses a same-filesystem rename. Older
# debug builds may contain a root-owned setuid core that lipo cannot overwrite.
work="$(mktemp -d "$TARGET_BUILD_DIR/.fastcat-embed.XXXXXX")"
trap 'rm -rf "$work"' EXIT

cd "$root/core"
export GOOS=darwin
sdk="$(xcrun --sdk macosx --show-sdk-path)"
core_slices=()
helper_slices=()
for arch in ${ARCHS:?}; do
  case "$arch" in
    x86_64) export GOARCH=amd64 ;;
    arm64) export GOARCH=arm64 ;;
    *) echo "Unsupported macOS architecture: $arch" >&2; exit 1 ;;
  esac
  CGO_ENABLED=0 go build -trimpath -tags with_gvisor \
    -ldflags "-s -w -X github.com/metacubex/mihomo/constant.Version=${FASTCAT_MIHOMO_VERSION:-v1.19.31}" \
    -o "$work/core-$arch" .
  flags="-arch $arch -isysroot \"$sdk\" -mmacosx-version-min=${MACOSX_DEPLOYMENT_TARGET:-12.0}"
  CGO_ENABLED=1 CC="$(xcrun -f clang)" CGO_CFLAGS="$flags" CGO_LDFLAGS="$flags" \
    go build -trimpath -ldflags '-s -w' -o "$work/helper-$arch" ./tools/macos-tun-helper
  core_slices+=("$work/core-$arch")
  helper_slices+=("$work/helper-$arch")
done

lipo -create "${core_slices[@]}" -output "$work/fastcatCore"
lipo -create "${helper_slices[@]}" -output "$work/fastcatTunHelper"
chmod 755 "$work/fastcatCore" "$work/fastcatTunHelper"
identity="${EXPANDED_CODE_SIGN_IDENTITY:--}"
codesign --force --sign "$identity" --identifier com.fastcat.app.core "$work/fastcatCore"
codesign --force --sign "$identity" --identifier com.fastcat.app.tun-helper "$work/fastcatTunHelper"
plist=com.fastcat.app.tun-helper.plist
install -m 644 "$root/macos/Runner/$plist" "$work/$plist"

mkdir -p "$contents/MacOS" "$contents/Library/LaunchDaemons"
for path in "$contents/MacOS/fastcatCore" "$contents/MacOS/fastcatTunHelper" \
  "$contents/Library/LaunchDaemons/$plist"; do
  if [[ -d "$path" && ! -L "$path" ]]; then
    echo "Cannot embed FastCat: expected a file, found a directory at $path" >&2
    exit 1
  fi
done
mv -fh "$work/fastcatCore" "$contents/MacOS/fastcatCore"
mv -fh "$work/fastcatTunHelper" "$contents/MacOS/fastcatTunHelper"
mv -fh "$work/$plist" "$contents/Library/LaunchDaemons/$plist"
