# hci-qcomm-init. Port of .../hci-qcomm-init_git.bb, which builds nothing:
# do_install installs the prebuilt hci_qcomm_init_49 as /usr/bin/hci_qcomm_init
# and headers to ${includedir}. Match the reference image, which has no
# headers, no libbtnv.la, no libbtnv.so dev symlink, and no btnvtool:
#   /usr/bin/hci_qcomm_init (patched), /usr/bin/wcnssfilter,
#   /usr/lib/libbtnv.so.0.0.0 + libbtnv.so.0 symlink, all root:root 0755.
# wcnssfilter is hard-float in the reference; sfpshim-patch.sh skips it
# (Flags != 0x5000000), so it just gets copied. hci_qcomm_init_49 is the
# Yocto source binary (same NEEDED set as the HY11 tar's hci_qcomm_init).

WIREOS_HCI_QCOMM_INIT_SITE = $(WIREOS_SRC)/prebuilt_HY11/apq8009-robot/hci-qcomm-init
WIREOS_HCI_QCOMM_INIT_SITE_METHOD = local

WIREOS_HCI_QCOMM_INIT_DEPENDENCIES = wireos-sfpshim host-patchelf

define WIREOS_HCI_QCOMM_INIT_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/bin $(TARGET_DIR)/usr/lib
	$(INSTALL) -m 0755 $(WIREOS_SRC)/vendor/qcom/proprietary/bt/hci_qcomm_init/hci_qcomm_init_49 \
		$(TARGET_DIR)/usr/bin/hci_qcomm_init
	$(INSTALL) -m 0755 $(@D)/usr/bin/wcnssfilter $(TARGET_DIR)/usr/bin/
	$(INSTALL) -m 0755 $(@D)/usr/lib/libbtnv.so.0.0.0 $(TARGET_DIR)/usr/lib/
	ln -sf libbtnv.so.0.0.0 $(TARGET_DIR)/usr/lib/libbtnv.so.0
	READELF=$(TARGET_READELF) OBJCOPY=$(TARGET_OBJCOPY) PATCHELF=$(HOST_DIR)/bin/patchelf \
		$(STAGING_DIR)/usr/share/sfpshim/sfpshim-patch.sh \
		$(STAGING_DIR)/usr/share/sfpshim $(TARGET_DIR)/usr/bin
	READELF=$(TARGET_READELF) OBJCOPY=$(TARGET_OBJCOPY) PATCHELF=$(HOST_DIR)/bin/patchelf \
		$(STAGING_DIR)/usr/share/sfpshim/sfpshim-patch.sh \
		$(STAGING_DIR)/usr/share/sfpshim $(TARGET_DIR)/usr/lib
	ln -sf libbtnv.so.0.0.0 $(TARGET_DIR)/usr/lib/libbtnv.so.0
endef

$(eval $(generic-package))
