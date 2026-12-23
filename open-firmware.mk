# SPDX-License-Identifier: GPL-2.0-only
#
# Recipe shared by the packages of the open-source firmwares.
#
# The firmware is built from source with Arm's own bare-metal toolchain, in the
# version its release.md5 was made with: "make check" fails unless the image is
# the released one, bit for bit.
#
# The package takes the place of OpenWrt's one for the same chip: it provides
# that name, so that installing one removes the other.

OPENFW_CHIP:=$(call toupper,$(OPENFW_NAME))
OPENFW_GCC:=arm-gnu-toolchain-14.2.rel1-x86_64-arm-none-eabi

PKG_FLAGS:=nonshared

include $(INCLUDE_DIR)/package.mk

define Download/arm-gcc
  FILE:=$(OPENFW_GCC).tar.xz
  URL:=https://developer.arm.com/-/media/Files/downloads/gnu/14.2.rel1/binrel
  HASH:=62a63b981fe391a9cbad7ef51b17e49aeaa3e7b0d029b36ca1e9c3b2a9b78823
endef

define Build/Prepare
	$(call Build/Prepare/Default)
	$(TAR) -C $(PKG_BUILD_DIR) -xf $(DL_DIR)/$(OPENFW_GCC).tar.xz
endef

define Build/Configure
endef

define Build/Compile
	PATH="$(PKG_BUILD_DIR)/$(OPENFW_GCC)/bin:$$$$PATH" \
		$(MAKE) -C $(PKG_BUILD_DIR) check $(OPENFW_MAKE_FLAGS)
endef

define Package/$(PKG_NAME)
  SECTION:=firmware
  CATEGORY:=Firmware
  TITLE:=Open-source $(OPENFW_CHIP) firmware for mwlwifi
  URL:=$(PKG_SOURCE_URL)
  DEPENDS:=+kmod-mwlwifi @TARGET_mvebu
  PROVIDES:=mwlwifi-firmware-$(OPENFW_NAME)
  CONFLICTS:=mwlwifi-firmware-$(OPENFW_NAME)
endef

define Package/$(PKG_NAME)/install
	$(INSTALL_DIR) $(1)/lib/firmware/mwlwifi
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/$(OPENFW_CHIP).bin $(1)/lib/firmware/mwlwifi/
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/Marvell_license.txt \
		$(1)/lib/firmware/mwlwifi/$(OPENFW_CHIP).bin.Marvell_license.txt
endef

$(eval $(call Download,arm-gcc))
