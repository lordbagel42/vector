################################################################################
#
# wireos-vector-motd
#
# meta-anki/recipes-helpful/vector-motd: /usr/sbin/vector-motd,
# /etc/profile.d/99-motd.sh and /etc/ssh/sshd_config.d/10-wireos-login.conf.
#
################################################################################

WIREOS_VECTOR_MOTD_SITE = $(WIREOS_SRC)/poky/victor/meta-anki/recipes-helpful/vector-motd/vector-motd
WIREOS_VECTOR_MOTD_SITE_METHOD = local

define WIREOS_VECTOR_MOTD_INSTALL_TARGET_CMDS
	$(INSTALL) -m 0755 $(WIREOS_VECTOR_MOTD_SITE)/vector-motd $(TARGET_DIR)/usr/sbin/vector-motd
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/profile.d
	$(INSTALL) -m 0644 $(WIREOS_VECTOR_MOTD_SITE)/99-motd.sh $(TARGET_DIR)/etc/profile.d/99-motd.sh
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/ssh/sshd_config.d
	$(INSTALL) -m 0644 $(WIREOS_VECTOR_MOTD_SITE)/10-wireos-login.conf $(TARGET_DIR)/etc/ssh/sshd_config.d/10-wireos-login.conf
endef

$(eval $(generic-package))
