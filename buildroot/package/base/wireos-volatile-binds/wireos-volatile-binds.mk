################################################################################
#
# wireos-volatile-binds
#
################################################################################

WIREOS_VOLATILE_BINDS_VERSION = 1.0
WIREOS_VOLATILE_BINDS_SITE = $(BR2_EXTERNAL_WIREOS_PATH)/package/base/wireos-volatile-binds
WIREOS_VOLATILE_BINDS_SITE_METHOD = local
WIREOS_VOLATILE_BINDS_LICENSE = MIT
WIREOS_VOLATILE_BINDS_LICENSE_FILES = COPYING.MIT

WIREOS_VOLATILE_BINDS_BINDS = \
	/var/volatile/lib /var/lib \
	/var/volatile/cache /var/cache \
	/var/volatile/spool /var/spool \
	/var/volatile/srv /srv

define WIREOS_VOLATILE_BINDS_INSTALL_TARGET_CMDS
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/usr/sbin
	$(INSTALL) -m 0755 $(@D)/mount-copybind $(TARGET_DIR)/usr/sbin/mount-copybind
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/usr/lib/systemd/system
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/tmpfiles.d
	ln -sf /dev/null $(TARGET_DIR)/etc/tmpfiles.d/etc.conf
	ln -sf /dev/null $(TARGET_DIR)/etc/tmpfiles.d/home.conf
	set -- $(WIREOS_VOLATILE_BINDS_BINDS); \
	while [ $$# -ge 2 ]; do \
		what=$$1; where=$$2; shift 2; \
		service=$$(echo $${what#/} | tr / -).service; \
		sed -e "s#@what@#$$what#g" -e "s#@where@#$$where#g" \
			-e "s#@whatparent@#$${what%/*}#g" \
			-e "s#@whereparent@#$${where%/*}#g" \
			-e "s#@avoid_overlayfs@#0#g" \
			$(@D)/volatile-binds.service.in > $(TARGET_DIR)/usr/lib/systemd/system/$$service; \
		chmod 0644 $(TARGET_DIR)/usr/lib/systemd/system/$$service; \
		mkdir -p $(TARGET_DIR)/etc/systemd/system/local-fs.target.wants; \
		ln -sf /usr/lib/systemd/system/$$service $(TARGET_DIR)/etc/systemd/system/local-fs.target.wants/$$service; \
		if [ "$$where" = "/var/lib" ]; then var_lib_service=$$service; fi; \
	done; \
	if [ -n "$$var_lib_service" ]; then \
		sed -i -e "/^Before=/s/\$$/ systemd-random-seed.service systemd-timesyncd.service/" \
			-e "/^WantedBy=/s/\$$/ systemd-random-seed.service systemd-timesyncd.service/" \
			$(TARGET_DIR)/usr/lib/systemd/system/$$var_lib_service; \
		mkdir -p $(TARGET_DIR)/etc/systemd/system/systemd-random-seed.service.wants \
			$(TARGET_DIR)/etc/systemd/system/systemd-timesyncd.service.wants; \
		ln -sf /usr/lib/systemd/system/$$var_lib_service $(TARGET_DIR)/etc/systemd/system/systemd-random-seed.service.wants/$$var_lib_service; \
		ln -sf /usr/lib/systemd/system/systemd-timesyncd.service.wants/$$var_lib_service $(TARGET_DIR)/etc/systemd/system/systemd-timesyncd.service.wants/$$var_lib_service; \
	fi
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/usr/lib/systemd/system-preset
	printf 'enable var-volatile-*.service\n' > $(TARGET_DIR)/usr/lib/systemd/system-preset/98-volatile-binds.preset
endef

$(eval $(generic-package))
