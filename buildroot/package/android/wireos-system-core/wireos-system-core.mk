WIREOS_SYSTEM_CORE_VERSION = 1.0.0
WIREOS_SYSTEM_CORE_SITE = $(WIREOS_SRC)/system/core
WIREOS_SYSTEM_CORE_SITE_METHOD = local
WIREOS_SYSTEM_CORE_LICENSE = Apache-2.0
WIREOS_SYSTEM_CORE_LICENSE_FILES = NOTICE
WIREOS_SYSTEM_CORE_SUBDIR = .
WIREOS_SYSTEM_CORE_AUTORECONF = YES
WIREOS_SYSTEM_CORE_INSTALL_STAGING = YES
WIREOS_SYSTEM_CORE_DEPENDENCIES = openssl libglib2 wireos-libselinux-android wireos-ext4-utils libcutils wireos-libmincrypt wireos-libutils wireos-libbase wireos-libunwindandroid host-pkgconf
WIREOS_SYSTEM_CORE_CONF_OPTS = --with-host-os=linux --with-glib --with-logd-logging --disable-debuggerd --disable-libsync --with-sanitized-headers=$(STAGING_DIR)/usr/include
WIREOS_SYSTEM_CORE_CONF_ENV = CFLAGS="$(TARGET_CFLAGS) -I$(STAGING_DIR)/usr/include -I$(STAGING_DIR)/usr/include/libunwindandroid -I$(STAGING_DIR)/usr/include/libselinux -I$(STAGING_DIR)/usr/include/ext4_utils -Wno-error -Wno-implicit-function-declaration -D_GNU_SOURCE" CXXFLAGS="$(TARGET_CXXFLAGS) -I$(STAGING_DIR)/usr/include -I$(STAGING_DIR)/usr/include/libunwindandroid -I$(STAGING_DIR)/usr/include/libselinux -I$(STAGING_DIR)/usr/include/ext4_utils -Wno-error -Wno-implicit-function-declaration"
WIREOS_SYSTEM_CORE_CPPFLAGS = -I$(STAGING_DIR)/usr/include/ext4_utils -I$(STAGING_DIR)/usr/include -I$(STAGING_DIR)/usr/include/libselinux -I$(STAGING_DIR)/usr/include
WIREOS_SYSTEM_CORE_USBCOMPOSITION = 9091

define WIREOS_SYSTEM_CORE_INSTALL_EXTRA_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/adb/launch_adbd $(TARGET_DIR)/etc/launch_adbd
	$(INSTALL) -D -m 0644 /dev/null $(TARGET_DIR)/etc/adb_devid
	$(INSTALL) -D -m 0644 /dev/null $(TARGET_DIR)/etc/usb/boot_hsusb_comp
	$(INSTALL) -D -m 0644 /dev/null $(TARGET_DIR)/etc/usb/boot_hsic_comp
	echo $(WIREOS_SYSTEM_CORE_USBCOMPOSITION) > $(TARGET_DIR)/etc/usb/boot_hsusb_comp
	$(INSTALL) -D -m 0755 $(@D)/usb/usb_composition $(TARGET_DIR)/usr/sbin/usb_composition
	mkdir -p $(TARGET_DIR)/usr/sbin/usb/compositions && for f in $(@D)/usb/compositions/*; do $(INSTALL) -m 0755 $$f $(TARGET_DIR)/usr/sbin/usb/compositions/; done
	$(INSTALL) -D -m 0755 $(@D)/usb/target $(TARGET_DIR)/usr/sbin/usb/target
	$(INSTALL) -D -m 0755 $(@D)/usb/debuger/debugFiles $(TARGET_DIR)/usr/sbin/usb/debuger/debugFiles
	$(INSTALL) -D -m 0755 $(@D)/usb/debuger/help $(TARGET_DIR)/usr/sbin/usb/debuger/help
	[ -f $(@D)/usb/usb_debug ] && $(INSTALL) -D -m 0755 $(@D)/usb/usb_debug $(TARGET_DIR)/usr/sbin/usb_debug || true
	$(INSTALL) -D -m 0644 /dev/null $(TARGET_DIR)/etc/build.prop
	$(INSTALL) -D -m 0750 $(@D)/adb/start_adbd $(TARGET_DIR)/etc/initscripts/adbd
	$(INSTALL) -D -m 0755 $(@D)/usb/start_usb $(TARGET_DIR)/etc/initscripts/usb
	$(INSTALL) -D -m 0750 $(@D)/rootdir/etc/init.qcom.post_boot.sh $(TARGET_DIR)/etc/initscripts/init_post_boot
	$(INSTALL) -D -m 0750 $(@D)/logd/start_logd $(TARGET_DIR)/etc/initscripts/logd
endef

define WIREOS_SYSTEM_CORE_POST_INSTALL_EXTRA_CMDS
	mkdir -p $(TARGET_DIR)/usr/sbin
	for f in adbd logd leprop-service; do if [ -f $(TARGET_DIR)/sbin/$$f ]; then mv $(TARGET_DIR)/sbin/$$f $(TARGET_DIR)/usr/sbin/$$f; fi; done
	ln -sf /usr/sbin/adbd $(TARGET_DIR)/sbin/adbd
	ln -sf /usr/sbin/logd $(TARGET_DIR)/sbin/logd
	ln -sf /usr/sbin/leprop-service $(TARGET_DIR)/sbin/leprop-service
endef

WIREOS_SYSTEM_CORE_POST_INSTALL_TARGET_HOOKS += WIREOS_SYSTEM_CORE_INSTALL_EXTRA_TARGET_CMDS WIREOS_SYSTEM_CORE_POST_INSTALL_EXTRA_CMDS



define WIREOS_SYSTEM_CORE_INSTALL_INIT_SYSTEMD
	$(INSTALL) -D -m 0644 $(@D)/adb/adbd.service $(TARGET_DIR)/usr/lib/systemd/system/adbd.service
	$(INSTALL) -D -m 0644 $(@D)/usb/usb.service $(TARGET_DIR)/usr/lib/systemd/system/usb.service
	$(INSTALL) -D -m 0644 $(@D)/rootdir/etc/init_post_boot.service $(TARGET_DIR)/usr/lib/systemd/system/init_post_boot.service
	$(INSTALL) -D -m 0644 $(@D)/leproperties/leprop.service $(TARGET_DIR)/usr/lib/systemd/system/leprop.service
	$(INSTALL) -D -m 0644 $(@D)/logd/logd.service $(TARGET_DIR)/usr/lib/systemd/system/logd.service
	mkdir -p $(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants $(TARGET_DIR)/usr/lib/systemd/system/ffbm.target.wants $(TARGET_DIR)/usr/lib/systemd/system/sysinit.target.wants
	ln -sf /usr/lib/systemd/system/adbd.service $(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants/adbd.service
	ln -sf /usr/lib/systemd/system/adbd.service $(TARGET_DIR)/usr/lib/systemd/system/ffbm.target.wants/adbd.service
	ln -sf /usr/lib/systemd/system/usb.service $(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants/usb.service
	ln -sf /usr/lib/systemd/system/usb.service $(TARGET_DIR)/usr/lib/systemd/system/ffbm.target.wants/usb.service
	ln -sf /usr/lib/systemd/system/init_post_boot.service $(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants/init_post_boot.service
	ln -sf /usr/lib/systemd/system/init_post_boot.service $(TARGET_DIR)/usr/lib/systemd/system/ffbm.target.wants/init_post_boot.service
	ln -sf /usr/lib/systemd/system/leprop.service $(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants/leprop.service
	ln -sf /usr/lib/systemd/system/leprop.service $(TARGET_DIR)/usr/lib/systemd/system/ffbm.target.wants/leprop.service
	ln -sf /usr/lib/systemd/system/logd.service $(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants/logd.service
endef

$(eval $(autotools-package))