################################################################################
#
# wireos-neofetch
#
# meta-anki/recipes-stupid/neofetch: /usr/bin/neofetch and /etc/vector-ascii.
# Prefixed wireos- because there is no clash-free neofetch package name once
# the symbol must not collide with a future stock one; keep in sync with
# wireos.config.
#
################################################################################

WIREOS_NEOFETCH_SITE = $(WIREOS_SRC)/poky/victor/meta-anki/recipes-stupid/neofetch/neofetch
WIREOS_NEOFETCH_SITE_METHOD = local

define WIREOS_NEOFETCH_INSTALL_TARGET_CMDS
	$(INSTALL) -m 0755 $(WIREOS_NEOFETCH_SITE)/neofetch $(TARGET_DIR)/usr/bin/neofetch
	$(INSTALL) -m 0755 $(WIREOS_NEOFETCH_SITE)/vector-ascii $(TARGET_DIR)/etc/vector-ascii
endef

$(eval $(generic-package))
