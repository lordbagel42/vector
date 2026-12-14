WIREOS_LIBBT_VENDOR_VERSION = 1.0.0
WIREOS_LIBBT_VENDOR_SITE = $(WIREOS_SRC)/hardware/qcom/bt/libbt-vendor
WIREOS_LIBBT_VENDOR_SITE_METHOD = local
WIREOS_LIBBT_VENDOR_LICENSE = Apache-2.0
WIREOS_LIBBT_VENDOR_SUBDIR = .
WIREOS_LIBBT_VENDOR_AUTORECONF = YES
WIREOS_LIBBT_VENDOR_INSTALL_STAGING = YES
WIREOS_LIBBT_VENDOR_DEPENDENCIES = libglib2 libcutils wireos-system-core wireos-libbtnv host-pkgconf
WIREOS_LIBBT_VENDOR_CONF_ENV = CFLAGS="$(TARGET_CFLAGS) -Wno-error -Wno-return-mismatch -Wno-error=return-mismatch -Wno-implicit-function-declaration -Wno-implicit-int -Wno-incompatible-pointer-types -I$(WIREOS_SRC)/vendor/qcom/opensource/bluetooth/hal/include -I$(WIREOS_SRC)/system/bt/hci/include -I$(WIREOS_SRC)/vendor/qcom/proprietary/bt/hci_qcomm_init" CPPFLAGS="-I$(WIREOS_SRC)/vendor/qcom/opensource/bluetooth/hal/include -I$(WIREOS_SRC)/system/bt/hci/include -I$(WIREOS_SRC)/vendor/qcom/proprietary/bt/hci_qcomm_init"
WIREOS_LIBBT_VENDOR_CONF_OPTS = --with-common-includes=$(WIREOS_SRC)/vendor/qcom/opensource/bluetooth/hal/include --with-lib-path=$(STAGING_DIR)/usr/lib --enable-target=apq8009 --enable-static=no --with-sysroot=$(STAGING_DIR) --enable-rome=robot-rome --with-glib
WIREOS_LIBBT_VENDOR_CFLAGS = -DUSE_ANDROID_LOGGING -Wno-implicit-function-declaration -Wno-return-mismatch -fno-strict-aliasing -fno-tree-vectorize
WIREOS_LIBBT_VENDOR_LDFLAGS = -llog
define WIREOS_LIBBT_VENDOR_USERS
	bluetooth 2904 bluetooth 2904 "*" - /bin/false anki,system Bluetooth user
endef

define WIREOS_LIBBT_VENDOR_INSTALL_EXTRA_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/init.msm.bt.sh $(TARGET_DIR)/misc/bluetooth/init.msm.bt.sh
endef
WIREOS_LIBBT_VENDOR_PERMISSIONS = /misc/bluetooth d 750 2904 2904 - - - - -

WIREOS_LIBBT_VENDOR_POST_INSTALL_TARGET_HOOKS += WIREOS_LIBBT_VENDOR_INSTALL_EXTRA_TARGET_CMDS

$(eval $(autotools-package))