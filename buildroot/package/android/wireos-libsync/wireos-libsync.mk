WIREOS_LIBSYNC_VERSION = 1.0.0
WIREOS_LIBSYNC_SITE = $(WIREOS_SRC)/system/core/libsync
WIREOS_LIBSYNC_SITE_METHOD = local
WIREOS_LIBSYNC_LICENSE = Apache-2.0
WIREOS_LIBSYNC_SUBDIR = .
WIREOS_LIBSYNC_AUTORECONF = YES
WIREOS_LIBSYNC_INSTALL_STAGING = YES
WIREOS_LIBSYNC_DEPENDENCIES = liblog libglib2 host-pkgconf
WIREOS_LIBSYNC_CONF_OPTS = --with-glib --disable-static
WIREOS_LIBSYNC_CPPFLAGS = -I$(@D)


define WIREOS_LIBSYNC_POST_RSYNC_HOOKS_CMDS
	cp $(BR2_EXTERNAL_WIREOS_PATH)/package/android/wireos-libsync/configure.ac $(@D)/configure.ac
	mkdir -p $(@D)/linux $(@D)/libsync/include/sync && cp $(BR2_EXTERNAL_WIREOS_PATH)/package/android/wireos-libsync/linux/*.h $(@D)/linux/ && cp $(@D)/include/sync/sync.h $(@D)/libsync/include/sync/sync.h
endef
WIREOS_LIBSYNC_POST_RSYNC_HOOKS += WIREOS_LIBSYNC_POST_RSYNC_HOOKS_CMDS

$(eval $(autotools-package))
