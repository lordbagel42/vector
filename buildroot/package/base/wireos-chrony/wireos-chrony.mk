################################################################################
#
# wireos-chrony
#
################################################################################

WIREOS_CHRONY_VERSION = 1.0
WIREOS_CHRONY_SITE = $(WIREOS_SRC)/poky/meta-openembedded/meta-networking/recipes-support/chrony/chrony
WIREOS_CHRONY_SITE_METHOD = local
WIREOS_CHRONY_LICENSE = MIT
WIREOS_CHRONY_DEPENDENCIES = chrony

define WIREOS_CHRONY_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(WIREOS_SRC)/poky/meta-openembedded/meta-networking/recipes-support/chrony/chrony/chrony.conf $(TARGET_DIR)/etc/chrony.conf
	if [ -f $(TARGET_DIR)/usr/lib/systemd/system/chrony.service ]; then \
		mv $(TARGET_DIR)/usr/lib/systemd/system/chrony.service $(TARGET_DIR)/usr/lib/systemd/system/chronyd.service; \
	fi
	printf 'd /var/lib/chrony 0755 chrony chrony -\n' > $(TARGET_DIR)/etc/tmpfiles.d/chronyd.conf.tmp
	mkdir -p $(TARGET_DIR)/etc/tmpfiles.d
	mv $(TARGET_DIR)/etc/tmpfiles.d/chronyd.conf.tmp $(TARGET_DIR)/etc/tmpfiles.d/chronyd.conf
	mkdir -p $(TARGET_DIR)/etc/systemd/system/multi-user.target.wants
	rm -f $(TARGET_DIR)/etc/systemd/system/multi-user.target.wants/chrony.service
	ln -sf /usr/lib/systemd/system/chronyd.service $(TARGET_DIR)/etc/systemd/system/multi-user.target.wants/chronyd.service
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/usr/lib/systemd/system-preset
	printf 'enable chronyd.service\n' > $(TARGET_DIR)/usr/lib/systemd/system-preset/98-chrony.preset
endef

$(eval $(generic-package))
