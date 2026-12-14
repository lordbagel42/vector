################################################################################
#
# host-mkbootimg
#
################################################################################

HOST_MKBOOTIMG_SITE = $(WIREOS_SRC)/system/core
HOST_MKBOOTIMG_SITE_METHOD = local
HOST_MKBOOTIMG_LICENSE = Apache-2.0

HOST_MKBOOTIMG_DEPENDENCIES = host-libsparse

define HOST_MKBOOTIMG_BUILD_CMDS
	$(HOSTCC) $(HOST_CPPFLAGS) $(HOST_CFLAGS) $(HOST_LDFLAGS) $(HOST_LDFLAGS) -I$(WIREOS_SRC)/system/core/include -I$(WIREOS_SRC)/system/core/mkbootimg -c $(WIREOS_SRC)/system/core/mkbootimg/mkbootimg.c -o $(@D)/mkbootimg.o
	$(HOSTCC) $(HOST_CPPFLAGS) $(HOST_CFLAGS) $(HOST_LDFLAGS) $(HOST_LDFLAGS) -I$(WIREOS_SRC)/system/core/include -c $(WIREOS_SRC)/system/core/libmincrypt/sha.c -o $(@D)/sha.o
	$(HOSTCXX) $(HOST_LDFLAGS) $(@D)/mkbootimg.o $(@D)/sha.o -o $(@D)/mkbootimg-bin
endef

define HOST_MKBOOTIMG_INSTALL_CMDS
	$(INSTALL) -D -m 0755 $(@D)/mkbootimg-bin $(HOST_DIR)/bin/mkbootimg
endef

$(eval $(host-generic-package))
