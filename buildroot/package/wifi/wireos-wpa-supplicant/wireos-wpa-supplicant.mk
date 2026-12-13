################################################################################
#
# wireos-wpa-supplicant -- wpa_supplicant 2.6 (pinned, see Yocto recipe)
#
################################################################################

WIREOS_WPA_SUPPLICANT_VERSION = 2.6
WIREOS_WPA_SUPPLICANT_SITE = http://w1.fi/releases
WIREOS_WPA_SUPPLICANT_SOURCE = wpa_supplicant-$(WIREOS_WPA_SUPPLICANT_VERSION).tar.gz
WIREOS_WPA_SUPPLICANT_LICENSE = BSD-3-Clause
WIREOS_WPA_SUPPLICANT_LICENSE_FILES = COPYING
WIREOS_WPA_SUPPLICANT_DEPENDENCIES = dbus libnl openssl

WIREOS_WPA_SUPPLICANT_SUBDIR = wpa_supplicant-$(WIREOS_WPA_SUPPLICANT_VERSION)

define WIREOS_WPA_SUPPLICANT_CONFIGURE_CMDS
	$(INSTALL) -m 0644 $(WIREOS_WPA_SUPPLICANT_PKGDIR)/defconfig \
		$(@D)/wpa_supplicant/.config
	sed -i 's/%ssl%/openssl/' $(@D)/wpa_supplicant/.config
	echo 'CFLAGS += "-I$(STAGING_DIR)/usr/include/libnl3"' >> $(@D)/wpa_supplicant/.config
	echo 'DRV_CFLAGS += "-I$(STAGING_DIR)/usr/include/libnl3"' >> $(@D)/wpa_supplicant/.config
endef

define WIREOS_WPA_SUPPLICANT_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D)/wpa_supplicant \
		CC="$(TARGET_CC)" \
		BINDIR=/usr/sbin \
		LIBDIR=/usr/lib \
		EXTRA_CFLAGS="$(TARGET_CFLAGS)"
endef

define WIREOS_WPA_SUPPLICANT_INSTALL_TARGET_CMDS
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/usr/sbin
	$(INSTALL) -m 0755 $(@D)/wpa_supplicant/wpa_supplicant $(TARGET_DIR)/usr/sbin/wpa_supplicant
	$(INSTALL) -m 0755 $(@D)/wpa_supplicant/wpa_cli $(TARGET_DIR)/usr/sbin/wpa_cli
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/usr/bin
	$(INSTALL) -m 0755 $(@D)/wpa_supplicant/wpa_passphrase $(TARGET_DIR)/usr/bin/wpa_passphrase

	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc
	$(INSTALL) -m 0600 $(WIREOS_WPA_SUPPLICANT_PKGDIR)/wpa_supplicant.conf-sane \
		$(TARGET_DIR)/etc/wpa_supplicant.conf

	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/network/if-pre-up.d
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/network/if-post-down.d
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/network/if-down.d
	$(INSTALL) -m 0755 $(WIREOS_WPA_SUPPLICANT_PKGDIR)/wpa-supplicant.sh \
		$(TARGET_DIR)/etc/network/if-pre-up.d/wpa-supplicant
	ln -sf ../if-pre-up.d/wpa-supplicant \
		$(TARGET_DIR)/etc/network/if-post-down.d/wpa-supplicant

	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/dbus-1/system.d
	$(INSTALL) -m 0644 $(@D)/wpa_supplicant/dbus/dbus-wpa_supplicant.conf \
		$(TARGET_DIR)/etc/dbus-1/system.d/dbus-wpa_supplicant.conf
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/usr/share/dbus-1/system-services
	$(INSTALL) -m 0644 $(@D)/wpa_supplicant/dbus/*.service \
		$(TARGET_DIR)/usr/share/dbus-1/system-services/

	$(INSTALL) -d -m 0755 $(TARGET_DIR)/usr/lib/systemd/system
	$(INSTALL) -m 0644 $(@D)/wpa_supplicant/systemd/*.service \
		$(TARGET_DIR)/usr/lib/systemd/system/

	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/default/volatiles
	$(INSTALL) -m 0644 $(WIREOS_WPA_SUPPLICANT_PKGDIR)/99_wpa_supplicant \
		$(TARGET_DIR)/etc/default/volatiles/99_wpa_supplicant
endef

$(eval $(generic-package))
