# ankibluetoothd prebuilt. Port of
# meta-qcom-prop/recipes-hal-ble/ankibluetoothd/ankibluetoothd_git.bb.
# The tarball ships etc/systemd/system/ankibluetoothd.service and
# etc/udev/rules.d/smd23.rules identical to the recipe copies; keep the
# recipe copies as the install source and take only usr/bin/* from the tar.
# Reference image: binaries 2904:2904 0750, service enabled from
# /etc/systemd/system/multi-user.target.wants (not preset). Ownership is
# set with _PERMISSIONS below (Buildroot running unprivileged cannot chown
# during install; the image build applies it).

WIREOS_ANKIBLUETOOTHD_SITE = $(WIREOS_SRC)/prebuilt_HY11/apq8009-robot/ankibluetoothd
WIREOS_ANKIBLUETOOTHD_SITE_METHOD = local

WIREOS_ANKIBLUETOOTHD_DEPENDENCIES = wireos-sfpshim host-patchelf

define WIREOS_ANKIBLUETOOTHD_USERS
	bluetooth 2904 bluetooth 2904 "*" - /bin/false anki,system Bluetooth user
endef
WIREOS_ANKIBLUETOOTHD_PERMISSIONS += /usr/bin/ankibluetoothd f 0750 2904 2904 - - - - -
WIREOS_ANKIBLUETOOTHD_PERMISSIONS += /usr/bin/viccubetool f 0750 2904 2904 - - - - -

define WIREOS_ANKIBLUETOOTHD_INSTALL_TARGET_CMDS
	tar --no-same-owner -xjf $(@D)/ankibluetoothd-binaries.tar -C $(TARGET_DIR) usr/bin
	$(INSTALL) -d $(TARGET_DIR)/etc/systemd/system/multi-user.target.wants
	$(INSTALL) -m 0644 $(WIREOS_SRC)/poky/victor/meta-qcom-prop/recipes-hal-ble/ankibluetoothd/ankibluetoothd/ankibluetoothd.service \
		$(TARGET_DIR)/etc/systemd/system/
	ln -sf /etc/systemd/system/ankibluetoothd.service \
		$(TARGET_DIR)/etc/systemd/system/multi-user.target.wants/ankibluetoothd.service
	$(INSTALL) -d $(TARGET_DIR)/etc/udev/rules.d
	$(INSTALL) -m 0644 $(WIREOS_SRC)/poky/victor/meta-qcom-prop/recipes-hal-ble/ankibluetoothd/ankibluetoothd/smd23.rules \
		$(TARGET_DIR)/etc/udev/rules.d/
	chmod 0750 $(TARGET_DIR)/usr/bin/ankibluetoothd $(TARGET_DIR)/usr/bin/viccubetool
	READELF=$(TARGET_READELF) PATCHELF=$(HOST_DIR)/bin/patchelf \
		$(STAGING_DIR)/usr/share/sfpshim/sfpshim-patch.sh \
		$(STAGING_DIR)/usr/share/sfpshim $(TARGET_DIR)/usr/bin $(TARGET_DIR)/usr/bin/ankibluetoothd $(TARGET_DIR)/usr/bin/viccubetool
	chmod 0750 $(TARGET_DIR)/usr/bin/ankibluetoothd $(TARGET_DIR)/usr/bin/viccubetool
endef

$(eval $(generic-package))
