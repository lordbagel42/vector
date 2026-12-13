################################################################################
#
# wireos-user-data-locker
#
# meta-vicos/recipes-extended/user-data-locker (anki/user-data-locker).
# Links -llog (android area); sources keymaster headers from
# security/securemsm/keymaster and hardware/qcom/keymaster and msm_ion.h
# from the foundation kernel headers. Without USE_ANDROID_LOGGING the
# local log.cpp falls back to stdout, but the Makefile still links -llog.
# Installed mode 0100, root only (reference image).
#
################################################################################

WIREOS_USER_DATA_LOCKER_SITE = $(WIREOS_SRC)/anki/user-data-locker
WIREOS_USER_DATA_LOCKER_SITE_METHOD = local
WIREOS_USER_DATA_LOCKER_DEPENDENCIES = liblog libcutils
WIREOS_USER_DATA_LOCKER_CFLAGS = $(TARGET_CFLAGS) -fno-strict-aliasing -fno-tree-vectorize \
	-I$(WIREOS_SRC)/security/securemsm/keymaster \
	-I$(WIREOS_SRC)/hardware/qcom/keymaster \
	-I$(STAGING_DIR)/usr/include

define WIREOS_USER_DATA_LOCKER_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D) CXX="$(TARGET_CXX)" CXXFLAGS="$(WIREOS_USER_DATA_LOCKER_CFLAGS)" LDFLAGS="$(TARGET_LDFLAGS)" user-data-locker
endef

define WIREOS_USER_DATA_LOCKER_INSTALL_TARGET_CMDS
	$(INSTALL) -m 0100 $(@D)/user-data-locker $(TARGET_DIR)/usr/bin/user-data-locker
endef

$(eval $(generic-package))
