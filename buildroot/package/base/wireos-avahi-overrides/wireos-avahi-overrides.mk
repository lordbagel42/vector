################################################################################
#
# wireos-avahi-overrides
#
################################################################################

WIREOS_AVAHI_OVERRIDES_VERSION = 1.0
WIREOS_AVAHI_OVERRIDES_SITE = $(BR2_EXTERNAL_WIREOS_PATH)/package/base/wireos-avahi-overrides
WIREOS_AVAHI_OVERRIDES_SITE_METHOD = local
WIREOS_AVAHI_OVERRIDES_LICENSE = MIT
WIREOS_AVAHI_OVERRIDES_DEPENDENCIES = avahi

define WIREOS_AVAHI_OVERRIDES_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(@D)/avahi-daemon.conf $(TARGET_DIR)/etc/avahi/avahi-daemon.conf
	$(INSTALL) -D -m 0644 $(@D)/avahi-daemon.service $(TARGET_DIR)/usr/lib/systemd/system/avahi-daemon.service
	$(INSTALL) -D -m 0644 $(@D)/ankivector.service $(TARGET_DIR)/etc/avahi/services/ankivector.service
	$(INSTALL) -D -m 0755 $(@D)/vhostname $(TARGET_DIR)/usr/sbin/vhostname
	$(INSTALL) -D -m 0755 $(@D)/vhostname-publish $(TARGET_DIR)/usr/sbin/vhostname-publish
	$(INSTALL) -D -m 0644 $(@D)/vhostname-publish.service $(TARGET_DIR)/usr/lib/systemd/system/vhostname-publish.service
	rm -f $(TARGET_DIR)/etc/avahi/hosts
	mkdir -p $(TARGET_DIR)/run/avahi
	ln -sf /run/avahi/hosts $(TARGET_DIR)/etc/avahi/hosts
	rm -f $(TARGET_DIR)/usr/lib/systemd/system/avahi-daemon.socket
	mkdir -p $(TARGET_DIR)/etc/systemd/system/multi-user.target.requires
	ln -sf /usr/lib/systemd/system/avahi-daemon.service $(TARGET_DIR)/etc/systemd/system/multi-user.target.requires/avahi-daemon.service
	mkdir -p $(TARGET_DIR)/etc/systemd/system/multi-user.target.wants
	ln -sf /usr/lib/systemd/system/vhostname-publish.service $(TARGET_DIR)/etc/systemd/system/multi-user.target.wants/vhostname-publish.service
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/usr/lib/systemd/system-preset
	printf 'enable avahi-daemon.service\nenable vhostname-publish.service\n' > $(TARGET_DIR)/usr/lib/systemd/system-preset/98-wireos-avahi.preset
endef

$(eval $(generic-package))
