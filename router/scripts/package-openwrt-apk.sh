#!/bin/sh
set -eu
router_dir=$(CDPATH= cd "$(dirname "$0")/.." && pwd)
apk=${APK_TOOL:?Set APK_TOOL to an APK v3 binary with mkpkg support}
version=${1:-$(cat "$router_dir/VERSION")}
if [ "$#" -gt 1 ]; then
	echo "Usage: $0 [version]" >&2
	exit 2
fi
out="$router_dir/out/openwrt"
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT

# Use fakeroot on Linux or an APK builder that normalizes archive owners.
apk_build() {
	if command -v fakeroot >/dev/null 2>&1; then
		fakeroot "$apk" mkpkg --no-xattrs "$@"
	else
		"$apk" mkpkg --no-xattrs "$@"
	fi
}

mkdir -p "$stage/package"
cp -R "$router_dir/openwrt/files/." "$stage/package/"
assets="$stage/package/usr/share/fastcat-router"
for resource in GeoIP.dat GeoSite.dat geoip.metadb; do
	cp "$router_dir/../assets/data/$resource" "$assets/$resource"
done
cp "$router_dir/../core/Clash.Meta/LICENSE" "$assets/Mihomo-LICENSE"

cat >"$stage/refresh-luci" <<'SCRIPT'
#!/bin/sh
[ "${IPKG_INSTROOT:-/}" = / ] || exit 0
rm -f /tmp/luci-indexcache
/etc/init.d/rpcd restart >/dev/null 2>&1 || true
exit 0
SCRIPT
cat >"$stage/pre-deinstall" <<'SCRIPT'
#!/bin/sh
[ "${IPKG_INSTROOT:-/}" = / ] || exit 0
/etc/init.d/fastcat-router-sync stop >/dev/null 2>&1 || true
/etc/init.d/fastcat-router-sync disable >/dev/null 2>&1 || true
/etc/init.d/fastcat-router stop >/dev/null 2>&1 || true
/etc/init.d/fastcat-router disable >/dev/null 2>&1 || true
exit 0
SCRIPT

for target in aarch64 x86_64; do
	case "$target" in
		aarch64) arch=aarch64_cortex-a53 ;;
		x86_64) arch=x86_64 ;;
	esac
	core_bundle="fastcat-router-openwrt-$target"
	tar -xOf "$out/$core_bundle.tar.gz" "$core_bundle/fastcat-router-core" >"$stage/core"
	gzip -c "$stage/core" >"$assets/core.gz"
	rm "$stage/core"
	"$router_dir/scripts/build-router.sh" "$target" "$stage/package/usr/bin/fastcat-router" "$version"
	printf '%s\n' "$version" >"$assets/version"
	chmod 755 "$stage/package/usr/bin/fastcat-router"

	package="fastcat-router-$version-$arch.apk"
	apk_build --info name:fastcat-router \
		--info "version:$version" --info "arch:$arch" \
		--info 'description:FastCat Router with LuCI management for OpenWrt' \
		--info 'depends:kmod-tun firewall4 luci-base rpcd ca-bundle' \
		--info "provides:luci-app-fastcat-router=$version" \
		--info 'replaces:luci-app-fastcat-router' \
		--script "post-install:$stage/refresh-luci" \
		--script "post-upgrade:$stage/refresh-luci" \
		--script "pre-deinstall:$stage/pre-deinstall" \
		--script "post-deinstall:$stage/refresh-luci" \
		--files "$stage/package" --output "$stage/$package"
	"$apk" adbdump "$stage/$package" >"$stage/metadata"
	awk '/^[[:space:]]+(user|group):/ && $2 != "root" {bad=1} END {exit bad}' "$stage/metadata"
done

for package in "$stage/"*.apk; do
	mv -f "$package" "$out/"
done
