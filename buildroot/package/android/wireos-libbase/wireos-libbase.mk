WIREOS_LIBBASE_VERSION = 1.0.0
WIREOS_LIBBASE_SITE = $(WIREOS_SRC)/system/core/base
WIREOS_LIBBASE_SITE_METHOD = local
WIREOS_LIBBASE_LICENSE = Apache-2.0
WIREOS_LIBBASE_SUBDIR = .
WIREOS_LIBBASE_AUTORECONF = YES
WIREOS_LIBBASE_INSTALL_STAGING = YES
WIREOS_LIBBASE_DEPENDENCIES = libcutils wireos-libselinux-android host-pkgconf
WIREOS_LIBBASE_CONF_OPTS = --with-core-sourcedir=$(WIREOS_SRC)/system/core --disable-static

$(eval $(autotools-package))
