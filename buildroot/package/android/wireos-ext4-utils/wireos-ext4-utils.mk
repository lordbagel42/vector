WIREOS_EXT4_UTILS_VERSION = 1.0.0
WIREOS_EXT4_UTILS_SITE = $(WIREOS_SRC)/system/extras/ext4_utils
WIREOS_EXT4_UTILS_SITE_METHOD = local
WIREOS_EXT4_UTILS_LICENSE = Apache-2.0
WIREOS_EXT4_UTILS_SUBDIR = .
WIREOS_EXT4_UTILS_AUTORECONF = YES
WIREOS_EXT4_UTILS_INSTALL_STAGING = YES
WIREOS_EXT4_UTILS_DEPENDENCIES = wireos-libselinux-android wireos-libsparse libcutils host-pkgconf
WIREOS_EXT4_UTILS_CONF_ENV = CFLAGS="$(TARGET_CFLAGS) -I$(STAGING_DIR)/usr/include -I$(STAGING_DIR)/usr/include/libselinux" CPPFLAGS="-I$(STAGING_DIR)/usr/include -I$(STAGING_DIR)/usr/include/libselinux"
WIREOS_EXT4_UTILS_CPPFLAGS = -I$(STAGING_DIR)/usr/include
WIREOS_EXT4_UTILS_CONF_OPTS = --with-core-includes=$(WIREOS_SRC)/system/core/include --disable-static
WIREOS_EXT4_UTILS_CPPFLAGS = -I$(STAGING_DIR)/usr/include -I$(STAGING_DIR)/usr/include -I$(STAGING_DIR)/usr/include/libselinux -I$(STAGING_DIR)/usr/include/cutils

$(eval $(autotools-package))
