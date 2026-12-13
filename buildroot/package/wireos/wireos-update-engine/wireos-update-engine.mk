################################################################################
#
# wireos-update-engine
#
# meta-vicos/recipes-extended/update-engine: builds bootctl from
# bootctl.cpp/gpt-utils.cpp/main.cpp and installs it as
# /usr/bin/bootctl-anki (0700). Also /usr/bin/sysswitch (0755),
# /etc/initscripts/boot-successful and boot-successful.service.
# The service lives in /etc/systemd/system in the reference image (Yocto
# installed it under ${sysconfdir}/systemd/system and enabled it with a
# symlink in multi-user.target.wants pointing back at /etc/...). Keep that
# layout: Buildroot's <PKG>_INSTALL_INIT_SYSTEMD would put it in /usr/lib,
# so install it explicitly from INSTALL_TARGET_CMDS instead.
# Note the reference also has /usr/bin/bootctl (systemd's, foundation area);
# this package's binary is bootctl-anki only.
#
################################################################################

WIREOS_UPDATE_ENGINE_SITE = $(WIREOS_SRC)/poky/victor/meta-vicos/recipes-extended/update-engine/files
WIREOS_UPDATE_ENGINE_SITE_METHOD = local
WIREOS_UPDATE_ENGINE_DEPENDENCIES = liblog libcutils zlib libbsd

define WIREOS_UPDATE_ENGINE_BUILD_CMDS
	$(TARGET_CXX) $(TARGET_CXXFLAGS) $(WIREOS_UPDATE_ENGINE_SITE)/gpt-utils.cpp $(WIREOS_UPDATE_ENGINE_SITE)/bootctl.cpp $(WIREOS_UPDATE_ENGINE_SITE)/main.cpp \
		$(TARGET_LDFLAGS) -lz -llog -lbsd -o $(@D)/bootctl-anki
endef

define WIREOS_UPDATE_ENGINE_INSTALL_TARGET_CMDS
	$(INSTALL) -m 0700 $(@D)/bootctl-anki $(TARGET_DIR)/usr/bin/bootctl-anki
	$(INSTALL) -m 0755 $(WIREOS_UPDATE_ENGINE_SITE)/sysswitch $(TARGET_DIR)/usr/bin/sysswitch
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/initscripts
	$(INSTALL) -m 0755 $(WIREOS_UPDATE_ENGINE_SITE)/boot-successful.sh $(TARGET_DIR)/etc/initscripts/boot-successful
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/systemd/system/multi-user.target.wants
	$(INSTALL) -D -m 0644 $(WIREOS_UPDATE_ENGINE_SITE)/boot-successful.service $(TARGET_DIR)/etc/systemd/system/boot-successful.service
	ln -sf /etc/systemd/system/boot-successful.service $(TARGET_DIR)/etc/systemd/system/multi-user.target.wants/boot-successful.service
endef

$(eval $(generic-package))
