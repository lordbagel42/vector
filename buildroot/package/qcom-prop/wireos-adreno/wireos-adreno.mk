# Adreno/OpenCL prebuilts. Port of meta-qcom-prop/recipes-hal-gpu/adreno/adreno.bb
# (qprebuilt + sfpshim): install the HY11 tarball, then sfpshim-patch it.
# Reference image: /usr/lib/libCB.so, libOpenCL.so, libllvm-qcom.so (sizes grow
# after patching), /usr/lib/firmware/a300_*.fw. No .la files in the image.

WIREOS_ADRENO_SITE = $(WIREOS_SRC)/prebuilt_HY11/apq8009-robot/adreno
WIREOS_ADRENO_SITE_METHOD = local

WIREOS_ADRENO_DEPENDENCIES = wireos-sfpshim host-patchelf

define WIREOS_ADRENO_INSTALL_TARGET_CMDS
	tar --no-same-owner -xjf $(@D)/adreno-binaries.tar -C $(TARGET_DIR)
	rm -f $(TARGET_DIR)/usr/lib/*.la
	READELF=$(TARGET_READELF) PATCHELF=$(HOST_DIR)/bin/patchelf \
		$(STAGING_DIR)/usr/share/sfpshim/sfpshim-patch.sh \
		$(STAGING_DIR)/usr/share/sfpshim $(TARGET_DIR)/usr/lib $(TARGET_DIR)/usr/lib/libCB.so $(TARGET_DIR)/usr/lib/libOpenCL.so $(TARGET_DIR)/usr/lib/libllvm-qcom.so
endef

$(eval $(generic-package))
