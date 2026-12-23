# mwlwifi packages for OpenWrt, with an open-source firmware

OpenWrt packages for the Linksys WRT routers with Marvell radios: the driver of
[kaloz/mwlwifi#434](https://github.com/kaloz/mwlwifi/pull/434) and the open-source 88W8864
firmware it comes with, [88w8864-open](https://github.com/jbsky/88w8864-open).  OpenWrt's stable
releases still ship the driver of February 2025.

**This is a draft (23 December 2026).  On a WRT1900AC there is a good chance that these packages do
not work as they are:** this version of the driver has not run on an 88W8864 yet, the radio of the
WRT1900AC, WRT1900ACS and WRT1200AC.  Earlier revisions have, on a WRT1900AC v1 and a WRT1900ACS.
This one has run on a WRT3200ACM.  Keep a cable at hand to [go back](#go-back).

| Package | Content |
|---|---|
| `kmod-mwlwifi` | the driver, with the patches OpenWrt adds to it |
| `mwlwifi-firmware-88w8864-open` | the open firmware, built from source; it takes the place of `mwlwifi-firmware-88w8864` |

| Router | Radio | Packages |
|---|---|---|
| WRT1900AC v1 and v2, WRT1900ACS, WRT1200AC | 88W8864 | both, always together: this driver refuses Marvell's firmware there |
| WRT3200ACM, WRT32X | 88W8964 | `kmod-mwlwifi` alone: Marvell's firmware stays |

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
apk add --allow-untrusted /tmp/mwlwifi-*/*.apk && sync
```

and on a WRT3200ACM or WRT32X:

```sh
apk add --allow-untrusted /tmp/mwlwifi-*/kmod-mwlwifi-*.apk && sync
```

If the router cannot reach the Internet, take the archive from the
[release](https://github.com/jbsky/openwrt-mwlwifi/releases/tag/packages), copy it to the router and
unpack it in `/tmp`.

Then switch the router off and on again: a reboot does not reset the radios.  On an 88W8864, `dmesg | grep 'beacons built'` now says
`beacons built by mac80211 (open firmware)` for each radio.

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
apk del kmod-mwlwifi mwlwifi-firmware-88w8964 &&
apk add kmod-mwlwifi mwlwifi-firmware-88w8964 &&
sync
```

Then off and on again.  Installing an OpenWrt image also brings OpenWrt's own packages back.

## Report

In [kaloz/mwlwifi#434](https://github.com/kaloz/mwlwifi/pull/434): the router and its version, what
you tried, what worked and what did not, with the output of

```sh
apk list -I | grep mwlwifi
dmesg | grep -E 'mwlwifi|ieee80211 phy'
cat /sys/kernel/debug/ieee80211/phy*/mwlwifi/hostcmd_stats
```

On a WRT3200ACM or WRT32X, do not read the `info` file of that directory: it stops the radio until
the next restart, with OpenWrt's own driver too.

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
- the firmware, compiled with Arm's own toolchain, is the released one, bit for bit;
- the packages install on the official WRT1900ACS file system of that version, and leave it as it
  was when they go.

The same runs on every push and once a week (`.github/workflows/build.yml`).

In a full build tree the `mwlwifi` recipe alone is enough: the driver's repository carries the
same open firmware, under OpenWrt's usual package name.  Add this line to `feeds.conf`:

```
src-git mwlwifi https://github.com/jbsky/openwrt-mwlwifi
```

then let the feed's recipe take the place of OpenWrt's:

```sh
./scripts/feeds update mwlwifi
./scripts/feeds install -f -p mwlwifi mwlwifi
```

## Licences

The recipes, the driver and the firmware are GPL-2.0.  The hardware tables of the firmware come
from Marvell's image and keep Marvell's redistribution terms (`Marvell_license.txt`, in the
package).
