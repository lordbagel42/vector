################################################################################
#
# wireos-btop (btop 1.4.6)
#
################################################################################

WIREOS_BTOP_VERSION = 1.4.6
WIREOS_BTOP_SOURCE = v$(WIREOS_BTOP_VERSION).tar.gz
WIREOS_BTOP_SITE = https://github.com/aristocratos/btop/archive/refs/tags
WIREOS_BTOP_LICENSE = Apache-2.0
WIREOS_BTOP_LICENSE_FILES = LICENSE
WIREOS_BTOP_DEPENDENCIES = ncurses
WIREOS_BTOP_CONF_OPTS = -DBUILD_TESTING=OFF -DBTOP_GPU=OFF
# btop's CMakeLists rejects in-source builds.
WIREOS_BTOP_SUPPORTS_IN_SOURCE_BUILD = NO

# /etc/btop.conf is owned by wireos-extra-conf (wireos area), not here.
define WIREOS_BTOP_INSTALL_TARGET_CMDS
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/usr/bin
	$(INSTALL) -m 0755 $(@D)/buildroot-build/btop $(TARGET_DIR)/usr/bin/btop
endef

$(eval $(cmake-package))
