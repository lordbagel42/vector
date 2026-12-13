################################################################################
#
# wireos-wlan-prima -- Qualcomm Prima wlan.ko (out-of-tree kernel module)
#
################################################################################
# Built the way wlan-opensource_git.bb builds it: the Prima Makefile
# invokes the kernel build with CONFIG_PRONTO_WLAN=m, KERNEL_BUILD=0 and
# WLAN_DIR pointing at the Prima tree. The kernel tree is the foundation
# linux package's prepared build dir (LINUX_BUILDDIR, from the local
# wire-os/kernel/msm-4.9 tree once foundation sets
# LINUX_OVERRIDE_SRCDIR); the module lands in
# /lib/modules/<kernel>/extra/wlan.ko, matching the reference image.
# No EXTRA_CFLAGS: Prima's Makefile expands $(EXTRA_CFLAGS) on its
# own make command line, so any flag there is parsed as make options.
# Strip wlan.ko at install instead to keep it near the reference
# 4.9M instead of ~52M with debug_info.
# PWD must be $(@D): Prima's Makefile sets WLAN_ROOT=$(PWD) with :=
# (command-line WLAN_ROOT loses to it), and under Buildroot PWD
# inherited from the environment is the repo root, sending every
# -I at the wrong tree. KCFLAGS=-DWLAN_OPEN_SOURCE selects the
# post-3.19 headers (#include <linux/pm_wakeup.h> instead of the
# removed <linux/wakelock.h>); the Yocto build got that define
# from "opensource" appearing in the source path. KERNEL_BUILD
# stays 0: =1 drops the TDLS/LFR feature defines this tree needs.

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
	KCFLAGS=-DWLAN_OPEN_SOURCE \
	KERNEL_SOURCE=$(WIREOS_WLAN_PRIMA_KERNEL_BUILD_DIR) \
	KDIR=$(WIREOS_WLAN_PRIMA_KERNEL_BUILD_DIR) \
	WLAN_DIR=$(@D) \
	MODPATH=$(TARGET_DIR)/lib/modules/wlan/prima

define WIREOS_WLAN_PRIMA_BUILD_CMDS
	(cd $(@D) && PWD=$(@D) $(TARGET_MAKE_ENV) $(MAKE) -C $(@D) \
		$(WIREOS_WLAN_PRIMA_MAKE_OPTS) ARCH=$(KERNEL_ARCH) \
		CC="$(TARGET_CC)" CROSS_COMPILE="$(TARGET_CROSS)")
endef

# The modules dir is named by the kernel release
# (4.9.277-wrynose); LINUX_VERSION is "custom" under the override
# and KERNEL_VERSION is empty outside the linux package. Strip
# with the cross stripper directly ($(STRIP) may be empty).
WIREOS_WLAN_PRIMA_MODULES_DIR = $(TARGET_DIR)/lib/modules/$(shell cat $(LINUX_DIR)/include/config/kernel.release)/extra

define WIREOS_WLAN_PRIMA_INSTALL_TARGET_CMDS
	$(INSTALL) -d -m 0755 $(WIREOS_WLAN_PRIMA_MODULES_DIR)
	$(INSTALL) -m 0644 $(@D)/wlan.ko \
		$(WIREOS_WLAN_PRIMA_MODULES_DIR)/wlan.ko
	$(TARGET_CROSS)strip $(WIREOS_WLAN_PRIMA_MODULES_DIR)/wlan.ko || true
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
