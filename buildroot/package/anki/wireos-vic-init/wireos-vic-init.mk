WIREOS_VIC_INIT_SITE = $(WIREOS_SRC)/poky/victor/meta-anki/recipes/anki-robot
WIREOS_VIC_INIT_SITE_METHOD = local
WIREOS_VIC_INIT_LICENSE = Anki-Inc.-Proprietary

define WIREOS_VIC_INIT_INSTALL_INIT_SYSTEMD_CMDS
	$(INSTALL) -D -m 0644 $(@D)/files/vic-init.service $(TARGET_DIR)/usr/lib/systemd/system/vic-init.service
endef

define WIREOS_VIC_INIT_ENABLE_UNIT
	mkdir -p $(TARGET_DIR)/etc/systemd/system/anki-robot.target.wants
	ln -sf /usr/lib/systemd/system/vic-init.service $(TARGET_DIR)/etc/systemd/system/anki-robot.target.wants/vic-init.service
endef

WIREOS_VIC_INIT_POST_INSTALL_TARGET_HOOKS += WIREOS_VIC_INIT_ENABLE_UNIT

$(eval $(generic-package))
