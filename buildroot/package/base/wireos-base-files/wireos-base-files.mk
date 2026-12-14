################################################################################
#
# wireos-base-files
#
################################################################################

WIREOS_BASE_FILES_VERSION = 1.0
WIREOS_BASE_FILES_SITE = $(WIREOS_SRC)/poky/victor/meta-qcom/recipes-core/base-files/base-files-3.0.14
WIREOS_BASE_FILES_SITE_METHOD = local
WIREOS_BASE_FILES_LICENSE = MIT

# Mount points from the Yocto base-files bbappend (dirs755 append) and
# MACHINE_MNT_POINTS for apq8009 (/firmware /persist /cache) plus the
# userfs data dir (/data). /cache is not a mount point on the robot
# image (no /cache in the reference listing), so it is omitted; the
# reference has /data, /firmware, /persist and /factory.
define WIREOS_BASE_FILES_INSTALL_TARGET_CMDS
	$(INSTALL) -d -m 0755 \
		$(TARGET_DIR)/data \
		$(TARGET_DIR)/firmware \
		$(TARGET_DIR)/persist \
		$(TARGET_DIR)/factory \
		$(TARGET_DIR)/srv \
		$(TARGET_DIR)/home \
		$(TARGET_DIR)/mnt \
		$(TARGET_DIR)/media/ram \
		$(TARGET_DIR)/var/volatile
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/var
	# Hidden by the /var/volatile tmpfs at runtime (tmpfiles recreates
	# them), but makedevs follows /var/log and /var/tmp at image time.
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/var/volatile/log
	$(INSTALL) -d -m 1777 $(TARGET_DIR)/var/volatile/tmp
	# The skeleton does not create /root; the overlay that also
	# carries root/.config is applied after all packages.
	$(INSTALL) -d -m 0700 $(TARGET_DIR)/root
	ln -sf volatile/log $(TARGET_DIR)/var/log
	ln -sf volatile/tmp $(TARGET_DIR)/var/tmp
	ln -sf /data/.config $(TARGET_DIR)/root/.config
endef

$(eval $(generic-package))
