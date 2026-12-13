# Build the kernel straight from the wire-os submodule tree instead of
# fetching it: wire-os/kernel/msm-4.9 is a plain directory inside the
# wire-os repo, not its own git repository.
LINUX_OVERRIDE_SRCDIR = $(BR2_EXTERNAL_WIREOS_PATH)/../wire-os/kernel/msm-4.9

# Override packages skip Buildroot's patch step (rsync -> configure),
# so apply the global-patch kernel fixes after the rsync ourselves.
define WIREOS_LINUX_APPLY_GLOBAL_PATCHES
	for p in $(BR2_EXTERNAL_WIREOS_PATH)/patches/linux/*.patch; do \
		[ -e "$$p" ] && patch --forward -d $(LINUX_DIR) -p1 < "$$p" || exit 1; \
	done
endef
LINUX_POST_RSYNC_HOOKS += WIREOS_LINUX_APPLY_GLOBAL_PATCHES
