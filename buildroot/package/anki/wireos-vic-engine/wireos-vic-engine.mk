WIREOS_VIC_ENGINE_SITE = $(WIREOS_SRC)/poky/victor/meta-anki/recipes/anki-robot
WIREOS_VIC_ENGINE_SITE_METHOD = local
WIREOS_VIC_ENGINE_LICENSE = Anki-Inc.-Proprietary

define WIREOS_VIC_ENGINE_INSTALL_INIT_SYSTEMD_CMDS
	$(INSTALL) -D -m 0644 $(@D)/files/vic-engine.service $(TARGET_DIR)/usr/lib/systemd/system/vic-engine.service
endef

define WIREOS_VIC_ENGINE_INSTALL_EXTRA_CMDS
	$(INSTALL) -D -m 0644 $(@D)/files/engine.sudoers $(TARGET_DIR)/etc/sudoers.d/engine
endef

WIREOS_VIC_ENGINE_POST_INSTALL_TARGET_HOOKS += WIREOS_VIC_ENGINE_INSTALL_EXTRA
define WIREOS_VIC_ENGINE_ENABLE_UNIT
	mkdir -p $(TARGET_DIR)/etc/systemd/system/anki-robot.target.wants
	ln -sf /usr/lib/systemd/system/vic-engine.service $(TARGET_DIR)/etc/systemd/system/anki-robot.target.wants/vic-engine.service
endef

WIREOS_VIC_ENGINE_POST_INSTALL_TARGET_HOOKS += WIREOS_VIC_ENGINE_ENABLE_UNIT

$(eval $(generic-package))
