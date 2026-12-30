#!/bin/sh
# SPDX-License-Identifier: GPL-2.0-only
#
# Build the packages of this feed for the Linksys WRT routers (mvebu/cortexa9)
# with the SDK of an OpenWrt version, and try them on the official root file
# systems of that version.
#
# usage: build.sh <stable | snapshot | X.Y.Z> [work dir]
#
# "stable" is the current stable release.  The packages are left in
# <work dir>/packages, and as one archive per version.
set -eu

ver=$1
work=${2:-${TMPDIR:-/tmp}/openwrt-mwlwifi}
feed=$(cd "$(dirname "$0")" && pwd)
server=https://downloads.openwrt.org
mirror=https://mirror.berlin.freifunk.net/downloads.openwrt.org

get()
{
	# a transfer that stops moving is started again
	curl -sSfL --retry 3 --speed-limit 1000 --speed-time 60 "$@"
}

# get_big URL: a large file, by its own name.  The server cuts long transfers,
# which curl doesn't take for something to try again: go on from where it
# stopped.  The caller checks the sum.
get_big()
{
	for try in $(seq "${TRIES:-10}"); do
		get --http1.1 -C - -O "$1" && return
		echo "$1: cut (try $try)" >&2
		sleep "${RETRY_DELAY:-15}"
	done
	return 1
}

# get_checked URL: the same for a file of sha256sums
get_checked()
{
	name=${1##*/}
	grep "\*$name\$" sha256sums > "$name.sha256"
	rm -f "$name"
	get_big "$1"
	sha256sum -c "$name.sha256"
}

# signed_sums DIR: the sha256sums of this directory, signed by OpenWrt
signed_sums()
{
	rm -f sha256sums sha256sums.asc
	get_big "$1/sha256sums" && get_big "$1/sha256sums.asc" &&
		gpgv --keyring "$work/openwrt.gpg" sha256sums.asc sha256sums
}

if [ "$ver" = stable ]; then
	ver=$(get "$server/.versions.json" |
		sed -n 's/.*"stable_version": *"\([^"]*\)".*/\1/p')
fi
# $release: the version as the router says it, in /etc/openwrt_release
case $ver in
snapshot)
	release=SNAPSHOT
	target=snapshots/targets/mvebu/cortexa9
	;;
*)
	release=$ver
	target=releases/$ver/targets/mvebu/cortexa9
	;;
esac

mkdir -p "$work"
work=$(cd "$work" && pwd)
case $work/ in
"$feed"/*)
	echo "$work: inside the feed, choose another work directory" >&2
	exit 2
	;;
esac
cd "$work"

# The SDK carries the toolchain, the kernel and the package sources of that
# version.
# Everything comes from one place, as the snapshots change every day.  The
# mirror first: the server cuts long transfers.
gpg --batch --yes --dearmor -o openwrt.gpg "$feed/keys/openwrt-build-system.asc"
if TRIES=3 signed_sums "$mirror/$target"; then
	target=$mirror/$target
else
	signed_sums "$server/$target"
	target=$server/$target
fi
echo "OpenWrt $release from $target"
grep '\*openwrt-sdk-.*\.tar\.zst$' sha256sums > sdk.sha256
archive=$(sed 's/.*\*//' sdk.sha256)
sdk=$work/sdk-$ver-$(cut -c 1-8 sdk.sha256)
if [ ! -d "$sdk" ]; then
	get_checked "$target/$archive"
	rm -rf "$sdk.part"
	mkdir "$sdk.part"
	tar -C "$sdk.part" --strip-components=1 -xf "$archive"
	mv "$sdk.part" "$sdk"
	rm "$archive"
fi
cd "$sdk"

cp feeds.conf.default feeds.conf
echo "src-cpy mwlwifi $feed" >> feeds.conf
rm -rf feeds/mwlwifi
./scripts/feeds update base mwlwifi
./scripts/feeds install -a -p mwlwifi

# Only our packages and what they need: the SDK comes with every package of
# the release selected.
packages="kmod-mwlwifi $(cd "$feed" && ls -d mwlwifi-firmware-*)"
sed -i '/^config PACKAGE_/,/^$/d' Config-build.in
{
	echo "# CONFIG_ALL is not set"
	printf 'CONFIG_PACKAGE_%s=m\n' $packages
} > .config
make defconfig

for makefile in "$feed"/*/Makefile; do
	name=$(basename "$(dirname "$makefile")")
	make "package/$name/compile" -j"$(nproc)" ||
		make "package/$name/compile" -j1 V=s
done

# kmod-mwlwifi has to run with the mac80211 the router already has.  The one
# built here must be that one: same modules as in the release's own packages.
built=$sdk/bin/targets/mvebu/cortexa9/packages
kernel=$(basename "$built"/kernel-*.apk |
	sed 's/^kernel-\(.*\)~\(.*\)-r\(.*\)\.apk$/\1-\3-\2/')
apk=$sdk/staging_dir/host/bin/apk
for name in cfg80211 mac80211; do
	package=$(basename "$built/kmod-$name"-[0-9]*.apk)
	rm -rf "$work/compare"
	mkdir -p "$work/compare/built" "$work/compare/release"
	get -o "$work/compare/release.apk" "$target/kmods/$kernel/$package"
	"$apk" extract --allow-untrusted \
		--destination "$work/compare/built" "$built/$package"
	"$apk" extract --allow-untrusted \
		--destination "$work/compare/release" "$work/compare/release.apk"
	diff -r "$work/compare/built/lib/modules" \
		"$work/compare/release/lib/modules"
	echo "$name: same modules as in OpenWrt $release"
done

out=mwlwifi-$release
mkdir -p "$work/packages"
cd "$work/packages"
rm -rf "$out" "$out.tar.gz"
mkdir "$out"
for name in $packages; do
	cp "$built/$name"-[0-9]*.apk "$out"
done
tar -czf "$out.tar.gz" "$out"
sha256sum "$out"/*.apk "$out.tar.gz"

# Install them on the root file system of a router with each radio, then go
# back, with the commands of README.md.  The package scripts do not run: they
# are for the router's processor.
root=$work/root
router()
{
	STAGING_DIR_HOST=$sdk/staging_dir/host \
		"$sdk/staging_dir/host/bin/fakeroot" \
		"$apk" --root "$root" "$@"
}
content()
{
	(cd "$root" && find lib/modules/*/mwlwifi.ko lib/firmware/mwlwifi \
		-type f -exec sha256sum {} + | sort -k 2)
}
for radio in 88w8864:wrt1900acs 88w8964:wrt3200acm; do
	device=${radio#*:}
	stock=mwlwifi-firmware-${radio%:*}
	new=kmod-mwlwifi
	[ ! -d "$feed/$stock-open" ] || new="$new $stock-open"

	rm -rf "$root"
	mkdir "$root"
	image=$(sed -n "s/.*\*\(.*linksys_$device-targz-rootfs\.tar\.gz\)$/\1/p" \
		"$work/sha256sums")
	(cd "$work" && get_checked "$target/$image")
	tar -C "$root" --no-same-owner -xzf "$work/$image"
	content > "$work/before"

	router add --no-scripts --allow-untrusted \
		$(printf "$out/%s-[0-9]*.apk " $new)
	if content | diff "$work/before" -; then
		echo "$device: the packages change nothing" >&2
		exit 1
	fi

	router update
	router del --no-scripts $new "$stock"
	router add --no-scripts kmod-mwlwifi "$stock"
	content | diff "$work/before" -
	echo "$device, $release: $new installed, then OpenWrt's own again"
done
