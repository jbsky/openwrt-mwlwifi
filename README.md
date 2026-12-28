# mwlwifi packages for OpenWrt, with open-source firmwares

[![packages](https://github.com/jbsky/openwrt-mwlwifi/actions/workflows/build.yml/badge.svg?branch=main)](https://github.com/jbsky/openwrt-mwlwifi/actions/workflows/build.yml)
[![driver](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fraw.githubusercontent.com%2Fjbsky%2Fopenwrt-mwlwifi%2Fmain%2Fmwlwifi%2FMakefile&search=PKG_SOURCE_DATE%3A%3D%28%5CS%2B%29%5CnPKG_SOURCE_VERSION%3A%3D%28%5Cw%7B7%7D%29&replace=%241%20%242&label=driver&color=blue)](https://github.com/jbsky/mwlwifi/tree/open-firmware)
[![88W8864 open firmware](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fraw.githubusercontent.com%2Fjbsky%2Fopenwrt-mwlwifi%2Fmain%2Fmwlwifi-firmware-88w8864-open%2FMakefile&search=PKG_VERSION%3A%3D%28%5CS%2B%29&replace=%241&label=88W8864%20open%20firmware&color=blue)](https://github.com/jbsky/88w8864-open)
[![88W8964 open firmware](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fraw.githubusercontent.com%2Fjbsky%2Fopenwrt-mwlwifi%2Fmain%2Fmwlwifi-firmware-88w8964-open%2FMakefile&search=PKG_VERSION%3A%3D%28%5CS%2B%29&replace=%241&label=88W8964%20open%20firmware&color=blue)](https://github.com/jbsky/88w8964-open)

OpenWrt packages for the Linksys WRT routers with Marvell radios: the driver of
[kaloz/mwlwifi#440](https://github.com/kaloz/mwlwifi/pull/440) and two open-source firmwares,
[88w8864-open](https://github.com/jbsky/88w8864-open) and
[88w8964-open](https://github.com/jbsky/88w8964-open).

**These packages are ahead of the official ones.**  They follow the branch of
[kaloz/mwlwifi#440](https://github.com/kaloz/mwlwifi/pull/440) while it is still being worked on: what
they hold is not merged in `kaloz/mwlwifi` yet, and OpenWrt does not ship it.  They change with that
branch, often before everything was tried on every router.  For a stable router, keep the packages of
OpenWrt; to try what is coming and report what you see, take these.

The `main` branch and the release always hold the latest version; there is no other branch to follow.
The badges above give the version of the driver and of each firmware, read from the recipes themselves.

**This is a draft (27 December 2026).  On a WRT1900AC, keep a cable at hand to [go back](#go-back):**
the driver and the open firmware ran on a single one (v1), in service, for a day at a time, a power cut
included.  They were tested at length on a WRT3200ACM.

**If you have a mesh with an open firmware 7.2.240.39 or older on an 88W8864, update it:** its link could
stay up and pass no traffic.  7.2.240.41 corrects that.

**On a WRT3200ACM or a WRT32X, update an open firmware 9.3.240.13 or older:** a radio that is on without an
access point, a client for example, could freeze until the router restarted, at a change of channel after
the clock of the chip went back to zero, every 71 minutes.  9.3.240.14 corrects that.  Marvell's
firmware has the same fault.

| Package | Content |
|---|---|
| `kmod-mwlwifi` | the driver; it holds what the patches of OpenWrt do |
| `mwlwifi-firmware-88w8864-open` | the open firmware of the 88W8864, built from source; it takes the place of `mwlwifi-firmware-88w8864` |
| `mwlwifi-firmware-88w8964-open` | the open firmware of the 88W8964, built from source, with the radio microcode of Marvell's; it takes the place of `mwlwifi-firmware-88w8964` |

| Router | Radio | Packages |
|---|---|---|
| WRT1900AC v1 and v2, WRT1900ACS, WRT1200AC | 88W8864 | `kmod-mwlwifi`, and `mwlwifi-firmware-88w8864-open` for the mesh: the driver works with Marvell's firmware too, without it |
| WRT3200ACM, WRT32X | 88W8964 | `kmod-mwlwifi`, and `mwlwifi-firmware-88w8964-open` for the mesh: the driver works with Marvell's firmware too, without it |

## Limits

- **Both chips**: a transmit power set with `iw` or LuCI changes nothing.  TDLS must stay off.  A network with
  WPA and WPA2 at once, TKIP and CCMP, cannot be joined on an 88W8964: choose WPA2 or WPA3.
- **88W8864**: no 160 MHz, no MU-MIMO.
- **88W8964**: MU-MIMO is not turned on; radar detection was never tried with a real radar; `iw set
  bitrates` is refused.

The driver has [the whole list](https://github.com/jbsky/mwlwifi/tree/open-firmware#limits), and the
firmware of the 88W8964 [its own](https://github.com/jbsky/88w8964-open#limits).

## Install

Work over a cable: the Wi-Fi stops if something goes wrong.

A kernel module fits one OpenWrt version only.  There is an archive for the current stable release,
for the one before and for the snapshots; the router picks its own, and `apk` refuses the others:

```sh
. /etc/openwrt_release
wget -O- https://github.com/jbsky/openwrt-mwlwifi/releases/download/packages/mwlwifi-$DISTRIB_RELEASE.tar.gz |
	tar -xz -C /tmp
```

Then on a WRT1900AC, WRT1900ACS or WRT1200AC, knowing the warning above:

```sh
cd /tmp/mwlwifi-*/ && apk add --allow-untrusted kmod-mwlwifi-*.apk mwlwifi-firmware-88w8864-open-*.apk && sync
```

and on a WRT3200ACM or WRT32X, with the open firmware:

```sh
cd /tmp/mwlwifi-*/ && apk add --allow-untrusted kmod-mwlwifi-*.apk mwlwifi-firmware-88w8964-open-*.apk && sync
```

or, on any of them, with Marvell's firmware, that the router already has:

```sh
cd /tmp/mwlwifi-*/ && apk add --allow-untrusted kmod-mwlwifi-*.apk && sync
```

If the router cannot reach the Internet, take the archive from the
[release](https://github.com/jbsky/openwrt-mwlwifi/releases/tag/packages), copy it to the router and
unpack it in `/tmp`.  Add `--no-network` after `apk add`: without it, `apk` waits several minutes for
each of the servers it cannot reach.

Then switch the router off and on again: a reboot does not reset the radios.  On an 88W8864, `dmesg | grep 'beacons built'` now says
`beacons built by mac80211 (open firmware)` for each radio with the open firmware, `by the firmware` with Marvell's.  On an 88W8964,
`dmesg | grep 'firmware version'` says `0x903f0` and two more digits with the open firmware (`0x903f00e`
is 9.3.240.14), `0x903020c` with Marvell's.

For 160 MHz on a WRT3200ACM or WRT32X, see
[Country and DFS](https://github.com/jbsky/mwlwifi/tree/open-firmware#country-and-dfs-on-the-wrt3200acm-and-wrt32x):
the country of the three radios has to agree first.

## Go back

With the router connected to the Internet by its cable, on a WRT1900AC, WRT1900ACS or WRT1200AC:

```sh
apk update &&
apk del kmod-mwlwifi mwlwifi-firmware-88w8864-open mwlwifi-firmware-88w8864 &&
apk add kmod-mwlwifi mwlwifi-firmware-88w8864 &&
sync
```

and on a WRT3200ACM or WRT32X:

```sh
apk update &&
apk del kmod-mwlwifi mwlwifi-firmware-88w8964-open mwlwifi-firmware-88w8964 &&
apk add kmod-mwlwifi mwlwifi-firmware-88w8964 &&
sync
```

Then off and on again.  Installing an OpenWrt image also brings OpenWrt's own packages back.

## Report

In [kaloz/mwlwifi#440](https://github.com/kaloz/mwlwifi/pull/440): the router and its version, what
you tried, what worked and what did not, with the output of

```sh
apk list -I | grep mwlwifi
dmesg | grep -E 'mwlwifi|ieee80211 phy'
cat /sys/kernel/debug/ieee80211/phy*/mwlwifi/hostcmd_stats
```

With OpenWrt's own driver on a WRT3200ACM or WRT32X, do not read the `info` file of that directory: it
stops the radio until the next restart.  The driver of these packages corrects that.

## Build

On an x86_64 Linux machine with the
[tools OpenWrt needs](https://openwrt.org/docs/guide-developer/toolchain/install-buildsystem):

```sh
./build.sh stable        # or 25.12.6, or snapshot
```

It downloads the official SDK of that version and leaves the archive in
`/tmp/openwrt-mwlwifi/packages`.  It stops unless

- the `cfg80211` and `mac80211` modules it builds are those of the release, bit for bit: the driver
  then matches the router it goes to;
- the firmwares, compiled with Arm's own toolchain, are the released ones, bit for bit;
- the packages install on the official WRT1900ACS and WRT3200ACM file systems of that version, and
  leave them as they were when they go.

The same runs on every push and once a week (`.github/workflows/build.yml`).

In a full build tree the `mwlwifi` recipe alone is enough: the driver's repository carries the
same two open firmwares, under OpenWrt's usual package names.  Add this line to `feeds.conf`:

```
src-git mwlwifi https://github.com/jbsky/openwrt-mwlwifi
```

then let the feed's recipe take the place of OpenWrt's:

```sh
./scripts/feeds update mwlwifi
./scripts/feeds install -f -p mwlwifi mwlwifi
```

## Licences

The recipes, the driver and the firmware are GPL-2.0.  The hardware tables of the firmwares,
and the radio microcode of the 88W8964, come from Marvell's images and keep Marvell's redistribution terms (`Marvell_license.txt`, in the
package).
