################################################################################
#
# wireos-extra-conf
#
# meta-vicos/recipes-core/extra-conf: /etc/initscripts/*, the system services
# in /usr/lib/systemd/system (ankiinit, anki-audio-init, logd, mount-data,
# partition-links, setup-persist, enable-wifi, rsyncd) plus export-gpio,
# set-timezone and /etc/btop.conf. mm-anki-camera/mm-qcamera-daemon units are
# installed here in Yocto and enabled the same way, but the binaries and the
# units' ownership belong to the qcom-prop area; install those units from
# qcom-prop instead (see plan.md). Setup: match reference/image-files.txt.
#
################################################################################

WIREOS_EXTRA_CONF_SITE = $(WIREOS_SRC)/poky/victor/meta-vicos/recipes-core/extra-conf
WIREOS_EXTRA_CONF_SITE_METHOD = local

define WIREOS_EXTRA_CONF_INSTALL_TARGET_CMDS
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/initscripts
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/usr/sbin
	$(INSTALL) -m 0755 $(WIREOS_EXTRA_CONF_SITE)/extra-conf/other/export-gpio $(TARGET_DIR)/usr/sbin/export-gpio
	$(INSTALL) -m 0755 $(WIREOS_EXTRA_CONF_SITE)/extra-conf/other/set-timezone $(TARGET_DIR)/usr/sbin/set-timezone
	# reference image has 0755 here (Yocto chmodded the copied btop.conf)
	$(INSTALL) -m 0755 $(WIREOS_EXTRA_CONF_SITE)/extra-conf/other/btop.conf $(TARGET_DIR)/etc/btop.conf
	for f in anki-audio-init ankiinit enable-wifi logd mount-data partition-links setup-persist; do \
		$(INSTALL) -D -m 0755 $(WIREOS_EXTRA_CONF_SITE)/extra-conf/initscripts/$$f $(TARGET_DIR)/etc/initscripts/$$f; \
	done
	for f in anki-audio-init.service ankiinit.service enable-wifi.service logd.service mount-data.service partition-links.service setup-persist.service; do \
		$(INSTALL) -D -m 0644 $(WIREOS_EXTRA_CONF_SITE)/extra-conf/services/$$f $(TARGET_DIR)/usr/lib/systemd/system/$$f; \
	done
	$(INSTALL) -m 0644 $(WIREOS_EXTRA_CONF_SITE)/extra-conf/rsync/rsyncd-victor.conf $(TARGET_DIR)/etc/rsyncd-victor.conf
	$(INSTALL) -D -m 0644 $(WIREOS_EXTRA_CONF_SITE)/extra-conf/rsync/rsyncd.service $(TARGET_DIR)/usr/lib/systemd/system/rsyncd.service
endef

# Units explicitly enabled in the reference image (enabled-units.txt) and in
# Yocto's do_install. ankiinit, setup-persist and rsyncd ship disabled.
define WIREOS_EXTRA_CONF_INSTALL_INIT_SYSTEMD
	$(INSTALL) -d $(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants
	$(INSTALL) -d $(TARGET_DIR)/usr/lib/systemd/system/local-fs.target.requires
	ln -sf ../anki-audio-init.service $(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants/anki-audio-init.service
	ln -sf ../logd.service $(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants/logd.service
	ln -sf ../partition-links.service $(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants/partition-links.service
	ln -sf ../enable-wifi.service $(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants/enable-wifi.service
	ln -sf ../mount-data.service $(TARGET_DIR)/usr/lib/systemd/system/local-fs.target.requires/mount-data.service
endef

$(eval $(generic-package))
