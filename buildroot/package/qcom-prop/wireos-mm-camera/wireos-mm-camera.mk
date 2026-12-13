# mm-camera prebuilts + camera services. Port of
# meta-qcom-prop/recipes-hal-camera/mm-camera/mm-camera.bb (qprebuilt+sfpshim).
# The tarball's libshimcsu.so matches the shim's; keep the shim's copy
# (mm-anki-camera-wrapper preloads /usr/lib/libshimcsu.so). Delete the
# tarball copy with the staging one (sfpshim installs libs to staging),
# drop .la. Order-independent.
# Units come from meta-vicos extra-conf in Yocto; here mm-camera owns them
# (see reference: /usr/lib/systemd/system/mm-*.service, enabled in
# multi-user.target.wants) so wireos/extra-conf does not duplicate them.

WIREOS_MM_CAMERA_SITE = $(WIREOS_SRC)/prebuilt_HY11/apq8009-robot/mm-camera
WIREOS_MM_CAMERA_SITE_METHOD = local

WIREOS_MM_CAMERA_DEPENDENCIES = wireos-sfpshim host-patchelf

define WIREOS_MM_CAMERA_INSTALL_TARGET_CMDS
	tar --no-same-owner -xjf $(@D)/mm-camera-binaries.tar -C $(TARGET_DIR)
	rm -f $(TARGET_DIR)/usr/lib/*.la
	$(INSTALL) -m 0755 $(STAGING_DIR)/usr/lib/libshimcsu.so $(TARGET_DIR)/usr/lib/libshimcsu.so
	READELF=$(TARGET_READELF) PATCHELF=$(HOST_DIR)/bin/patchelf \
		$(STAGING_DIR)/usr/share/sfpshim/sfpshim-patch.sh \
		$(STAGING_DIR)/usr/share/sfpshim $(TARGET_DIR)/usr/lib \
		$(TARGET_DIR)/usr/lib/libmm*.so $(TARGET_DIR)/usr/lib/libchromatix_*.so \
		$(TARGET_DIR)/usr/lib/libC2D2.so $(TARGET_DIR)/usr/lib/libc2d30-*.so \
		$(TARGET_DIR)/usr/lib/libgsl.so $(TARGET_DIR)/usr/lib/liboemcamera.so \
		$(TARGET_DIR)/usr/lib/libqomx_*.so $(TARGET_DIR)/usr/lib/libsync.so.0
	READELF=$(TARGET_READELF) PATCHELF=$(HOST_DIR)/bin/patchelf \
		$(STAGING_DIR)/usr/share/sfpshim/sfpshim-patch.sh \
		$(STAGING_DIR)/usr/share/sfpshim $(TARGET_DIR)/usr/bin \
		$(TARGET_DIR)/usr/bin/mm-qcamera-daemon $(TARGET_DIR)/usr/bin/mm-anki-camera
endef


define WIREOS_MM_CAMERA_INSTALL_INIT_SYSTEMD
	$(INSTALL) -d $(TARGET_DIR)/usr/lib/systemd/system
	$(INSTALL) -m 0644 $(WIREOS_MM_CAMERA_PKGDIR)/files/mm-qcamera-daemon.service \
		$(TARGET_DIR)/usr/lib/systemd/system/
	$(INSTALL) -m 0644 $(WIREOS_MM_CAMERA_PKGDIR)/files/mm-anki-camera.service \
		$(TARGET_DIR)/usr/lib/systemd/system/
	$(INSTALL) -d $(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants
	ln -sf /usr/lib/systemd/system/mm-qcamera-daemon.service \
		$(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants/
	ln -sf /usr/lib/systemd/system/mm-anki-camera.service \
		$(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants/
endef

$(eval $(generic-package))
