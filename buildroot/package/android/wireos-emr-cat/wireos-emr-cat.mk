WIREOS_EMR_CAT_VERSION = 1.0
WIREOS_EMR_CAT_SITE = $(WIREOS_SRC)/poky/victor/meta-vicos/recipes-extended/emr-cat/files
WIREOS_EMR_CAT_SITE_METHOD = local
WIREOS_EMR_CAT_LICENSE = Proprietary
WIREOS_EMR_CAT_PERMISSIONS = /usr/bin/emr-cat f 2755 0 6 - - - - -
define WIREOS_EMR_CAT_USERS
	bluetooth 2904 bluetooth 2904 "*" - /bin/false anki,system Bluetooth user
endef

define WIREOS_EMR_CAT_BUILD_CMDS
	$(TARGET_CC) $(TARGET_CFLAGS) $(TARGET_LDFLAGS) $(@D)/emr-cat.c -o $(@D)/emr-cat
endef

define WIREOS_EMR_CAT_INSTALL_TARGET_CMDS
	mkdir -p $(TARGET_DIR)/factory
	$(INSTALL) -D -m 0755 $(@D)/emr-cat $(TARGET_DIR)/usr/bin/emr-cat
endef

$(eval $(generic-package))
