################################################################################
#
# wireos-rsyncd
#
################################################################################

WIREOS_RSYNCD_VERSION = 1.0
WIREOS_RSYNCD_SITE = $(BR2_EXTERNAL_WIREOS_PATH)/package/base/wireos-rsyncd
WIREOS_RSYNCD_SITE_METHOD = local
WIREOS_RSYNCD_LICENSE = MIT
WIREOS_RSYNCD_DEPENDENCIES = rsync

define WIREOS_RSYNCD_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(@D)/rsyncd-victor.conf $(TARGET_DIR)/etc/rsyncd-victor.conf
	$(INSTALL) -D -m 0644 $(@D)/rsyncd.service $(TARGET_DIR)/usr/lib/systemd/system/rsyncd.service
endef

$(eval $(generic-package))
