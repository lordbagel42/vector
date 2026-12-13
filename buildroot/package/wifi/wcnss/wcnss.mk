################################################################################
#
# wcnss
#
################################################################################

WCNSS_VERSION = 1
WCNSS_SITE = $(WIREOS_SRC)/poky/victor/meta-qcom/recipes/wlan
WCNSS_SITE_METHOD = local
WCNSS_LICENSE = ISC
WCNSS_LICENSE_FILES = $(WIREOS_SRC)/poky/openembedded-core/meta/files/common-licenses/ISC

# Configs come from android_compat/device/qcom/msm8909 (SOC_FAMILY=msm8909
# for apq8009-robot), exactly as wcnss_git.bb installs them.
WCNSS_CFG_DIR = $(WIREOS_SRC)/android_compat/device/qcom/msm8909

define WCNSS_INSTALL_TARGET_CMDS
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/initscripts
	$(INSTALL) -m 0755 $(WCNSS_PKGDIR)/set_wcnss_mode \
		$(TARGET_DIR)/etc/initscripts/set_wcnss_mode

	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/systemd/system/multi-user.target.wants
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/systemd/system/ffbm.target.wants
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants
	$(INSTALL) -m 0644 $(WCNSS_PKGDIR)/wcnss_wlan.service \
		$(TARGET_DIR)/etc/systemd/system/wcnss_wlan.service
	ln -sf /etc/systemd/system/wcnss_wlan.service \
		$(TARGET_DIR)/etc/systemd/system/multi-user.target.wants/wcnss_wlan.service
	ln -sf /etc/systemd/system/wcnss_wlan.service \
		$(TARGET_DIR)/etc/systemd/system/ffbm.target.wants/wcnss_wlan.service
	ln -sf /etc/systemd/system/wcnss_wlan.service \
		$(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants/wcnss_wlan.service

	$(INSTALL) -d -m 0755 $(TARGET_DIR)/lib/firmware/wlan/prima
	$(INSTALL) -m 0644 $(WCNSS_CFG_DIR)/WCNSS_qcom_cfg.ini \
		$(TARGET_DIR)/lib/firmware/wlan/prima/WCNSS_qcom_cfg.ini
	$(INSTALL) -m 0644 $(WCNSS_CFG_DIR)/WCNSS_qcom_wlan_nv.bin \
		$(TARGET_DIR)/lib/firmware/wlan/prima/WCNSS_qcom_wlan_nv.bin
	$(INSTALL) -m 0644 $(WCNSS_CFG_DIR)/WCNSS_wlan_dictionary.dat \
		$(TARGET_DIR)/lib/firmware/wlan/prima/WCNSS_wlan_dictionary.dat
	$(INSTALL) -m 0644 $(WCNSS_CFG_DIR)/WCNSS_cfg.dat \
		$(TARGET_DIR)/lib/firmware/wlan/prima/WCNSS_cfg.dat

	# qca_cld config shipped by wlan-conf (mdm-init), matched by size
	# (13333) in reference/image-files.txt.
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/lib/firmware/wlan/qca_cld
	$(INSTALL) -m 0644 $(WIREOS_SRC)/mdm-init/wlan/WCNSS_qcom_cfg.ini \
		$(TARGET_DIR)/lib/firmware/wlan/qca_cld/WCNSS_qcom_cfg.ini
endef

$(eval $(generic-package))
