################################################################################
#
# wireos-anki-version
#
# meta-anki/recipes/anki-robot/anki-version.bb: /etc/os-version* and
# /etc/victor-compat-version for dev builds ("3.0.2.<N>d").
# The image survey gives sizes/modes, not contents. Reference sizes are
# os-version 10, os-version-base 6, os-version-code 3, os-version-rev 10
# (0644; the rest 0444), victor-compat-version 4. Base "3.0.2\n" is 6 and
# compat "210\n" is 4. A 3-byte code means "36\n", so os-version is
# "3.0.2.36d\n" (10) for the surveyed 3.0.2.36d dev image, and rev is
# "something\n" (10), matching the Yocto recipe's fallback revision.
#
################################################################################

WIREOS_ANKI_VERSION_SITE = $(WIREOS_SRC)
WIREOS_ANKI_VERSION_SITE_METHOD = local
# Dev build number. Yocto reads poky/build/anki-build-version; Buildroot has
# no equivalent yet, so pin the surveyed dev image's number here.
WIREOS_ANKI_VERSION_BUILD_NUMBER = 36

define WIREOS_ANKI_VERSION_INSTALL_TARGET_CMDS
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc
	$(INSTALL) -m 0444 $(WIREOS_ANKI_VERSION_SITE)/ANKI_VERSION $(TARGET_DIR)/etc/os-version-base
	printf '%s\n' '$(WIREOS_ANKI_VERSION_BUILD_NUMBER)' > $(TARGET_DIR)/etc/os-version-code
	chmod 0444 $(TARGET_DIR)/etc/os-version-code
	printf '%s\n' 'something' > $(TARGET_DIR)/etc/os-version-rev
	chmod 0644 $(TARGET_DIR)/etc/os-version-rev
	printf '%s.%sd\n' "$$(cat $(WIREOS_ANKI_VERSION_SITE)/ANKI_VERSION)" '$(WIREOS_ANKI_VERSION_BUILD_NUMBER)' > $(TARGET_DIR)/etc/os-version
	chmod 0444 $(TARGET_DIR)/etc/os-version
	$(INSTALL) -m 0444 $(WIREOS_ANKI_VERSION_SITE)/VICTOR_COMPAT_VERSION $(TARGET_DIR)/etc/victor-compat-version
endef

$(eval $(generic-package))
