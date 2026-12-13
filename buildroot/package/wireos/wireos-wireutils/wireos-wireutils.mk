################################################################################
#
# wireos-wireutils
#
# meta-anki/recipes-helpful/wireutils: ddn, vmesg, reonboard, temper in
# /usr/sbin.
#
################################################################################

WIREOS_WIREUTILS_SITE = $(WIREOS_SRC)/poky/victor/meta-anki/recipes-helpful/wireutils/wireutils
WIREOS_WIREUTILS_SITE_METHOD = local

define WIREOS_WIREUTILS_INSTALL_TARGET_CMDS
	$(INSTALL) -m 0755 $(WIREOS_WIREUTILS_SITE)/ddn.sh $(TARGET_DIR)/usr/sbin/ddn
	$(INSTALL) -m 0755 $(WIREOS_WIREUTILS_SITE)/vmesg.sh $(TARGET_DIR)/usr/sbin/vmesg
	$(INSTALL) -m 0755 $(WIREOS_WIREUTILS_SITE)/reonboard.sh $(TARGET_DIR)/usr/sbin/reonboard
	$(INSTALL) -m 0755 $(WIREOS_WIREUTILS_SITE)/temper.sh $(TARGET_DIR)/usr/sbin/temper
endef

$(eval $(generic-package))
