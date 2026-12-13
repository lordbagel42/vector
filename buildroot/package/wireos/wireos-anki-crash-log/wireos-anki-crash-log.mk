################################################################################
#
# wireos-anki-crash-log
#
# meta-anki/recipes/anki-crash-log (anki/anki-crash-log):
# /usr/bin/anki-crash-log plus its service/socket in /usr/lib/systemd/system;
# the socket is enabled from sockets.target.wants.
#
################################################################################

WIREOS_ANKI_CRASH_LOG_SITE = $(WIREOS_SRC)/anki/anki-crash-log
WIREOS_ANKI_CRASH_LOG_SITE_METHOD = local
WIREOS_ANKI_CRASH_LOG_UNIT_DIR = $(WIREOS_SRC)/poky/victor/meta-anki/recipes/anki-crash-log/files

define WIREOS_ANKI_CRASH_LOG_INSTALL_TARGET_CMDS
	$(INSTALL) -m 0755 $(WIREOS_ANKI_CRASH_LOG_SITE)/anki-crash-log $(TARGET_DIR)/usr/bin/anki-crash-log
endef

define WIREOS_ANKI_CRASH_LOG_INSTALL_INIT_SYSTEMD
	$(INSTALL) -D -m 0644 $(WIREOS_ANKI_CRASH_LOG_UNIT_DIR)/anki-crash-log.service $(TARGET_DIR)/usr/lib/systemd/system/anki-crash-log.service
	$(INSTALL) -m 0644 $(WIREOS_ANKI_CRASH_LOG_UNIT_DIR)/anki-crash-log.socket $(TARGET_DIR)/usr/lib/systemd/system/anki-crash-log.socket
	# reference enables the socket from /etc (etc sockets.target.wants anki-crash-log.socket)
	$(INSTALL) -d $(TARGET_DIR)/etc/systemd/system/sockets.target.wants
	ln -sf /usr/lib/systemd/system/anki-crash-log.socket $(TARGET_DIR)/etc/systemd/system/sockets.target.wants/anki-crash-log.socket
endef

$(eval $(generic-package))
