################################################################################
#
# wireos-syslog-ng
#
################################################################################

WIREOS_SYSLOG_NG_VERSION = 1.0
WIREOS_SYSLOG_NG_SITE = $(BR2_EXTERNAL_WIREOS_PATH)/package/base/wireos-syslog-ng
WIREOS_SYSLOG_NG_SITE_METHOD = local
WIREOS_SYSLOG_NG_LICENSE = MIT
WIREOS_SYSLOG_NG_DEPENDENCIES = syslog-ng

define WIREOS_SYSLOG_NG_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/syslog-ng.conf $(TARGET_DIR)/etc/syslog-ng/syslog-ng.conf
	$(INSTALL) -D -m 0644 $(@D)/syslog-ng-tmp.conf $(TARGET_DIR)/etc/tmpfiles.d/syslog-ng.conf
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/default/volatiles
	$(INSTALL) -m 0755 $(@D)/volatiles.03_syslog-ng $(TARGET_DIR)/etc/default/volatiles/03_syslog-ng
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/var/lib/syslog-ng
	mkdir -p $(TARGET_DIR)/etc/systemd/system/multi-user.target.wants
	ln -sf /usr/lib/systemd/system/syslog-ng@.service $(TARGET_DIR)/etc/systemd/system/multi-user.target.wants/syslog-ng@default.service
	# Reference also has the vendor link under /usr/lib (relative ../).
	mkdir -p $(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants
	ln -sf ../syslog-ng@.service $(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants/syslog-ng@default.service
endef

$(eval $(generic-package))
