################################################################################
#
# wireos-update-os
#
# meta-anki/recipes/update-os: /usr/sbin/update-os (0700).
#
################################################################################

WIREOS_UPDATE_OS_SITE = $(WIREOS_SRC)/poky/victor/meta-anki/recipes/update-os/files
WIREOS_UPDATE_OS_SITE_METHOD = local

define WIREOS_UPDATE_OS_INSTALL_TARGET_CMDS
	$(INSTALL) -m 0700 $(WIREOS_UPDATE_OS_SITE)/update-os.sh $(TARGET_DIR)/usr/sbin/update-os
endef

$(eval $(generic-package))
