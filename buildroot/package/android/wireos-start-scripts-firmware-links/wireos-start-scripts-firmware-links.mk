WIREOS_START_SCRIPTS_FIRMWARE_LINKS_VERSION = 1.0
WIREOS_START_SCRIPTS_FIRMWARE_LINKS_SITE = $(WIREOS_SRC)/poky/victor/meta-qcom/recipes-bsp/startup-scripts/files
WIREOS_START_SCRIPTS_FIRMWARE_LINKS_SITE_METHOD = local
WIREOS_START_SCRIPTS_FIRMWARE_LINKS_LICENSE = BSD-3-Clause

define WIREOS_START_SCRIPTS_FIRMWARE_LINKS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/apq8009/firmware-links.sh $(TARGET_DIR)/etc/initscripts/firmware-links.sh
	$(INSTALL) -D -m 0644 $(@D)/firmware-links.service $(TARGET_DIR)/usr/lib/systemd/system/firmware-links.service
	mkdir -p $(TARGET_DIR)/usr/lib/systemd/system/sysinit.target.wants
	ln -sf /usr/lib/systemd/system/firmware-links.service $(TARGET_DIR)/usr/lib/systemd/system/sysinit.target.wants/firmware-links.service
	mkdir -p $(TARGET_DIR)/lib/firmware
	ln -sf /firmware/image $(TARGET_DIR)/lib/firmware/updates
endef

$(eval $(generic-package))
