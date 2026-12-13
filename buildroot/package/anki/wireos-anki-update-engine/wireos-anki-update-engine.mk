WIREOS_ANKI_UPDATE_ENGINE_SITE = $(WIREOS_SRC)/poky/victor/meta-anki/recipes/anki-robot
WIREOS_ANKI_UPDATE_ENGINE_SITE_METHOD = local
WIREOS_ANKI_UPDATE_ENGINE_LICENSE = Anki-Inc.-Proprietary

define WIREOS_ANKI_UPDATE_ENGINE_INSTALL_INIT_SYSTEMD
	$(INSTALL) -D -m 0644 $(@D)/files/update-engine.service $(TARGET_DIR)/usr/lib/systemd/system/update-engine.service
	$(INSTALL) -D -m 0644 $(@D)/files/update-engine-oneshot.service $(TARGET_DIR)/usr/lib/systemd/system/update-engine-oneshot.service
	$(INSTALL) -D -m 0644 $(@D)/files/update-engine.timer $(TARGET_DIR)/usr/lib/systemd/system/update-engine.timer
endef

# Reference enables the oneshot and the timer (not update-engine.service
# itself) under /usr/lib multi-user.target.wants.
define WIREOS_ANKI_UPDATE_ENGINE_ENABLE_UNITS
	mkdir -p $(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants
	ln -sf /usr/lib/systemd/system/update-engine-oneshot.service $(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants/update-engine-oneshot.service
	ln -sf /usr/lib/systemd/system/update-engine.timer $(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants/update-engine.timer
endef

WIREOS_ANKI_UPDATE_ENGINE_POST_INSTALL_TARGET_HOOKS += WIREOS_ANKI_UPDATE_ENGINE_ENABLE_UNITS

$(eval $(generic-package))
