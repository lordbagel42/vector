################################################################################
#
# wireos-fault-code
#
# meta-anki/recipes/fault-code (anki/fault-code): /usr/bin/fault-code-handler
# and fault-code-clear plus fault-code.service/.socket in
# /usr/lib/systemd/system; the socket is enabled from sockets.target.wants.
#
################################################################################

WIREOS_FAULT_CODE_SITE = $(WIREOS_SRC)/anki/fault-code
WIREOS_FAULT_CODE_SITE_METHOD = local
WIREOS_FAULT_CODE_UNIT_DIR = $(WIREOS_SRC)/poky/victor/meta-anki/recipes/fault-code/files

define WIREOS_FAULT_CODE_INSTALL_TARGET_CMDS
	$(INSTALL) -m 0755 $(WIREOS_FAULT_CODE_SITE)/fault-code-handler $(TARGET_DIR)/usr/bin/fault-code-handler
	$(INSTALL) -m 0755 $(WIREOS_FAULT_CODE_SITE)/fault-code-clear $(TARGET_DIR)/usr/bin/fault-code-clear
endef

define WIREOS_FAULT_CODE_INSTALL_INIT_SYSTEMD
	$(INSTALL) -D -m 0644 $(WIREOS_FAULT_CODE_UNIT_DIR)/fault-code.service $(TARGET_DIR)/usr/lib/systemd/system/fault-code.service
	$(INSTALL) -m 0644 $(WIREOS_FAULT_CODE_UNIT_DIR)/fault-code.socket $(TARGET_DIR)/usr/lib/systemd/system/fault-code.socket
	# reference enables the socket from /etc (etc sockets.target.wants fault-code.socket)
	$(INSTALL) -d $(TARGET_DIR)/etc/systemd/system/sockets.target.wants
	ln -sf /usr/lib/systemd/system/fault-code.socket $(TARGET_DIR)/etc/systemd/system/sockets.target.wants/fault-code.socket
endef

$(eval $(generic-package))
