WIREOS_VIC_LOG_UPLOADER_SITE = $(WIREOS_SRC)/poky/victor/meta-anki/recipes/anki-robot
WIREOS_VIC_LOG_UPLOADER_SITE_METHOD = local
WIREOS_VIC_LOG_UPLOADER_LICENSE = Anki-Inc.-Proprietary

define WIREOS_VIC_LOG_UPLOADER_INSTALL_INIT_SYSTEMD_CMDS
	$(INSTALL) -D -m 0644 $(@D)/files/vic-log-uploader.service $(TARGET_DIR)/usr/lib/systemd/system/vic-log-uploader.service
endef


$(eval $(generic-package))
