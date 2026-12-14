WIREOS_BT_PROPERTY_VERSION = 1.0.0
WIREOS_BT_PROPERTY_SITE = $(WIREOS_SRC)/qcom-opensource/bt/property-ops
WIREOS_BT_PROPERTY_SITE_METHOD = local
WIREOS_BT_PROPERTY_LICENSE = Apache-2.0
WIREOS_BT_PROPERTY_SUBDIR = .
WIREOS_BT_PROPERTY_AUTORECONF = YES
WIREOS_BT_PROPERTY_DEPENDENCIES = libglib2 liblog host-pkgconf
WIREOS_BT_PROPERTY_CONF_OPTS = --with-glib --disable-static
WIREOS_BT_PROPERTY_CFLAGS = -DUSE_ANDROID_LOGGING -fno-strict-aliasing -fno-tree-vectorize
WIREOS_BT_PROPERTY_LDFLAGS = -llog
define WIREOS_BT_PROPERTY_USERS
	bluetooth 2904 bluetooth 2904 "*" - /bin/false anki,system Bluetooth user
endef

define WIREOS_BT_PROPERTY_INSTALL_EXTRA_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/start_btproperty $(TARGET_DIR)/etc/initscripts/start_btproperty
	$(INSTALL) -D -m 0644 $(BR2_EXTERNAL_WIREOS_PATH)/package/android/wireos-bt-property/btproperty.service $(TARGET_DIR)/etc/systemd/system/btproperty.service
	mkdir -p $(TARGET_DIR)/etc/systemd/system/multi-user.target.wants
	ln -sf /etc/systemd/system/btproperty.service $(TARGET_DIR)/etc/systemd/system/multi-user.target.wants/btproperty.service
endef

WIREOS_BT_PROPERTY_POST_INSTALL_TARGET_HOOKS += WIREOS_BT_PROPERTY_INSTALL_EXTRA_TARGET_CMDS

$(eval $(autotools-package))