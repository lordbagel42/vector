################################################################################
#
# wireos-anki-version
#
################################################################################

WIREOS_ANKI_VERSION_SITE = $(WIREOS_SRC)/anki/victor
WIREOS_ANKI_VERSION_SITE_METHOD = local
WIREOS_ANKI_VERSION_LICENSE = Anki-Inc.-Proprietary

# Dev build number. Yocto took this from poky/build/anki-build-version
# (build.sh -v <N>); there is no equivalent here yet, so default to the
# reference image's 36d and allow an override:
#   make wireos-anki-version WIREOS_ANKI_VERSION_BUILD=42
WIREOS_ANKI_VERSION_BUILD ?= 36

# Mirrors anki-version.bb for a dev build (USER_BUILD unset, OSKR unset).
define WIREOS_ANKI_VERSION_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0444 $(@D)/ANKI_VERSION $(TARGET_DIR)/etc/os-version-base
	$(INSTALL) -m 0444 $(@D)/VICTOR_COMPAT_VERSION $(TARGET_DIR)/etc/victor-compat-version
	printf '%s\n' '$(WIREOS_ANKI_VERSION_BUILD)' > $(TARGET_DIR)/etc/os-version-code.tmp
	printf '%s\n' "$$(cat $(@D)/ANKI_VERSION).$(WIREOS_ANKI_VERSION_BUILD)d" > $(TARGET_DIR)/etc/os-version.tmp
	printf 'something\n' > $(TARGET_DIR)/etc/os-version-rev.tmp
	chmod 0444 $(TARGET_DIR)/etc/os-version-code.tmp $(TARGET_DIR)/etc/os-version.tmp $(TARGET_DIR)/etc/os-version-rev.tmp
	mv $(TARGET_DIR)/etc/os-version-code.tmp $(TARGET_DIR)/etc/os-version-code
	mv $(TARGET_DIR)/etc/os-version.tmp $(TARGET_DIR)/etc/os-version
	mv $(TARGET_DIR)/etc/os-version-rev.tmp $(TARGET_DIR)/etc/os-version-rev
endef

$(eval $(generic-package))
