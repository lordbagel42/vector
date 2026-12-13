LIBLOG_VERSION = 1.0.0
LIBLOG_SITE = $(WIREOS_SRC)/system/core/liblog
LIBLOG_SITE_METHOD = local
LIBLOG_LICENSE = Apache-2.0
LIBLOG_LICENSE_FILES = NOTICE
LIBLOG_SUBDIR = .
LIBLOG_AUTORECONF = YES
LIBLOG_INSTALL_STAGING = YES
LIBLOG_DEPENDENCIES = host-pkgconf
LIBLOG_CONF_OPTS = --with-core-includes=$(WIREOS_SRC)/system/core/include --with-logd-logging --disable-static

define LIBLOG_INSTALL_EXTRA_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(@D)/liblog.pc $(TARGET_DIR)/usr/lib/pkgconfig/liblog.pc
	$(INSTALL) -D -m 0644 $(BR2_EXTERNAL_WIREOS_PATH)/package/android/liblog/50-log.rules $(TARGET_DIR)/etc/udev/rules.d/50-log.rules
endef
LIBLOG_POST_INSTALL_TARGET_HOOKS += LIBLOG_INSTALL_EXTRA_TARGET_CMDS

# liblog is built by Yocto with the in-tree autotools files; Buildroot runs
# autoreconf because the wire-os submodule ships no generated configure.

$(eval $(autotools-package))
