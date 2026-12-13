WIREOS_ANKI_ROBOT_TARGET_SITE = $(WIREOS_SRC)/poky/victor/meta-anki/recipes/anki-robot
WIREOS_ANKI_ROBOT_TARGET_SITE_METHOD = local
WIREOS_ANKI_ROBOT_TARGET_LICENSE = Anki-Inc.-Proprietary

define WIREOS_ANKI_ROBOT_TARGET_INSTALL_INIT_SYSTEMD
	$(INSTALL) -D -m 0644 $(@D)/files/anki-robot.target $(TARGET_DIR)/usr/lib/systemd/system/anki-robot.target
	$(INSTALL) -D -m 0644 $(@D)/files/multi-user-done.service $(TARGET_DIR)/usr/lib/systemd/system/multi-user-done.service
	$(INSTALL) -D -m 0644 $(@D)/files/start-anki.service $(TARGET_DIR)/usr/lib/systemd/system/start-anki.service
endef

define WIREOS_ANKI_ROBOT_TARGET_INSTALL_EXTRA_CMDS
	$(INSTALL) -D -m 0644 $(@D)/files/anki.sudoers $(TARGET_DIR)/etc/sudoers.d/anki
endef

WIREOS_ANKI_ROBOT_TARGET_POST_INSTALL_TARGET_HOOKS += WIREOS_ANKI_ROBOT_TARGET_INSTALL_EXTRA
define WIREOS_ANKI_ROBOT_TARGET_VICTOR_ALIAS
	mkdir -p $(TARGET_DIR)/usr/lib/systemd/system
	ln -sf anki-robot.target $(TARGET_DIR)/usr/lib/systemd/system/victor.target
	mkdir -p $(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants
	ln -sf /usr/lib/systemd/system/multi-user-done.service $(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants/multi-user-done.service
	ln -sf /usr/lib/systemd/system/start-anki.service $(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants/start-anki.service
endef

WIREOS_ANKI_ROBOT_TARGET_POST_INSTALL_TARGET_HOOKS += WIREOS_ANKI_ROBOT_TARGET_VICTOR_ALIAS

$(eval $(generic-package))
