WIREOS_VIC_GATEWAY_CERT_SITE = $(WIREOS_SRC)/poky/victor/meta-anki/recipes/anki-robot
WIREOS_VIC_GATEWAY_CERT_SITE_METHOD = local
WIREOS_VIC_GATEWAY_CERT_LICENSE = Anki-Inc.-Proprietary

define WIREOS_VIC_GATEWAY_CERT_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/files/vic-gateway-cert $(TARGET_DIR)/usr/sbin/vic-gateway-cert
	$(INSTALL) -D -m 0644 $(@D)/files/vic-gateway-cert.conf.in $(TARGET_DIR)/etc/vic-gateway-cert.conf.in
endef

define WIREOS_VIC_GATEWAY_CERT_INSTALL_GATEWAY_UNIT
	$(INSTALL) -D -m 0644 $(@D)/files/vic-gateway-cert.service $(TARGET_DIR)/etc/systemd/system/vic-gateway-cert.service
endef

WIREOS_VIC_GATEWAY_CERT_POST_INSTALL_TARGET_HOOKS += WIREOS_VIC_GATEWAY_CERT_INSTALL_GATEWAY_UNIT

define WIREOS_VIC_GATEWAY_CERT_ENABLE_UNIT
	mkdir -p $(TARGET_DIR)/etc/systemd/system/anki-robot.target.wants
	ln -sf /etc/systemd/system/vic-gateway-cert.service $(TARGET_DIR)/etc/systemd/system/anki-robot.target.wants/vic-gateway-cert.service
endef

WIREOS_VIC_GATEWAY_CERT_POST_INSTALL_TARGET_HOOKS += WIREOS_VIC_GATEWAY_CERT_ENABLE_UNIT

$(eval $(generic-package))
