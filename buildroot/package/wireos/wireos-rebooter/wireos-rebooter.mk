################################################################################
#
# wireos-rebooter
#
# meta-anki/recipes/rebooter (anki/rebooter): /usr/sbin/rebooter.sh plus
# rebooter.service/rebooter.timer in /etc/systemd/system; only the timer is
# enabled (multi-user.target.wants), matching the reference image.
#
################################################################################

WIREOS_REBOOTER_SITE = $(WIREOS_SRC)/anki/rebooter
WIREOS_REBOOTER_SITE_METHOD = local

define WIREOS_REBOOTER_INSTALL_TARGET_CMDS
	$(INSTALL) -m 0755 $(WIREOS_REBOOTER_SITE)/rebooter.sh $(TARGET_DIR)/usr/sbin/rebooter.sh
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/systemd/system/multi-user.target.wants
	$(INSTALL) -D -m 0644 $(WIREOS_REBOOTER_SITE)/rebooter.service $(TARGET_DIR)/etc/systemd/system/rebooter.service
	$(INSTALL) -m 0644 $(WIREOS_REBOOTER_SITE)/rebooter.timer $(TARGET_DIR)/etc/systemd/system/rebooter.timer
	ln -sf /etc/systemd/system/rebooter.timer $(TARGET_DIR)/etc/systemd/system/multi-user.target.wants/rebooter.timer
endef

$(eval $(generic-package))
