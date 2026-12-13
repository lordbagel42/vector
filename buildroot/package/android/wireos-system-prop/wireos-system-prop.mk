WIREOS_SYSTEM_PROP_VERSION = 1.0
WIREOS_SYSTEM_PROP_SITE = $(WIREOS_SRC)/poky/victor/meta-qcom/recipes-bsp/system-prop/files/apq8009
WIREOS_SYSTEM_PROP_SITE_METHOD = local
WIREOS_SYSTEM_PROP_LICENSE = BSD-3-Clause

define WIREOS_SYSTEM_PROP_BUILD_CMDS
	grep -v '^#' $(@D)/system.prop | grep -v '^$$' > $(@D)/build.prop || true
endef

define WIREOS_SYSTEM_PROP_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(@D)/build.prop $(TARGET_DIR)/build.prop
endef

$(eval $(generic-package))
