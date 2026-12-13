################################################################################
#
# wireos-fake-hwclock
#
# meta-anki/recipes/fake-hwclock (external/fake-hwclock): /usr/sbin/fake-hwclock
# plus its units in /etc/systemd/system in the reference image, enabled from
# multi-user.target.wants (earlyboot, tick.service, tick.timer, service) and
# sockets.target.wants (cmd.socket). Recipe installs units to
# /etc/systemd/system and links them back to /etc/...; keep that layout.
#
################################################################################

WIREOS_FAKE_HWCLOCK_SITE = $(WIREOS_SRC)/external/fake-hwclock
WIREOS_FAKE_HWCLOCK_SITE_METHOD = local

define WIREOS_FAKE_HWCLOCK_INSTALL_TARGET_CMDS
	$(INSTALL) -m 0755 $(WIREOS_FAKE_HWCLOCK_SITE)/fake-hwclock $(TARGET_DIR)/usr/sbin/fake-hwclock
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/systemd/system/multi-user.target.wants
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/systemd/system/sockets.target.wants
	for f in fake-hwclock-earlyboot.service fake-hwclock.service fake-hwclock-tick.service fake-hwclock-tick.timer \
		fake-hwclock-cmd.socket fake-hwclock-cmd.service; do \
		$(INSTALL) -m 0644 $(WIREOS_FAKE_HWCLOCK_SITE)/$$f $(TARGET_DIR)/etc/systemd/system/$$f; \
	done
	for f in fake-hwclock-earlyboot.service fake-hwclock.service fake-hwclock-tick.service fake-hwclock-tick.timer; do \
		ln -sf /etc/systemd/system/$$f $(TARGET_DIR)/etc/systemd/system/multi-user.target.wants/$$f; \
	done
	ln -sf /etc/systemd/system/fake-hwclock-cmd.socket $(TARGET_DIR)/etc/systemd/system/sockets.target.wants/fake-hwclock-cmd.socket
endef

$(eval $(generic-package))
