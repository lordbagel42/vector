################################################################################
#
# wireos-libpvictor
#
################################################################################

# os-vector/libpvictor at the SRCREV pinned in libpvictor.bb.
WIREOS_LIBPVICTOR_VERSION = 65339fa6c5406eeda633a3f0d556ee6261ffc49a
WIREOS_LIBPVICTOR_SITE = https://github.com/os-vector/libpvictor
WIREOS_LIBPVICTOR_SITE_METHOD = git
WIREOS_LIBPVICTOR_LICENSE = MIT
WIREOS_LIBPVICTOR_LICENSE_FILES = LICENSE
WIREOS_LIBPVICTOR_INSTALL_STAGING = YES

WIREOS_LIBPVICTOR_DEPENDENCIES = libatomic

$(eval $(cmake-package))
