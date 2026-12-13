################################################################################
#
# wireos-iptables-persistent
#
# meta-vicos/recipes-connectivity/iptables-persistent: eng (non-user,
# non-oskr) rules for both iptables and ip6tables in /etc/iptables, the
# flush scripts, and the units in /usr/lib/systemd/system enabled from
# /etc/systemd/system/multi-user.target.wants in the reference image.
# Yocto installed units to /usr/lib/systemd/system and symlinked them into
# /etc/systemd/system/multi-user.target.wants; reproduce that exactly.
#
################################################################################

WIREOS_IPTABLES_PERSISTENT_SITE = $(WIREOS_SRC)/poky/victor/meta-vicos/recipes-connectivity/iptables-persistent/files
WIREOS_IPTABLES_PERSISTENT_SITE_METHOD = local
WIREOS_IPTABLES_PERSISTENT_DEPENDENCIES = iptables

define WIREOS_IPTABLES_PERSISTENT_INSTALL_TARGET_CMDS
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/iptables
	$(INSTALL) -m 0644 $(WIREOS_IPTABLES_PERSISTENT_SITE)/iptables-eng.rules $(TARGET_DIR)/etc/iptables/iptables.rules
	$(INSTALL) -m 0644 $(WIREOS_IPTABLES_PERSISTENT_SITE)/iptables-flush.sh $(TARGET_DIR)/etc/iptables/iptables-flush.sh
	$(INSTALL) -m 0644 $(WIREOS_IPTABLES_PERSISTENT_SITE)/ip6tables-eng.rules $(TARGET_DIR)/etc/iptables/ip6tables.rules
	$(INSTALL) -m 0644 $(WIREOS_IPTABLES_PERSISTENT_SITE)/ip6tables-flush.sh $(TARGET_DIR)/etc/iptables/ip6tables-flush.sh
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/systemd/system/multi-user.target.wants
	for f in iptables.service ip6tables.service; do \
		$(INSTALL) -m 0644 $(WIREOS_IPTABLES_PERSISTENT_SITE)/$$f $(TARGET_DIR)/usr/lib/systemd/system/$$f; \
		ln -sf /usr/lib/systemd/system/$$f $(TARGET_DIR)/etc/systemd/system/multi-user.target.wants/$$f; \
	done
endef

$(eval $(generic-package))
