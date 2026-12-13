WIREOS_LIBUTILS_VERSION = 1.0.0
WIREOS_LIBUTILS_SITE = $(WIREOS_SRC)/system/core/libutils
WIREOS_LIBUTILS_SITE_METHOD = local
WIREOS_LIBUTILS_LICENSE = Apache-2.0
WIREOS_LIBUTILS_LICENSE_FILES = NOTICE
WIREOS_LIBUTILS_SUBDIR = .
WIREOS_LIBUTILS_AUTORECONF = YES
WIREOS_LIBUTILS_INSTALL_STAGING = YES
WIREOS_LIBUTILS_DEPENDENCIES = wireos-safe-iop host-pkgconf
WIREOS_LIBUTILS_CONF_OPTS = --with-system-core-includes=$(WIREOS_SRC)/system/core/include --with-liblog-includes=$(WIREOS_SRC)/system/core/liblog --disable-static

$(eval $(autotools-package))
