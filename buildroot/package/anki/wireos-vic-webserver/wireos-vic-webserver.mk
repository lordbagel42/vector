WIREOS_VIC_WEBSERVER_SITE = $(WIREOS_SRC)/poky/victor/meta-anki/recipes/anki-robot
WIREOS_VIC_WEBSERVER_SITE_METHOD = local
WIREOS_VIC_WEBSERVER_LICENSE = Anki-Inc.-Proprietary

define WIREOS_VIC_WEBSERVER_INSTALL_INIT_SYSTEMD_CMDS
	$(INSTALL) -D -m 0644 $(@D)/files/vic-webserver.service $(TARGET_DIR)/usr/lib/systemd/system/vic-webserver.service
endef


$(eval $(generic-package))
