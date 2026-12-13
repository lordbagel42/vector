# Soft-float shim. Port of meta-qcom-prop/recipes-hal/sfpshim/sfpshim.bb.
# Also installs sfpshim-patch.sh into staging usr/share/sfpshim/; the other
# qcom-prop packages run it from their own install step (see plan conventions)
# against their target dir with the host patchelf + cross readelf toolchain.

WIREOS_SFPSHIM_SITE = $(WIREOS_SRC)/poky/victor/meta-qcom-prop/recipes-hal/sfpshim/files
WIREOS_SFPSHIM_SITE_METHOD = local

# host-patchelf 0.13 lacks --rename-dynamic-symbols (Yocto uses 0.18);
# buildroot/patches/patchelf/0001 backports it globally, so blobs here
# get real __sfp_* imports. See foundation's BR2_GLOBAL_PATCH_DIR wiring.
WIREOS_SFPSHIM_DEPENDENCIES = host-patchelf
WIREOS_SFPSHIM_INSTALL_STAGING = YES

define WIREOS_SFPSHIM_BUILD_CMDS
	$(TARGET_CC) $(TARGET_CFLAGS) -fPIC -c $(@D)/sfpshim.c -o $(@D)/sfpshim.o
	$(TARGET_CXX) $(TARGET_CXXFLAGS) -fPIC -c $(@D)/sfpshim_cxx.cpp -o $(@D)/sfpshim_cxx.o
	$(TARGET_CXX) $(TARGET_LDFLAGS) -shared -Wl,-soname,libsfpshim.so \
		-o $(@D)/libsfpshim.so $(@D)/sfpshim.o $(@D)/sfpshim_cxx.o -lm
	$(TARGET_CC) $(TARGET_CFLAGS) $(TARGET_LDFLAGS) -fPIC -shared \
		-Wl,-soname,libshimcsu.so -o $(@D)/libshimcsu.so $(@D)/shimcsu.c
endef

define WIREOS_SFPSHIM_INSTALL_STAGING_CMDS
	$(INSTALL) -d $(STAGING_DIR)/usr/lib $(STAGING_DIR)/usr/share/sfpshim
	$(INSTALL) -m 0755 $(@D)/libsfpshim.so $(@D)/libshimcsu.so $(STAGING_DIR)/usr/lib/
	$(INSTALL) -m 0644 $(@D)/rename.map $(@D)/float-syms.txt \
		$(STAGING_DIR)/usr/share/sfpshim/
	$(INSTALL) -m 0755 $(BR2_EXTERNAL_WIREOS_PATH)/package/qcom-prop/wireos-sfpshim/sfpshim-patch.sh \
		$(STAGING_DIR)/usr/share/sfpshim/
endef

define WIREOS_SFPSHIM_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/lib
	$(INSTALL) -m 0755 $(@D)/libsfpshim.so $(@D)/libshimcsu.so $(TARGET_DIR)/usr/lib/
endef

$(eval $(generic-package))
