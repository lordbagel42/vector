################################################################################
#
# wireos-animfail
#
# meta-vicos/recipes-extended/animfail: /usr/bin/animfail plus its unit.
# The unit ships disabled in the reference image (no .wants symlink); it is
# only started manually when vic-bootAnim fails.
#
################################################################################

WIREOS_ANIMFAIL_SITE = $(WIREOS_SRC)/anki/rampost
WIREOS_ANIMFAIL_SITE_METHOD = local
WIREOS_ANIMFAIL_CFLAGS = $(TARGET_CFLAGS) -Os -Wall -Wno-error -Wno-unused-result -Wno-strict-aliasing -fPIC
WIREOS_ANIMFAIL_UNIT_DIR = $(WIREOS_SRC)/poky/victor/meta-vicos/recipes-extended/animfail/files

define WIREOS_ANIMFAIL_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D) CC="$(TARGET_CC)" CFLAGS="$(WIREOS_ANIMFAIL_CFLAGS)" LDFLAGS="$(TARGET_LDFLAGS)" animfail
endef

define WIREOS_ANIMFAIL_INSTALL_TARGET_CMDS
	$(INSTALL) -m 0755 $(@D)/animfail $(TARGET_DIR)/usr/bin/animfail
endef

define WIREOS_ANIMFAIL_INSTALL_INIT_SYSTEMD
	$(INSTALL) -D -m 0644 $(WIREOS_ANIMFAIL_UNIT_DIR)/animfail.service $(TARGET_DIR)/usr/lib/systemd/system/animfail.service
endef

$(eval $(generic-package))
