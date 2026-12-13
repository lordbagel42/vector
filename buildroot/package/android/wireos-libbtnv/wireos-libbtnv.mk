WIREOS_LIBBTNV_VERSION = 1.0.0
WIREOS_LIBBTNV_SITE = $(WIREOS_SRC)/vendor/qcom/proprietary/bt/hci_qcomm_init
WIREOS_LIBBTNV_SITE_METHOD = local
WIREOS_LIBBTNV_LICENSE = Apache-2.0
WIREOS_LIBBTNV_SUBDIR = .
WIREOS_LIBBTNV_AUTORECONF = YES
WIREOS_LIBBTNV_INSTALL_STAGING = YES
WIREOS_LIBBTNV_DEPENDENCIES = liblog libcutils host-pkgconf
WIREOS_LIBBTNV_CONF_ENV = CFLAGS="$(TARGET_CFLAGS) -I$(STAGING_DIR)/usr/include -I$(WIREOS_SRC)/android_compat/common/inc" CPPFLAGS="-I$(STAGING_DIR)/usr/include -I$(WIREOS_SRC)/android_compat/common/inc"
WIREOS_LIBBTNV_CONF_OPTS = --with-lib-path=$(STAGING_DIR)/usr/lib --enable-target=apq8009 --enable-static=no --with-sysroot=$(STAGING_DIR) --enable-rome=robot-rome --with-glib

# The upstream Makefile.am in this directory also builds hci_qcomm_init and
# btnvtool (the latter needs qmi). Build only libbtnv here; hci_qcomm_init
# is wireos-hci-qcomm-init (qcom-prop area) staged from libbtnv.

WIREOS_LIBBTNV_MAKE_OPTS = libbtnv.la
define WIREOS_LIBBTNV_INSTALL_STAGING_CMDS
	mkdir -p $(STAGING_DIR)/usr/lib && cp -a $(@D)/.libs/libbtnv.so* $(STAGING_DIR)/usr/lib/
endef
define WIREOS_LIBBTNV_INSTALL_TARGET_CMDS
	mkdir -p $(TARGET_DIR)/usr/lib && cp -a $(@D)/.libs/libbtnv.so* $(TARGET_DIR)/usr/lib/
endef


define WIREOS_LIBBTNV_INSTALL_STAGING_LA_CMDS
	cp -a $(@D)/.libs/libbtnv.la $(STAGING_DIR)/usr/lib/libbtnv.la
endef
WIREOS_LIBBTNV_POST_INSTALL_STAGING_HOOKS += WIREOS_LIBBTNV_INSTALL_STAGING_LA_CMDS

$(eval $(autotools-package))
