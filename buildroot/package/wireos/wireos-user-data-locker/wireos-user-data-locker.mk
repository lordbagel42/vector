################################################################################
#
# wireos-user-data-locker
#
# meta-vicos/recipes-extended/user-data-locker (anki/user-data-locker).
# Links -llog (android area); sources keymaster headers from
# security/securemsm/keymaster and hardware/qcom/keymaster. msm_ion.h
# comes from the foundation kernel's uapi headers (it is not in the
# installed 4.9 staging headers), and utils/Log.h from system/core/include
# (android liblog staging ships log/ and cutils/ only; Yocto's liblog
# shipped the full include tree). Installed mode 0100, root only.
#
################################################################################

WIREOS_USER_DATA_LOCKER_SITE = $(WIREOS_SRC)/anki/user-data-locker
WIREOS_USER_DATA_LOCKER_SITE_METHOD = local
WIREOS_USER_DATA_LOCKER_DEPENDENCIES = liblog libcutils
WIREOS_USER_DATA_LOCKER_CFLAGS = $(TARGET_CFLAGS) -fno-strict-aliasing -fno-tree-vectorize \
	-I$(WIREOS_SRC)/security/securemsm/keymaster \
	-I$(WIREOS_SRC)/hardware/qcom/keymaster \
	-I$(WIREOS_SRC)/kernel/msm-4.9/include/uapi \
	-I$(WIREOS_SRC)/kernel/msm-4.9/include \
	-I$(WIREOS_SRC)/system/core/include \
	-I$(STAGING_DIR)/usr/include

define WIREOS_USER_DATA_LOCKER_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D) CXX="$(TARGET_CXX)" CXXFLAGS="$(WIREOS_USER_DATA_LOCKER_CFLAGS)" LDFLAGS="$(TARGET_LDFLAGS)" user-data-locker
endef

define WIREOS_USER_DATA_LOCKER_INSTALL_TARGET_CMDS
	$(INSTALL) -m 0100 $(@D)/user-data-locker $(TARGET_DIR)/usr/bin/user-data-locker
endef

$(eval $(generic-package))
