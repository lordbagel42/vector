WIREOS_VIC_CLOUD_SITE = $(WIREOS_SRC)/poky/victor/meta-anki/recipes/anki-robot
WIREOS_VIC_CLOUD_SITE_METHOD = local
WIREOS_VIC_CLOUD_LICENSE = Anki-Inc.-Proprietary

define WIREOS_VIC_CLOUD_INSTALL_INIT_SYSTEMD_CMDS
	$(INSTALL) -D -m 0644 $(@D)/files/vic-cloud.service $(TARGET_DIR)/usr/lib/systemd/system/vic-cloud.service
endef

define WIREOS_VIC_CLOUD_ENABLE_UNIT
	mkdir -p $(TARGET_DIR)/etc/systemd/system/anki-robot.target.wants
	ln -sf /usr/lib/systemd/system/vic-cloud.service $(TARGET_DIR)/etc/systemd/system/anki-robot.target.wants/vic-cloud.service
endef

WIREOS_VIC_CLOUD_POST_INSTALL_TARGET_HOOKS += WIREOS_VIC_CLOUD_ENABLE_UNIT

$(eval $(generic-package))
