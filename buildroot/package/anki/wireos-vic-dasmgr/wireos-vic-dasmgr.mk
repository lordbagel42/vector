WIREOS_VIC_DASMGR_SITE = $(WIREOS_SRC)/poky/victor/meta-anki/recipes/anki-robot
WIREOS_VIC_DASMGR_SITE_METHOD = local
WIREOS_VIC_DASMGR_LICENSE = Anki-Inc.-Proprietary

define WIREOS_VIC_DASMGR_INSTALL_INIT_SYSTEMD_CMDS
	$(INSTALL) -D -m 0644 $(@D)/files/vic-dasmgr.service $(TARGET_DIR)/usr/lib/systemd/system/vic-dasmgr.service
endef


$(eval $(generic-package))
