LIBCUTILS_VERSION = 1.0.0
LIBCUTILS_SITE = $(WIREOS_SRC)/system/core/libcutils
LIBCUTILS_SITE_METHOD = local
LIBCUTILS_LICENSE = Apache-2.0
LIBCUTILS_LICENSE_FILES = NOTICE
LIBCUTILS_SUBDIR = .
LIBCUTILS_AUTORECONF = YES
LIBCUTILS_INSTALL_STAGING = YES
LIBCUTILS_DEPENDENCIES = liblog host-pkgconf
LIBCUTILS_CONF_OPTS = --with-core-includes=$(WIREOS_SRC)/system/core/include --with-host-os=linux --disable-static LE_PROPERTIES_ENABLED=true
LIBCUTILS_CFLAGS = -O2 -fPIC -Wno-error
LIBCUTILS_LDFLAGS = -Wl,-z,noexecstack

$(eval $(autotools-package))
