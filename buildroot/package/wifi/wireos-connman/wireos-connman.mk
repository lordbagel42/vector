################################################################################
#
# wireos-connman -- connman 1.36 (pinned, see Yocto recipe + bbappend)
#
################################################################################

WIREOS_CONNMAN_VERSION = 1.36
WIREOS_CONNMAN_SOURCE = connman-$(WIREOS_CONNMAN_VERSION).tar.xz
WIREOS_CONNMAN_SITE = https://www.kernel.org/pub/linux/network/connman
WIREOS_CONNMAN_LICENSE = GPL-2.0
WIREOS_CONNMAN_LICENSE_FILES = COPYING

# --localstatedir=/data matches connman_1.36.bb / bbappend: runtime state
# (settings, resolv.conf) lives on /data, not in the read-only rootfs.
WIREOS_CONNMAN_CONF_OPTS = \
	--localstatedir=/data \
	ac_cv_path_WPASUPPLICANT=/usr/sbin/wpa_supplicant \
	ac_cv_path_PPPD=/usr/sbin/pppd \
	--enable-debug \
	--enable-loopback \
	--enable-ethernet \
	--enable-tools \
	--disable-polkit \
	--enable-client \
	--enable-wifi \
	--disable-bluetooth \
	--disable-ofono \
	--enable-wispr \
	--with-firewall=iptables \
	--with-systemdunitdir=/usr/lib/systemd/system \
	--with-tmpfilesdir=''

WIREOS_CONNMAN_DEPENDENCIES = dbus libglib2 readline iptables gnutls wireos-wpa-supplicant host-pkgconf

define WIREOS_CONNMAN_INSTALL_TARGET_CMDS_HOOK
	# connmanctl (client) and test tools, as in connman.inc do_install.
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/usr/bin
	$(INSTALL) -m 0755 $(@D)/tools/*-test $(TARGET_DIR)/usr/bin/ || true
	if [ -e $(@D)/tools/wispr ]; then \
		$(INSTALL) -m 0755 $(@D)/tools/wispr $(TARGET_DIR)/usr/bin/wispr; \
	fi
	$(INSTALL) -m 0755 $(@D)/client/connmanctl $(TARGET_DIR)/usr/bin/connmanctl

	# WireOS bbappend: own service unit, RequiredBy=multi-user.target,
	# with explicit .requires symlinks under both /usr/lib and /etc
	# (reference enabled-units.txt lists both).
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.requires
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/systemd/system/multi-user.target.requires
	$(INSTALL) -m 0644 $(WIREOS_CONNMAN_PKGDIR)/connman.service \
		$(TARGET_DIR)/usr/lib/systemd/system/connman.service
	ln -sf /usr/lib/systemd/system/connman.service \
		$(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.requires/connman.service
	ln -sf /usr/lib/systemd/system/connman.service \
		$(TARGET_DIR)/etc/systemd/system/multi-user.target.requires/connman.service

	# connman-wait-online enabled via network-online.target.wants
	# under both /usr/lib and /etc (reference lists etc).
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/usr/lib/systemd/system/network-online.target.wants
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/systemd/system/network-online.target.wants
	ln -sf /usr/lib/systemd/system/connman-wait-online.service \
		$(TARGET_DIR)/usr/lib/systemd/system/network-online.target.wants/connman-wait-online.service
	ln -sf /usr/lib/systemd/system/connman-wait-online.service \
		$(TARGET_DIR)/etc/systemd/system/network-online.target.wants/connman-wait-online.service

	# WireOS main.conf and D-Bus policy (net user allowed).
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/connman
	$(INSTALL) -m 0644 $(WIREOS_CONNMAN_PKGDIR)/main.conf \
		$(TARGET_DIR)/etc/connman/main.conf
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/dbus-1/system.d
	$(INSTALL) -m 0644 $(WIREOS_CONNMAN_PKGDIR)/connman-dbus.conf \
		$(TARGET_DIR)/etc/dbus-1/system.d/connman.conf

	# resolv.conf -> connman, without update-alternatives (read-only fs).
	mkdir -p $(TARGET_DIR)/etc
	ln -sf /data/run/connman/resolv.conf $(TARGET_DIR)/etc/resolv-conf.connman
	ln -sf /etc/resolv-conf.connman $(TARGET_DIR)/etc/resolv.conf

	# Keep the plugins directory (connman.inc creates it for ownership).
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/usr/lib/connman/plugins
endef
WIREOS_CONNMAN_POST_INSTALL_TARGET_HOOKS += WIREOS_CONNMAN_INSTALL_TARGET_CMDS_HOOK

$(eval $(autotools-package))
