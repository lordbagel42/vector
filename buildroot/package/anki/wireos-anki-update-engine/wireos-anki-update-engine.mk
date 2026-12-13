WIREOS_ANKI_UPDATE_ENGINE_SITE = $(WIREOS_SRC)/poky/victor/meta-anki/recipes/anki-robot
WIREOS_ANKI_UPDATE_ENGINE_SITE_METHOD = local
WIREOS_ANKI_UPDATE_ENGINE_LICENSE = Anki-Inc.-Proprietary

define WIREOS_ANKI_UPDATE_ENGINE_INSTALL_INIT_SYSTEMD_CMDS
	$(INSTALL) -D -m 0644 $(@D)/files/update-engine.service $(TARGET_DIR)/usr/lib/systemd/system/update-engine.service
	$(INSTALL) -D -m 0644 $(@D)/files/update-engine-oneshot.service $(TARGET_DIR)/usr/lib/systemd/system/update-engine-oneshot.service
	$(INSTALL) -D -m 0644 $(@D)/files/update-engine.timer $(TARGET_DIR)/usr/lib/systemd/system/update-engine.timer
endef


$(eval $(generic-package))
