# SPDX-License-Identifier: GPL-2.0-only

include $(TOPDIR)/rules.mk

PKG_NAME:=mwlwifi-firmware-88w8964-open
PKG_VERSION:=9.3.240.15
PKG_RELEASE:=1

PKG_SOURCE_PROTO:=git
PKG_SOURCE_URL:=https://github.com/jbsky/88w8964-open
PKG_SOURCE_VERSION:=ccb61ef6726f0fd1767f7f00db7125542362b64c
PKG_MIRROR_HASH:=skip

PKG_LICENSE:=GPL-2.0-only
PKG_LICENSE_FILES:=LICENSE Marvell_license.txt

OPENFW_NAME:=88w8964
# the microcode of the radio is read from Marvell's firmware
OPENFW_VENDOR:=mwlwifi-88W8964-9.3.2.12.bin
OPENFW_MAKE_FLAGS:=STOCK=$(DL_DIR)/$(OPENFW_VENDOR)

define Download/vendor
  FILE:=$(OPENFW_VENDOR)
  URL:=https://raw.githubusercontent.com/kaloz/mwlwifi/50ffca0ea67be0b33055684ce0a1e15e99a3fcb5/bin/firmware
  URL_FILE:=88W8964.bin
  HASH:=ca23f5bb730fde399359a716481651c120e09c299d4e6bbec6fe718c6e87e751
endef

include ../open-firmware.mk

$(eval $(call Download,vendor))
$(eval $(call BuildPackage,mwlwifi-firmware-88w8964-open))
