################################################################################
#
# wireos-wired
#
################################################################################

WIREOS_WIRED_SITE = $(WIREOS_SRC)/anki/wired
WIREOS_WIRED_SITE_METHOD = local
WIREOS_WIRED_LICENSE = Anki-Inc.-Proprietary

WIREOS_WIRED_DEPENDENCIES = host-go

# The Yocto recipe ran wired's Makefile, which expects the vicos-sdk Go
# (1.24.4 in ~/.anki) and a vector-gobot directory that does not exist in
# this checkout. wired's Go sources import only its own modules and the
# vector-go-sdk module, and build with CGO disabled (see its Makefile), so
# build it directly with Buildroot's host Go in the same way: CGO off,
# GOARM=7, -tags vicos, stripped. This also matches the reference image,
# where /usr/bin/wired is a static Go binary.
# HOST_GO_TARGET_ENV sets GOFLAGS=-mod=vendor and GOPROXY=off for
# reproducible offline builds, but wired has no vendor/ directory and its
# go.mod predates modules.txt "explicit" markers. Override both so the
# build resolves modules from the network/module cache like its Makefile
# did (go mod download). This needs network on the build host once.
define WIREOS_WIRED_BUILD_CMDS
	cd $(@D) && \
		$(HOST_GO_TARGET_ENV) \
		GOFLAGS=-mod=mod GOPROXY=https://proxy.golang.org,direct \
		CGO_ENABLED=0 GOOS=linux GOARCH=arm GOARM=7 \
		$(HOST_DIR)/lib/go/bin/go build -trimpath -tags vicos \
			-ldflags '-w -s' -buildvcs=false -o $(@D)/wired main.go
endef

define WIREOS_WIRED_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/wired $(TARGET_DIR)/usr/bin/wired
	mkdir -p $(TARGET_DIR)/etc/wired
	cp -a $(@D)/webroot $(TARGET_DIR)/etc/wired/webroot
endef

define WIREOS_WIRED_INSTALL_INIT_SYSTEMD
	$(INSTALL) -D -m 0644 $(WIREOS_WIRED_PKGDIR)/wired.service \
		$(TARGET_DIR)/usr/lib/systemd/system/wired.service
	mkdir -p $(TARGET_DIR)/etc/systemd/system/multi-user.target.wants
	ln -sf /usr/lib/systemd/system/wired.service \
		$(TARGET_DIR)/etc/systemd/system/multi-user.target.wants/wired.service
endef

$(eval $(generic-package))
