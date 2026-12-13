# securemsm-noship prebuilts. Reference image ships only libQseeComApi
# (soft-float, sfpshim-patched) and liblmclient, plus the qseecom udev rule.
# Port of meta-qcom-prop/recipes-hal/securemsm-noship/securemsm-noship.bb.

WIREOS_SECUREMSM_NOSHIP_VERSION = 1.0.0
WIREOS_SECUREMSM_NOSHIP_SITE = $(WIREOS_SRC)/prebuilt_HY11/apq8009-robot/securemsm-noship
WIREOS_SECUREMSM_NOSHIP_SITE_METHOD = local
WIREOS_SECUREMSM_NOSHIP_LICENSE = Proprietary
WIREOS_SECUREMSM_NOSHIP_DEPENDENCIES = wireos-sfpshim host-patchelf

define WIREOS_SECUREMSM_NOSHIP_INSTALL_TARGET_CMDS
	mkdir -p $(TARGET_DIR)/usr/lib
	$(INSTALL) -m 0755 $(@D)/usr/lib/libQseeComApi.so.1.0.0 $(TARGET_DIR)/usr/lib/
	ln -sf libQseeComApi.so.1.0.0 $(TARGET_DIR)/usr/lib/libQseeComApi.so.1
	ln -sf libQseeComApi.so.1.0.0 $(TARGET_DIR)/usr/lib/libQseeComApi.so
	$(INSTALL) -m 0755 $(@D)/usr/lib/liblmclient.so $(TARGET_DIR)/usr/lib/
	READELF=$(TARGET_READELF) PATCHELF=$(HOST_DIR)/bin/patchelf \
		$(STAGING_DIR)/usr/share/sfpshim/sfpshim-patch.sh \
		$(STAGING_DIR)/usr/share/sfpshim $(TARGET_DIR)/usr/lib
	$(INSTALL) -D -m 0644 $(BR2_EXTERNAL_WIREOS_PATH)/package/android/wireos-securemsm-noship/qseecom.rules $(TARGET_DIR)/etc/udev/rules.d/qseecom.rules
endef

$(eval $(generic-package))
