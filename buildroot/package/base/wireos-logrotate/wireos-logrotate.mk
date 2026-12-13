################################################################################
#
# wireos-logrotate
#
################################################################################

WIREOS_LOGROTATE_VERSION = 1.0
WIREOS_LOGROTATE_SITE = $(BR2_EXTERNAL_WIREOS_PATH)/package/base/wireos-logrotate
WIREOS_LOGROTATE_SITE_METHOD = local
WIREOS_LOGROTATE_LICENSE = MIT
WIREOS_LOGROTATE_DEPENDENCIES = logrotate

WIREOS_LOGROTATE_EXAMPLES = $(WIREOS_SRC)/poky/openembedded-core/meta/recipes-extended/logrotate

define WIREOS_LOGROTATE_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(@D)/logrotate.service $(TARGET_DIR)/usr/lib/systemd/system/logrotate.service
	$(INSTALL) -D -m 0644 $(@D)/logrotate.timer $(TARGET_DIR)/usr/lib/systemd/system/logrotate.timer
	mkdir -p $(TARGET_DIR)/etc/systemd/system/timers.target.wants
	ln -sf /usr/lib/systemd/system/logrotate.timer $(TARGET_DIR)/etc/systemd/system/timers.target.wants/logrotate.timer
endef

$(eval $(generic-package))
