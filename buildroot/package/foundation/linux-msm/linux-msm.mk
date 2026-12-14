################################################################################
#
# linux-msm (virtual package over Buildroot's linux package)
#
################################################################################

# The kernel itself is built by Buildroot's `linux` package, pointed at
# wire-os/kernel/msm-4.9 by vector_defconfig (CUSTOM_GIT + the layer
# defconfig + appended DTB). This virtual package gives other areas a
# stable name to depend on, and pulls in the host dtc the DTB build needs
# plus the mkbootimg/libsparse host tools post-image.sh uses (nothing
# else depends on them, so they must ride along here).
LINUX_MSM_DEPENDENCIES = linux host-dtc host-mkbootimg host-libsparse

$(eval $(virtual-package))
