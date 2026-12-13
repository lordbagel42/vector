################################################################################
#
# wireos-victor
#
################################################################################

WIREOS_VICTOR_SITE = $(WIREOS_SRC)/anki/victor
WIREOS_VICTOR_SITE_METHOD = local
WIREOS_VICTOR_LICENSE = Anki-Inc.-Proprietary

# Victor keeps its own build (build-victor.sh + vicos-sdk Clang), exactly as
# victor.bb did: it downloads its toolchain into the build tree, so this
# recipe needs network on the build host and the EXTERNALS submodule.
# Buildroot's own toolchain is not used for /anki. victor's scripts run in
# a scrubbed env (below) with $(HOST_DIR)/bin first on PATH, so host tools
# come from Buildroot packages, not whatever the build machine has in
# /usr/bin: ninja + python3 are checked by fetch-build-deps.linux.sh;
# cmake is installed by build-victor.sh itself (ankibuild) but Buildroot's
# host-cmake satisfies it when present and is far cheaper than a download;
# git (rev-parse --show-toplevel) and wget (SDK, Go, protoc, UPX downloads)
# have no Buildroot host package, so they stay host prerequisites below;
# curl is only used by ankibuild's GitHub helper, which the release build
# does not reach. (rsync is no longer needed: the install step copies with
# cp/find instead of install.sh.)
# Still host prerequisites (Buildroot has no host package for these):
# bash, git, wget, curl if ankibuild's GitHub helper is reached,
# coreutils (env, dirname, basename, mkdir, cp, rm, chmod, tar, gzip,
# unzip). gcc/g++ are not needed (the SDK Clang is used). And network
# access on first build to fetch the SDK and tools into $(BASE_DIR)/anki-deps.
WIREOS_VICTOR_DEPENDENCIES = host-ninja host-cmake host-python3

# Users and groups from victor.bb. Android AIDs: anki 2901, robot 2902,
# engine 2903, bluetooth 2904, ankinet 2905, cloud 888, camera 2907,
# system 1000, net 3003 (inet).
#
# USERADD_PARAM in victor.bb:
#   anki      -u 2901 -g anki     -s /bin/false
#   robot     -u 2902 -g robot    -G anki,system
#   engine    -u 2903 -g engine   -G anki,system,net(3003),bluetooth,camera
#   bluetooth -u 2904 -g bluetooth -G anki,system
#   net       -u 2905 -g ankinet  -G anki,bluetooth,system,net(3003)
#   cloud     -u 888  -g cloud    -G anki,system,net(3003)
#   system    -u 1000 -g system   -s /bin/false
#
# Buildroot mkusers cannot express a supplementary group with a fixed gid
# (extra groups get an auto gid), so group "net" is created once by the
# "net" user entry itself (main group ankinet) plus a group-only entry with
# gid 3003 below. Groups bluetooth/camera/system also appear as main groups
# of other users, so their gids are pinned there. camera (2907) has no user
# in victor.bb, only a group; use a group-only entry for it too.
define WIREOS_VICTOR_USERS
	anki 2901 anki 2901 "*" - /bin/false - Anki user
	robot 2902 robot 2902 "*" - /bin/false anki,system Robot user
	engine 2903 engine 2903 "*" - /bin/false anki,system,net,bluetooth,camera Engine user
	bluetooth 2904 bluetooth 2904 "*" - /bin/false anki,system Bluetooth user
	net 2905 ankinet 2905 "*" - /bin/false anki,bluetooth,system,net Net user
	cloud 888 cloud 888 "*" - /bin/false anki,system,net Cloud user
	system 1000 system 1000 "*" - /bin/false - System user
	- - camera 2907 "*" - - - Camera group
	- - net 3003 "*" - - - Inet group
endef

# Ownership and modes for /anki, from victor.bb's canned fs config and
# reference/image-files.txt. makedevs applies this table (under fakeroot)
# when the rootfs image is built, so TARGET_DIR itself stays root-owned
# during the build. Order matters only for overlapping entries; the
# specific binaries are listed after the recursive defaults.
#
# Defaults (canned config): directories 0550 anki:anki; files under
# data/, etc/, lib/ 0440 anki:anki. Bins default to 0550 anki:anki except
# the ones below. Two binaries are root:root 0755 in the reference image
# (cti_vision_debayer, vic-rescue); install.sh's rsync --chmod=ug+rw
# leaves them at the build tree's mode, and the canned config does not
# mention them, so they keep their build-tree owner/mode. We pin them
# explicitly to match the reference.
define WIREOS_VICTOR_PERMISSIONS
	/anki d 550 anki anki - - - - -
	/anki/bin d 550 anki anki - - - - -
	/anki/data r 550 anki anki - - - - -
	/anki/etc r 550 anki anki - - - - -
	/anki/lib r 550 anki anki - - - - -
	/anki/bin/cti_vision_debayer f 755 root root - - - - -
	/anki/bin/vic-rescue f 755 root root - - - - -
	/anki/bin/displayFaultCode f 550 engine anki - - - - -
	/anki/bin/update-engine f 550 net anki - - - - -
	/anki/bin/vic-anim f 500 engine anki - - - - -
	/anki/bin/vic-bootAnim f 550 engine anki - - - - -
	/anki/bin/vic-cloud f 550 cloud anki - - - - -
	/anki/bin/vic-crashuploader f 550 net anki - - - - -
	/anki/bin/vic-crashuploader-init f 550 net anki - - - - -
	/anki/bin/vic-dasmgr f 500 net anki - - - - -
	/anki/bin/vic-engine f 500 engine anki - - - - -
	/anki/bin/vic-robot f 550 robot anki - - - - -
	/anki/bin/vic-switchboard f 500 net anki - - - - -
endef

# build-victor.sh downloads the vicos-sdk, CMake, Go, protoc and UPX into
# ~/.anki (or $VICOS_SDK etc.). Keep them across rebuilds by pointing HOME
# at a directory under $(BUILD_DIR) that Buildroot does not wipe... it does
# wipe the package build dir on rebuild, so use $(BASE_DIR) instead, which
# survives `make wireos-victor-rebuild`.
# The Yocto recipe ran the build with a scrubbed environment (run_victor);
# do the same here so Buildroot's TARGET_* variables cannot leak in.
# Dev release variant, matching the reference dev image. CMAKE_MAKE_PROGRAM
# is pinned because CMake caches the ninja path it finds at first configure
# (/usr/bin/ninja on a typical host); without it a rebuild on a machine
# without /usr/bin/ninja fails in the generator step.
# build-victor.sh derives paths from `git rev-parse --show-toplevel`, so
# it must run in the real submodule checkout, not Buildroot's copied
# build dir (which has no .git and would resolve to the superproject).
# Build in place, exactly as externalsrc did in Yocto.
define WIREOS_VICTOR_BUILD_CMDS
	test -d $(WIREOS_VICTOR_SITE)/EXTERNALS/victor-audio-assets && \
		test -d $(WIREOS_VICTOR_SITE)/EXTERNALS/animation-assets || \
		{ echo "wireos-victor: EXTERNALS submodule missing; run: git -C wire-os/anki/victor submodule update --init EXTERNALS"; exit 1; }
	mkdir -p $(BASE_DIR)/anki-deps
	env -i PATH=$(HOST_DIR)/bin:/usr/bin:/bin:/usr/sbin:/sbin HOME=$(BASE_DIR)/anki-deps \
		bash -c 'cd $(WIREOS_VICTOR_SITE) && CMAKE_MAKE_PROGRAM=$(HOST_DIR)/bin/ninja ./project/victor/scripts/victor_build_release.sh'
endef

# Replaces victor's install.sh, whose rsync step needs a host rsync that
# Buildroot does not package (and foundation's host bin is not on the
# scrubbed PATH). Same selection install.sh makes: lib/*.so*, bin/* except
# *.full, plus all of etc/ and data/. install.sh's rsync --chmod=ug+rw is
# reproduced with chmod after the copy; ownership is left to the
# _PERMISSIONS table above (makedevs at rootfs-image time), like Yocto's
# canned fs config. Directory modes end up 0755 here and are set by the
# same table in the image.
define WIREOS_VICTOR_INSTALL_TARGET_CMDS
	rm -rf $(TARGET_DIR)/anki
	mkdir -p $(TARGET_DIR)/anki/bin $(TARGET_DIR)/anki/lib
	cp -a $(WIREOS_VICTOR_SITE)/_build/vicos/Release/bin/. $(TARGET_DIR)/anki/bin/
	find $(TARGET_DIR)/anki/bin -name '*.full' -delete
	# install.sh copied only lib/*.so* (top level); the build tree's lib/
	# also holds CMakeFiles/*.o/*.full intermediates that must not ship.
	# The unversioned libcivetweb.so/libhdr_histogram.so symlinks are
	# skipped too: the reference /anki/lib has only the versioned names.
	find $(WIREOS_VICTOR_SITE)/_build/vicos/Release/lib -maxdepth 1 -name '*.so*' ! -name '*.full' ! -name 'libcivetweb.so' ! -name 'libhdr_histogram.so' -exec cp -a {} $(TARGET_DIR)/anki/lib/ \;
	cp -a $(WIREOS_VICTOR_SITE)/_build/vicos/Release/etc $(TARGET_DIR)/anki/etc
	cp -a $(WIREOS_VICTOR_SITE)/_build/vicos/Release/data $(TARGET_DIR)/anki/data
	find $(TARGET_DIR)/anki -type d -exec chmod u=rwX,go=rX {} +
	find $(TARGET_DIR)/anki -type f -exec chmod u=rwX,go=rX {} +
	# The LLVM C++ runtime ships in /usr/lib (victor.bb do_install); the
	# binaries in /anki link against it there.
	$(INSTALL) -D -m 0755 $(TARGET_DIR)/anki/lib/libc++.so.1 $(TARGET_DIR)/usr/lib/libc++.so.1
	$(INSTALL) -D -m 0755 $(TARGET_DIR)/anki/lib/libc++abi.so.1 $(TARGET_DIR)/usr/lib/libc++abi.so.1
	rm -f $(TARGET_DIR)/anki/lib/libc++.so.1 $(TARGET_DIR)/anki/lib/libc++abi.so.1
endef

$(eval $(generic-package))
