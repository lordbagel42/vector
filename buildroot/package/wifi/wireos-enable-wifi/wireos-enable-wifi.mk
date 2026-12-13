################################################################################
#
# wireos-enable-wifi
#
################################################################################

WIREOS_ENABLE_WIFI_VERSION = 1
WIREOS_ENABLE_WIFI_SITE_METHOD = local
WIREOS_ENABLE_WIFI_SITE = $(WIREOS_ENABLE_WIFI_PKGDIR)
WIREOS_ENABLE_WIFI_LICENSE = MIT
WIREOS_ENABLE_WIFI_DEPENDENCIES = wireos-connman

define WIREOS_ENABLE_WIFI_INSTALL_TARGET_CMDS
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/initscripts
	$(INSTALL) -m 0755 $(WIREOS_ENABLE_WIFI_PKGDIR)/enable-wifi \
		$(TARGET_DIR)/etc/initscripts/enable-wifi
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants
	$(INSTALL) -m 0644 $(WIREOS_ENABLE_WIFI_PKGDIR)/enable-wifi.service \
		$(TARGET_DIR)/usr/lib/systemd/system/enable-wifi.service
	ln -sf /usr/lib/systemd/system/enable-wifi.service \
		$(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants/enable-wifi.service
endef

$(eval $(generic-package))
