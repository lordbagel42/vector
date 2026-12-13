################################################################################
#
# wireos-ssh-overrides
#
################################################################################

WIREOS_SSH_OVERRIDES_VERSION = 1.0
WIREOS_SSH_OVERRIDES_SITE = $(BR2_EXTERNAL_WIREOS_PATH)/package/base/wireos-ssh-overrides
WIREOS_SSH_OVERRIDES_SITE_METHOD = local
WIREOS_SSH_OVERRIDES_LICENSE = MIT
WIREOS_SSH_OVERRIDES_DEPENDENCIES = openssh

# Host keys and the root key are fixed in the Yocto tree and in the
# reference image (sizes match). Install them exactly as the
# bbappend does, and apply the same sshd_config edits.
WIREOS_SSH_OVERRIDES_KEYS = ssh_host_rsa_key ssh_host_dsa_key ssh_host_ecdsa_key ssh_host_ed25519_key

define WIREOS_SSH_OVERRIDES_INSTALL_TARGET_CMDS
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/ssh/sshd_config.d
	$(INSTALL) -d -m 0700 $(TARGET_DIR)/var/empty
	for k in $(WIREOS_SSH_OVERRIDES_KEYS); do \
		$(INSTALL) -m 0600 $(WIREOS_SRC)/poky/victor/meta-qcom/recipes-connectivity/openssh/files/$$k $(TARGET_DIR)/etc/ssh/$$k; \
	done
	$(INSTALL) -m 0600 $(WIREOS_SRC)/poky/victor/meta-qcom/recipes-connectivity/openssh/files/ssh_root_key.pub $(TARGET_DIR)/etc/ssh/authorized_keys
	# sshd_config edits from the bbappend (applied to the file
	# Buildroot's openssh installed). Guard against a stale
	# openssh target-installed stamp in a resumed tree.
	[ -f $(TARGET_DIR)/etc/ssh/sshd_config ] || $(INSTALL) -D -m 0600 $(OPENSSH_DIR)/sshd_config $(TARGET_DIR)/etc/ssh/sshd_config
	[ -f $(TARGET_DIR)/etc/ssh/ssh_config ] || $(INSTALL) -D -m 0644 $(OPENSSH_DIR)/ssh_config $(TARGET_DIR)/etc/ssh/ssh_config
	sed -i -e 's:^#\?PermitRootLogin .*:PermitRootLogin yes:' $(TARGET_DIR)/etc/ssh/sshd_config
	grep -q '^PermitRootLogin yes' $(TARGET_DIR)/etc/ssh/sshd_config || printf 'PermitRootLogin yes\n' >> $(TARGET_DIR)/etc/ssh/sshd_config
	sed -i -e 's:#PasswordAuthentication yes:PasswordAuthentication no:' $(TARGET_DIR)/etc/ssh/sshd_config
	sed -i -e 's:/usr/libexec/sftp-server:internal-sftp:' $(TARGET_DIR)/etc/ssh/sshd_config
	grep -q '/etc/ssh/authorized_keys' $(TARGET_DIR)/etc/ssh/sshd_config || sed -i -e 's:.ssh/authorized_keys: .ssh/authorized_keys /etc/ssh/authorized_keys:' $(TARGET_DIR)/etc/ssh/sshd_config
	grep -q '^PubkeyAcceptedKeyTypes' $(TARGET_DIR)/etc/ssh/sshd_config || printf 'PubkeyAcceptedKeyTypes +ssh-rsa\nHostKeyAlgorithms +ssh-rsa\nHostKey /etc/ssh/ssh_host_rsa_key\n' >> $(TARGET_DIR)/etc/ssh/sshd_config
	chmod 0600 $(TARGET_DIR)/etc/ssh/sshd_config
	cp $(TARGET_DIR)/etc/ssh/sshd_config $(TARGET_DIR)/etc/ssh/sshd_config_readonly
	chmod 0600 $(TARGET_DIR)/etc/ssh/sshd_config_readonly
	# Client config edits from the bbappend.
	grep -q 'StrictHostKeyChecking no' $(TARGET_DIR)/etc/ssh/ssh_config || printf '    StrictHostKeyChecking no\n    UserKnownHostsFile /dev/null\n' >> $(TARGET_DIR)/etc/ssh/ssh_config
	# Socket-activated sshd (reference: sshd.socket in
	# sockets.target.wants, sshd@.service, sshdgenkeys.service).
	$(INSTALL) -D -m 0644 $(@D)/sshdgenkeys.service $(TARGET_DIR)/usr/lib/systemd/system/sshdgenkeys.service
	$(SED) 's|@BASE_BINDIR@|/bin|g; s|@BINDIR@|/usr/bin|g' $(TARGET_DIR)/usr/lib/systemd/system/sshdgenkeys.service
	$(INSTALL) -D -m 0644 $(@D)/sshd@.service $(TARGET_DIR)/usr/lib/systemd/system/sshd@.service
	$(INSTALL) -D -m 0644 $(@D)/sshd.socket $(TARGET_DIR)/usr/lib/systemd/system/sshd.socket
	# Buildroot's openssh installs a multi-user sshd.service; the
	# reference image runs sshd from the socket, so drop it.
	rm -f $(TARGET_DIR)/usr/lib/systemd/system/sshd.service
	mkdir -p $(TARGET_DIR)/etc/systemd/system/sockets.target.wants
	ln -sf /usr/lib/systemd/system/sshd.socket $(TARGET_DIR)/etc/systemd/system/sockets.target.wants/sshd.socket
	# Volatile dir for sshd privilege separation (volatiles.99_sshd).
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/default/volatiles
	$(INSTALL) -m 0644 $(@D)/volatiles.99_sshd $(TARGET_DIR)/etc/default/volatiles/99_sshd
endef

$(eval $(generic-package))
