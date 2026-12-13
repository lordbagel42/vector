################################################################################
#
# wireos-ankiwifi
#
################################################################################

WIREOS_ANKIWIFI_VERSION = 1
WIREOS_ANKIWIFI_SITE_METHOD = local
WIREOS_ANKIWIFI_SITE = $(WIREOS_ANKIWIFI_PKGDIR)
WIREOS_ANKIWIFI_LICENSE = Anki-Inc.-Proprietary

define WIREOS_ANKIWIFI_INSTALL_TARGET_CMDS
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/var/lib/connman
	$(INSTALL) -m 0644 $(WIREOS_ANKIWIFI_PKGDIR)/settings \
		$(TARGET_DIR)/var/lib/connman/settings
endef

$(eval $(generic-package))
