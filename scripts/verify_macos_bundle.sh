#!/usr/bin/env bash
set -euo pipefail

app_path="${1:-}"
if [[ -z "$app_path" ]]; then
  app_path="$(find build/macos/Build/Products/Release -maxdepth 1 -name '*.app' -print -quit)"
fi
if [[ -z "$app_path" || ! -d "$app_path" ]]; then
  echo "macOS application bundle was not found"
  exit 1
fi

executable_name="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$app_path/Contents/Info.plist")"
required_binaries=(
  "$app_path/Contents/MacOS/$executable_name"
  "$app_path/Contents/MacOS/fastcatCore"
  "$app_path/Contents/MacOS/fastcatTunHelper"
  "$app_path/Contents/Frameworks/FlutterMacOS.framework/Versions/A/FlutterMacOS"
)

daemon_plist="$app_path/Contents/Library/LaunchDaemons/com.fastcat.app.tun-helper.plist"
[[ "$(plutil -extract Label raw -o - "$daemon_plist")" == com.fastcat.app.tun-helper ]]
[[ "$(plutil -extract BundleProgram raw -o - "$daemon_plist")" == Contents/MacOS/fastcatTunHelper ]]
[[ ! -e "$app_path/Contents/Library/SystemExtensions/com.fastcat.app.PacketTunnel.systemextension" ]]

verify_macos_minimum_version() {
  local binary="$1"
  local minimum
  minimum="$(otool -l "$binary" | awk '
    /LC_BUILD_VERSION/ { found=1; next }
    !reported && found && /minos / { print $2; reported=1 }
    /LC_VERSION_MIN_MACOSX/ { legacy=1; next }
    !reported && legacy && /version / { print $2; reported=1 }
  ')"
  case "$minimum" in
    10.*|11.*|12.*) ;;
    *)
      echo "Unsupported macOS deployment target for $binary: ${minimum:-unknown} (expected 12.0 or lower)"
      exit 1
      ;;
  esac
}

for binary in "${required_binaries[@]}"; do
  if [[ ! -f "$binary" ]]; then
    echo "Missing required binary: $binary"
    exit 1
  fi
  architectures="$(lipo -archs "$binary")"
  echo "$binary: $architectures"
  [[ " $architectures " == *" arm64 "* ]] || { echo "Missing arm64 slice"; exit 1; }
  [[ " $architectures " == *" x86_64 "* ]] || { echo "Missing x86_64 slice"; exit 1; }
  verify_macos_minimum_version "$binary"
done

mach_o_count=0
while IFS= read -r -d '' binary; do
  if ! file -b "$binary" | grep -q 'Mach-O'; then
    continue
  fi
  mach_o_count=$((mach_o_count + 1))
  architectures="$(lipo -archs "$binary")"
  if [[ " $architectures " != *" arm64 "* || " $architectures " != *" x86_64 "* ]]; then
    echo "Non-universal Mach-O binary: $binary ($architectures)"
    exit 1
  fi
  verify_macos_minimum_version "$binary"
done < <(find "$app_path/Contents" -type f -print0)

if [[ "$mach_o_count" -eq 0 ]]; then
  echo "No Mach-O binaries found in application bundle"
  exit 1
fi
echo "Verified $mach_o_count universal Mach-O binaries"

codesign --verify --deep --strict --verbose=2 "$app_path"

# Availability checks run this command as the logged-in user, outside launchd.
helper_version="$("$app_path/Contents/MacOS/fastcatTunHelper" --installation-version)"
if [[ ! "$helper_version" =~ ^fastcat-tun-helper/[1-9][0-9]*$ ]]; then
  echo "Unexpected TUN helper installation version: $helper_version" >&2
  exit 1
fi

# An empty keychain access group makes an ad-hoc signed CI build pass
# codesign verification but launchd rejects it at runtime (POSIX 163).
entitlements="$(codesign -d --entitlements :- "$app_path" 2>/dev/null || true)"
if grep -q '<key>keychain-access-groups</key>' <<<"$entitlements"; then
  echo "Unsupported keychain-access-groups entitlement in distributable macOS bundle"
  exit 1
fi
echo "macOS bundle architecture and signature verification passed"
