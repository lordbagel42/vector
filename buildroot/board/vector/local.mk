# Build the kernel straight from the wire-os submodule tree instead of
# fetching it: wire-os/kernel/msm-4.9 is a plain directory inside the
# wire-os repo, not its own git repository.
LINUX_OVERRIDE_SRCDIR = $(BR2_EXTERNAL_WIREOS_PATH)/../wire-os/kernel/msm-4.9
