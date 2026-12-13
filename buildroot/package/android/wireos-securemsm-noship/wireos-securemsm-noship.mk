WIREOS_SECUREMSM_NOSHIP_VERSION = 1.0.0
WIREOS_SECUREMSM_NOSHIP_SITE = $(WIREOS_SRC)/prebuilt_HY11/apq8009-robot/securemsm-noship
WIREOS_SECUREMSM_NOSHIP_SITE_METHOD = local
WIREOS_SECUREMSM_NOSHIP_LICENSE = Proprietary

define WIREOS_SECUREMSM_NOSHIP_INSTALL_TARGET_CMDS
	tar -xf $(@D)/securemsm-noship-binaries.tar -C $(TARGET_DIR)/ --strip-components=0 2>/dev/null || cp -a $(@D)/usr/* $(TARGET_DIR)/usr/
	$(INSTALL) -D -m 0644 $(BR2_EXTERNAL_WIREOS_PATH)/package/android/wireos-securemsm-noship/qseecom.rules $(TARGET_DIR)/etc/udev/rules.d/qseecom.rules
endef

$(eval $(generic-package))
