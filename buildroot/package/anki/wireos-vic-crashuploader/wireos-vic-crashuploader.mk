WIREOS_VIC_CRASHUPLOADER_SITE = $(WIREOS_SRC)/poky/victor/meta-anki/recipes/anki-robot
WIREOS_VIC_CRASHUPLOADER_SITE_METHOD = local
WIREOS_VIC_CRASHUPLOADER_LICENSE = Anki-Inc.-Proprietary

define WIREOS_VIC_CRASHUPLOADER_INSTALL_INIT_SYSTEMD_CMDS
	$(INSTALL) -D -m 0644 $(@D)/files/vic-crashuploader.service $(TARGET_DIR)/usr/lib/systemd/system/vic-crashuploader.service
endef


$(eval $(generic-package))
