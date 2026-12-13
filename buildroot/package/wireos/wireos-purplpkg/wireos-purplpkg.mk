################################################################################
#
# wireos-purplpkg
#
# meta-vicos/recipes-extended/purplpkg (external/purplpkg): the bash script
# installed as /usr/sbin/purplpkg.
#
################################################################################

WIREOS_PURPLPKG_SITE = $(WIREOS_SRC)/external/purplpkg/bash
WIREOS_PURPLPKG_SITE_METHOD = local

define WIREOS_PURPLPKG_INSTALL_TARGET_CMDS
	$(INSTALL) -m 0755 $(WIREOS_PURPLPKG_SITE)/purplpkg.sh $(TARGET_DIR)/usr/sbin/purplpkg
endef

$(eval $(generic-package))
