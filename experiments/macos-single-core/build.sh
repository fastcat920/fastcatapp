#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
identity="${MACOS_SIGN_IDENTITY:?Developer ID identity required}"
profile="${MACOS_NOTARY_PROFILE:?Notary profile required}"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
app="$work/image/快猫单内核验证.app"
contents="$app/Contents"
label=com.fastcat.validation.singlecore.helper
mkdir -p "$contents/MacOS" "$contents/Library/LaunchDaemons"
cat > "$contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>com.fastcat.validation.singlecore</string>
<key>CFBundleExecutable</key><string>FastCatVerification</string>
<key>CFBundleName</key><string>快猫单内核验证</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleVersion</key><string>3</string>
<key>CFBundleShortVersionString</key><string>1.2</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
</dict></plist>
PLIST
cat > "$contents/Library/LaunchDaemons/$label.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>Label</key><string>$label</string>
<key>BundleProgram</key><string>Contents/MacOS/fastcatCore</string>
<key>AssociatedBundleIdentifiers</key><array><string>com.fastcat.validation.singlecore</string></array>
<key>Sockets</key><dict><key>Control</key><dict>
<key>SockPathName</key><string>/var/run/com.fastcat.validation.singlecore.sock</string>
<key>SockPathMode</key><integer>438</integer>
</dict></dict>
</dict></plist>
PLIST
export MACOSX_DEPLOYMENT_TARGET=13.0
(cd "$root/core" && CGO_ENABLED=1 GOARCH=arm64 go build -trimpath -tags 'with_gvisor fastcat_mac_validation' -ldflags='-s -w' -o "$contents/MacOS/fastcatCore" .)
"$contents/MacOS/fastcatCore" --self-test
xcrun swiftc -O -target arm64-apple-macos13.0 "$root/experiments/macos-single-core/App.swift" -o "$contents/MacOS/FastCatVerification"
codesign --force --sign "$identity" --options runtime --timestamp --identifier "$label" "$contents/MacOS/fastcatCore"
codesign --force --sign "$identity" --options runtime --timestamp "$app"
codesign --verify --deep --strict "$app"
ln -s /Applications "$work/image/Applications"
ditto -c -k --keepParent "$app" "$work/app.zip"
notarize() {
  xcrun notarytool submit "$1" --keychain-profile "$profile" --wait --output-format json > "$work/result.json"
  cat "$work/result.json"
  [[ "$(plutil -extract status raw "$work/result.json")" == Accepted ]]
}
staple() {
  for i in 1 2 3; do
    if xcrun stapler staple "$1"; then xcrun stapler validate "$1"; return; fi
    sleep 2
  done
  return 1
}
notarize "$work/app.zip"
staple "$app"
image="$work/FastCat-SingleCore-macOS-arm64.dmg"
hdiutil create -quiet -volname '快猫单内核验证' -srcfolder "$work/image" -format UDZO "$image"
codesign --sign "$identity" --timestamp "$image"
notarize "$image"
staple "$image"
hdiutil verify "$image"
mkdir -p "$root/dist"
cp "$image" "$root/dist/FastCat-SingleCore-1.2-macOS-arm64.dmg"
