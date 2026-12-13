WIREOS_VIC_BOOTANIM_SITE = $(WIREOS_SRC)/poky/victor/meta-anki/recipes/anki-robot
WIREOS_VIC_BOOTANIM_SITE_METHOD = local
WIREOS_VIC_BOOTANIM_LICENSE = Anki-Inc.-Proprietary

define WIREOS_VIC_BOOTANIM_INSTALL_INIT_SYSTEMD_CMDS
	$(INSTALL) -D -m 0644 $(@D)/files/vic-bootAnim.service $(TARGET_DIR)/usr/lib/systemd/system/vic-bootAnim.service
endef

define WIREOS_VIC_BOOTANIM_ENABLE_UNIT
	mkdir -p $(TARGET_DIR)/etc/systemd/system/sysinit.target.wants
	ln -sf /usr/lib/systemd/system/vic-bootAnim.service $(TARGET_DIR)/etc/systemd/system/sysinit.target.wants/vic-bootAnim.service
endef

WIREOS_VIC_BOOTANIM_POST_INSTALL_TARGET_HOOKS += WIREOS_VIC_BOOTANIM_ENABLE_UNIT

$(eval $(generic-package))
