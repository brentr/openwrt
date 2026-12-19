#
# Realtek RTL8723DS vendor SDIO Wi-Fi driver for the Radxa ROCK Pi S,
# reproducing Armbian 25.11's driver_rtl8723DS() recipe from
# lib/functions/compilation/patch/drivers_network.sh (armbian/build v25.11.1):
#
#   Armbian 25.11 recipe                       This package
#   -----------------------------------------  -------------------------------
#   fetch armbian/rtl8723ds commit 8e1aa4d      PKG_SOURCE_VERSION below
#   copy core hal include os_dep platform,      out-of-tree build of the same
#     Makefile, Kconfig into the kernel tree      tree (Kconfig unused)
#   sed CONFIG_RTW_DEBUG = n                    Build/Configure
#   wireless-rtl8723ds-Fix-p2p-go-advertising  patches/001-*
#   wireless-rtl8723ds-Fix-VFS-import          patches/002-*
#
# OpenWrt-only adaptation (patches/1xx-* and the flags below): OpenWrt
# builds Wi-Fi drivers against mac80211 backports (cfg80211 6.18) rather
# than the kernel's own cfg80211 (6.12), as package/kernel/rtl8812au-ct does.
#

include $(TOPDIR)/rules.mk

PKG_NAME:=rtl8723ds
PKG_RELEASE:=7

PKG_SOURCE_PROTO:=git
PKG_SOURCE_URL:=https://github.com/armbian/rtl8723ds.git
PKG_SOURCE_DATE:=2025-10-18
PKG_SOURCE_VERSION:=8e1aa4d865e6f8709fd07cceb20b5c6eb993875b
PKG_MIRROR_HASH:=skip

PKG_LICENSE:=GPL-2.0-only
PKG_BUILD_PARALLEL:=1

PKG_CONFIG_DEPENDS:=CONFIG_RTL8723DS_CONCURRENT_MODE CONFIG_RTL8723DS_DEBUG \
	CONFIG_RTL8723DS_LOG_LEVEL

STAMP_CONFIGURED_DEPENDS := $(STAGING_DIR)/usr/include/mac80211-backport/backport/autoconf.h

include $(INCLUDE_DIR)/kernel.mk
include $(INCLUDE_DIR)/package.mk

define KernelPackage/rtl8723ds
  SUBMENU:=Wireless Drivers
  TITLE:=Realtek RTL8723DS SDIO Wi-Fi vendor driver from Armbian
  DEPENDS:=+kmod-cfg80211 +kmod-mmc
  FILES:=$(PKG_BUILD_DIR)/8723ds.ko
  AUTOLOAD:=$(call AutoProbe,8723ds)
#  CONFLICTS:=kmod-rtw88-8723ds
  MENU:=1
endef

define KernelPackage/rtl8723ds/description
  Realtek's vendor driver for the RTL8723DS SDIO Wi-Fi chip (ROCK Pi S and
  others), built from the same source and patches as Armbian 25.11.
  Replaces rtw88_8723ds. Firmware is built into the module.
  On RK3308 boards (ROCK Pi S) a boot script gives the radio a stable MAC
  address derived from the SoC serial number, as Armbian does.
endef

define KernelPackage/rtl8723ds/config
  if PACKAGE_kmod-rtl8723ds
	config RTL8723DS_CONCURRENT_MODE
		bool "Enable concurrent mode (second interface)"
		default n
		help
		  Build with CONFIG_CONCURRENT_MODE: the driver creates a second
		  interface (wlan1; the module parameter if2name sets the name)
		  so STA and AP can run at once on the same channel.
		  Armbian 25.11's recipe builds without it.

	config RTL8723DS_DEBUG
		bool "Enable driver logging"
		default n
		help
		  Build with CONFIG_RTW_DEBUG=y. Armbian builds with n, which
		  compiles out all driver messages, errors and warnings included.

	config RTL8723DS_LOG_LEVEL
		int "Default log level (1-5)"
		depends on RTL8723DS_DEBUG
		range 0 5
		default 0
		help
		  0 = none, 1 = always-printed messages, 2 = errors, 3 = warnings,
		  4 = + info (very chatty: every cfg80211 call), 5 = debug.
		  Can be changed at runtime in
		  /sys/module/8723ds/parameters/rtw_drv_log_level or at load
		  time with the rtw_drv_log_level module parameter.
  endif
endef

# The driver's include/ must come before staging's mac80211/ dir, which holds
# mac80211-internal headers (its sta_info.h would shadow the driver's).
# The driver's bundled userspace linux/wireless.h is removed in Build/Configure
# so the kernel's is used, as it is in Armbian's in-tree build.
NOSTDINC_FLAGS = \
	$(KERNEL_NOSTDINC_FLAGS) \
	-I$(PKG_BUILD_DIR)/include \
	-I$(STAGING_DIR)/usr/include/mac80211-backport \
	-I$(STAGING_DIR)/usr/include/mac80211-backport/uapi \
	-I$(STAGING_DIR)/usr/include/mac80211 \
	-I$(STAGING_DIR)/usr/include/mac80211/uapi \
	-include backport/backport.h \
	-DBUILD_OPENWRT \
	-Wno-error=missing-prototypes \
	-Wno-error=missing-declarations

# USER_EXTRA_CFLAGS is passed on the make command line, so it overrides any
# "USER_EXTRA_CFLAGS +=" inside the driver's Makefile; driver options go here.
RTL8723DS_EXTRA_CFLAGS := -Wno-error
ifeq ($(CONFIG_RTL8723DS_CONCURRENT_MODE),y)
  RTL8723DS_EXTRA_CFLAGS += -DCONFIG_CONCURRENT_MODE
endif

RTL8723DS_MAKE_OPTS :=
ifeq ($(CONFIG_RTL8723DS_DEBUG),y)
  RTL8723DS_MAKE_OPTS += CONFIG_RTW_DEBUG=y CONFIG_RTW_LOG_LEVEL=$(CONFIG_RTL8723DS_LOG_LEVEL)
endif

define Build/Configure
	rm -f $(PKG_BUILD_DIR)/include/linux/wireless.h
	$(SED) 's/^CONFIG_RTW_DEBUG.*/CONFIG_RTW_DEBUG = n/' $(PKG_BUILD_DIR)/Makefile
endef

define Build/Compile
	+$(KERNEL_MAKE) $(PKG_JOBS) \
		M="$(PKG_BUILD_DIR)" \
		NOSTDINC_FLAGS="$(NOSTDINC_FLAGS)" \
		CONFIG_RTL8723DS=m \
		$(RTL8723DS_MAKE_OPTS) \
		USER_EXTRA_CFLAGS="$(RTL8723DS_EXTRA_CFLAGS)" \
		modules
endef

define KernelPackage/rtl8723ds/install
	$(INSTALL_DIR) $(1)/etc/init.d $(1)/lib/upgrade/keep.d
	$(INSTALL_BIN) ./files/rtl8723ds-macaddr.init $(1)/etc/init.d/rtl8723ds-macaddr
	echo /etc/modules.conf > $(1)/lib/upgrade/keep.d/kmod-rtl8723ds
endef

$(eval $(call KernelPackage,rtl8723ds))
