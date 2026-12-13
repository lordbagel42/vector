# Android fork of libselinux from wire-os/external/libselinux. Buildroot's
# stock libselinux package would install the same soname; the reference
# image ships this Android build (libselinux.so.0.0.0), so the android area
# owns it and other areas must not select BR2_PACKAGE_LIBSELINUX.
WIREOS_LIBSELINUX_ANDROID_VERSION = 1.0.0
WIREOS_LIBSELINUX_ANDROID_SITE = $(WIREOS_SRC)/external/libselinux
WIREOS_LIBSELINUX_ANDROID_SITE_METHOD = local
WIREOS_LIBSELINUX_ANDROID_LICENSE = Public Domain
WIREOS_LIBSELINUX_ANDROID_SUBDIR = .
WIREOS_LIBSELINUX_ANDROID_AUTORECONF = YES
WIREOS_LIBSELINUX_ANDROID_INSTALL_STAGING = YES
WIREOS_LIBSELINUX_ANDROID_DEPENDENCIES = pcre wireos-libmincrypt host-pkgconf
WIREOS_LIBSELINUX_ANDROID_CONF_OPTS = --with-core-includes=$(WIREOS_SRC)/external/libselinux/include --with-pcre --disable-static

$(eval $(autotools-package))
