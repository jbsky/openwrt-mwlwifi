# SPDX-License-Identifier: GPL-2.0-only

include $(TOPDIR)/rules.mk

PKG_NAME:=mwlwifi-firmware-88w8864-open
PKG_VERSION:=7.2.240.39
PKG_RELEASE:=1

PKG_SOURCE_PROTO:=git
PKG_SOURCE_URL:=https://github.com/jbsky/88w8864-open
PKG_SOURCE_VERSION:=adda9b24b1c2f2eee3e432e83ec13ae94c1739d0
# the hash of the archive changes with the OpenWrt version; the commit id does not
PKG_MIRROR_HASH:=skip

PKG_LICENSE:=GPL-2.0-only
PKG_LICENSE_FILES:=LICENSE Marvell_license.txt

OPENFW_NAME:=88w8864

include ../open-firmware.mk

$(eval $(call BuildPackage,mwlwifi-firmware-88w8864-open))
