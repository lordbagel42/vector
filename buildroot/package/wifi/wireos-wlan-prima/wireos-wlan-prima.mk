################################################################################
#
# wireos-wlan-prima -- Qualcomm Prima wlan.ko (out-of-tree kernel module)
#
################################################################################
# Built the way wlan-opensource_git.bb builds it: the Prima Makefile
# invokes the kernel build with CONFIG_PRONTO_WLAN=m, KERNEL_BUILD=0 and
# WLAN_DIR pointing at the Prima tree. The kernel tree is the foundation
# linux-msm package's prepared build dir (BR2_PACKAGE_WIREOS_LINUX); the
# module lands in /lib/modules/<kernel>/extra/wlan.ko, matching the
# reference image.

WIREOS_WLAN_PRIMA_VERSION = 1
WIREOS_WLAN_PRIMA_SITE = $(WIREOS_SRC)/qcom-opensource/wlan/prima
WIREOS_WLAN_PRIMA_SITE_METHOD = local
WIREOS_WLAN_PRIMA_LICENSE = BSD-3-Clause
WIREOS_WLAN_PRIMA_LICENSE_FILES = $(WIREOS_SRC)/poky/openembedded-core/meta/files/common-licenses/BSD-3-Clause

# Foundation kernel: the linux-msm virtual package over Buildroot's
# linux package. LINUX_BUILDDIR is the prepared kernel build dir.
WIREOS_WLAN_PRIMA_KERNEL_BUILD_DIR = $(LINUX_BUILDDIR)
WIREOS_WLAN_PRIMA_DEPENDENCIES = linux

WIREOS_WLAN_PRIMA_MAKE_OPTS = \
	CONFIG_PRONTO_WLAN=m \
	KERNEL_BUILD=0 \
	KERNEL_SOURCE=$(WIREOS_WLAN_PRIMA_KERNEL_BUILD_DIR) \
	KDIR=$(WIREOS_WLAN_PRIMA_KERNEL_BUILD_DIR) \
	WLAN_DIR=$(call qstrip,$(WIREOS_WLAN_PRIMA_SITE)) \
	MODPATH=$(TARGET_DIR)/lib/modules/wlan/prima

define WIREOS_WLAN_PRIMA_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D) \
		$(WIREOS_WLAN_PRIMA_MAKE_OPTS) ARCH=$(KERNEL_ARCH) \
		CC="$(TARGET_CC)" CROSS_COMPILE="$(TARGET_CROSS)"
endef

define WIREOS_WLAN_PRIMA_INSTALL_TARGET_CMDS
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/lib/modules/$(KERNEL_VERSION)/extra
	$(INSTALL) -m 0644 $(@D)/wlan.ko \
		$(TARGET_DIR)/lib/modules/$(KERNEL_VERSION)/extra/wlan.ko
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/usr/include/prima
	$(INSTALL) -m 0644 $(@D)/CORE/SVC/external/wlan_nlink_common.h \
		$(TARGET_DIR)/usr/include/prima/wlan_nlink_common.h

	# /etc/init.d/wlan from wlan-conf (mdm-init wlan_apq8009_robot).
	# Nothing in the image insmods wlan.ko, so this legacy script is
	# installed for parity (reference /etc/init.d/wlan, 4470 bytes)
	# but not wired to a unit.
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/init.d
	$(INSTALL) -m 0755 $(WIREOS_SRC)/mdm-init/wlan_apq8009_robot/wlan \
		$(TARGET_DIR)/etc/init.d/wlan
endef

$(eval $(generic-package))
