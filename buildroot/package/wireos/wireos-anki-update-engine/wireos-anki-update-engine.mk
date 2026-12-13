################################################################################
#
# wireos-anki-update-engine
#
# meta-anki/recipes/anki-robot/anki-update-engine.bb: the OTA systemd units
# (update-engine.service, update-engine-oneshot.service, update-engine.timer)
# that wrap /anki/bin/update-engine (victor, anki area). Installs the three
# unit files to /usr/lib/systemd/system and enables the oneshot and the
# timer from multi-user.target.wants, matching the reference image.
# update-engine.service itself is not enabled; the timer/oneshot start it.
#
################################################################################

WIREOS_ANKI_UPDATE_ENGINE_SITE = $(WIREOS_SRC)/poky/victor/meta-anki/recipes/anki-robot/files
WIREOS_ANKI_UPDATE_ENGINE_SITE_METHOD = local

define WIREOS_ANKI_UPDATE_ENGINE_INSTALL_INIT_SYSTEMD
	for f in update-engine.service update-engine-oneshot.service update-engine.timer; do \
		$(INSTALL) -m 0644 $(WIREOS_ANKI_UPDATE_ENGINE_SITE)/$$f $(TARGET_DIR)/usr/lib/systemd/system/$$f; \
	done
	$(INSTALL) -d $(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants
	ln -sf ../update-engine-oneshot.service $(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants/update-engine-oneshot.service
	ln -sf ../update-engine.timer $(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants/update-engine.timer
endef

$(eval $(generic-package))
