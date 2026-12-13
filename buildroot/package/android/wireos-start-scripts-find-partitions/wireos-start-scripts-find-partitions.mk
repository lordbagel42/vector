WIREOS_START_SCRIPTS_FIND_PARTITIONS_VERSION = 1.0
WIREOS_START_SCRIPTS_FIND_PARTITIONS_SITE = $(WIREOS_SRC)/poky/victor/meta-qcom/recipes-bsp/startup-scripts/files
WIREOS_START_SCRIPTS_FIND_PARTITIONS_SITE_METHOD = local
WIREOS_START_SCRIPTS_FIND_PARTITIONS_LICENSE = BSD-3-Clause

define WIREOS_START_SCRIPTS_FIND_PARTITIONS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/apq8009/find_partitions.sh $(TARGET_DIR)/etc/initscripts/find_partitions.sh
	$(INSTALL) -D -m 0644 $(@D)/find_partitions.service $(TARGET_DIR)/usr/lib/systemd/system/find_partitions.service
	mkdir -p $(TARGET_DIR)/usr/lib/systemd/system/sysinit.target.wants
	ln -sf /usr/lib/systemd/system/find_partitions.service $(TARGET_DIR)/usr/lib/systemd/system/sysinit.target.wants/find_partitions.service
endef

$(eval $(generic-package))
