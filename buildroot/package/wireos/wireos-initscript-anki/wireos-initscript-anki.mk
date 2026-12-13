################################################################################
#
# wireos-initscript-anki
#
# meta-vicos/recipes-core/initscript-anki: /usr/bin/rampost-init.sh,
# /etc/syscon.dfu, rampost.service (enabled from sysinit.target).
#
################################################################################

WIREOS_INITSCRIPT_ANKI_SITE = $(WIREOS_SRC)/poky/victor/meta-vicos/recipes-core/initscript-anki
WIREOS_INITSCRIPT_ANKI_SITE_METHOD = local

define WIREOS_INITSCRIPT_ANKI_INSTALL_TARGET_CMDS
	$(INSTALL) -m 0755 $(WIREOS_INITSCRIPT_ANKI_SITE)/files/rampost-init.sh $(TARGET_DIR)/usr/bin/rampost-init.sh
	$(INSTALL) -m 0644 $(WIREOS_INITSCRIPT_ANKI_SITE)/files/syscon.dfu $(TARGET_DIR)/etc/syscon.dfu
endef

define WIREOS_INITSCRIPT_ANKI_INSTALL_INIT_SYSTEMD
	$(INSTALL) -D -m 0644 $(WIREOS_INITSCRIPT_ANKI_SITE)/files/rampost.service $(TARGET_DIR)/usr/lib/systemd/system/rampost.service
	# reference enables the unit from /etc (enabled-units.txt: etc sysinit.target.wants rampost.service)
	$(INSTALL) -d $(TARGET_DIR)/etc/systemd/system/sysinit.target.wants
	ln -sf /usr/lib/systemd/system/rampost.service $(TARGET_DIR)/etc/systemd/system/sysinit.target.wants/rampost.service
endef

$(eval $(generic-package))
