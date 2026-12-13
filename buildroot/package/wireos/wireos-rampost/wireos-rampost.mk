################################################################################
#
# wireos-rampost
#
# meta-vicos/recipes-core/rampost (anki/rampost/Makefile, rampost binary).
# animfail comes from the same Makefile and has its own package.
#
################################################################################

WIREOS_RAMPOST_SITE = $(WIREOS_SRC)/anki/rampost
WIREOS_RAMPOST_SITE_METHOD = local
WIREOS_RAMPOST_CFLAGS = $(TARGET_CFLAGS) -Os -Wall -Wno-unused-result -Wno-strict-aliasing -fPIC

define WIREOS_RAMPOST_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D) CC="$(TARGET_CC)" CFLAGS="$(WIREOS_RAMPOST_CFLAGS)" LDFLAGS="$(TARGET_LDFLAGS)" rampost
endef

define WIREOS_RAMPOST_INSTALL_TARGET_CMDS
	$(INSTALL) -m 0755 $(@D)/rampost $(TARGET_DIR)/usr/bin/rampost
endef

$(eval $(generic-package))
