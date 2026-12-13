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

# btop.conf comes from the extra-conf recipe in Yocto (mode 0755 in
# the reference image); install it from the wire-os submodule.
WIREOS_BTOP_CONF = $(WIREOS_SRC)/poky/victor/meta-vicos/recipes-core/extra-conf/extra-conf/other/btop.conf

define WIREOS_BTOP_INSTALL_TARGET_CMDS
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/usr/bin
	$(INSTALL) -m 0755 $(@D)/btop $(TARGET_DIR)/usr/bin/btop
	$(INSTALL) -D -m 0755 $(WIREOS_BTOP_CONF) $(TARGET_DIR)/etc/btop.conf
endef

$(eval $(cmake-package))
