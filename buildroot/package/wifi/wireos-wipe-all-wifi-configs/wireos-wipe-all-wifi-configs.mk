################################################################################
#
# wireos-wipe-all-wifi-configs
#
################################################################################

WIREOS_WIPE_ALL_WIFI_CONFIGS_VERSION = 1
WIREOS_WIPE_ALL_WIFI_CONFIGS_SITE_METHOD = local
WIREOS_WIPE_ALL_WIFI_CONFIGS_SITE = $(WIREOS_WIPE_ALL_WIFI_CONFIGS_PKGDIR)
WIREOS_WIPE_ALL_WIFI_CONFIGS_LICENSE = Anki-Inc.-Proprietary

define WIREOS_WIPE_ALL_WIFI_CONFIGS_INSTALL_TARGET_CMDS
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/usr/sbin
	$(INSTALL) -m 0700 $(WIREOS_WIPE_ALL_WIFI_CONFIGS_PKGDIR)/wipe-all-wifi-configs \
		$(TARGET_DIR)/usr/sbin/wipe-all-wifi-configs
	$(INSTALL) -d -m 0750 $(TARGET_DIR)/etc/sudoers.d
	$(INSTALL) -m 0644 $(WIREOS_WIPE_ALL_WIFI_CONFIGS_PKGDIR)/wipe-all-wifi-configs.sudoers \
		$(TARGET_DIR)/etc/sudoers.d/wipe-all-wifi-configs
endef

$(eval $(generic-package))
