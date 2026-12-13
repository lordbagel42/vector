################################################################################
#
# wireos-iptables
#
################################################################################

WIREOS_IPTABLES_VERSION = 1.0
WIREOS_IPTABLES_SITE = $(BR2_EXTERNAL_WIREOS_PATH)/package/base/wireos-iptables
WIREOS_IPTABLES_SITE_METHOD = local
WIREOS_IPTABLES_LICENSE = MIT
WIREOS_IPTABLES_DEPENDENCIES = iptables

define WIREOS_IPTABLES_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(@D)/iptables.rules $(TARGET_DIR)/etc/iptables/iptables.rules
	$(INSTALL) -D -m 0644 $(@D)/ip6tables.rules $(TARGET_DIR)/etc/iptables/ip6tables.rules
	$(INSTALL) -D -m 0755 $(@D)/iptables-flush.sh $(TARGET_DIR)/etc/iptables/iptables-flush.sh
	$(INSTALL) -D -m 0755 $(@D)/ip6tables-flush.sh $(TARGET_DIR)/etc/iptables/ip6tables-flush.sh
	$(INSTALL) -D -m 0644 $(@D)/iptables.service $(TARGET_DIR)/usr/lib/systemd/system/iptables.service
	$(INSTALL) -D -m 0644 $(@D)/ip6tables.service $(TARGET_DIR)/usr/lib/systemd/system/ip6tables.service
	mkdir -p $(TARGET_DIR)/etc/systemd/system/multi-user.target.wants
	ln -sf /usr/lib/systemd/system/iptables.service $(TARGET_DIR)/etc/systemd/system/multi-user.target.wants/iptables.service
	ln -sf /usr/lib/systemd/system/ip6tables.service $(TARGET_DIR)/etc/systemd/system/multi-user.target.wants/ip6tables.service
endef

$(eval $(generic-package))
