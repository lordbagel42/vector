################################################################################
#
# host-libsparse (img2simg / simg2img from wire-os/system/core/libsparse)
#
################################################################################

HOST_LIBSPARSE_SITE = $(WIREOS_SRC)/system/core
HOST_LIBSPARSE_SITE_METHOD = local
HOST_LIBSPARSE_LICENSE = Apache-2.0

HOST_LIBSPARSE_SRCS = \
	$(WIREOS_SRC)/system/core/libsparse/backed_block.c \
	$(WIREOS_SRC)/system/core/libsparse/output_file.c \
	$(WIREOS_SRC)/system/core/libsparse/sparse.c \
	$(WIREOS_SRC)/system/core/libsparse/sparse_crc32.c \
	$(WIREOS_SRC)/system/core/libsparse/sparse_err.c \
	$(WIREOS_SRC)/system/core/libsparse/sparse_read.c

define HOST_LIBSPARSE_BUILD_CMDS
	$(HOSTCC) $(HOST_CPPFLAGS) $(HOST_CFLAGS) $(HOST_LDFLAGS) $(HOST_LDFLAGS) -I$(WIREOS_SRC)/system/core/libsparse -I$(WIREOS_SRC)/system/core/libsparse/include -I$(WIREOS_SRC)/system/core/include $(HOST_LIBSPARSE_SRCS) $(WIREOS_SRC)/system/core/libsparse/img2simg.c -o $(@D)/img2simg -lz
	$(HOSTCC) $(HOST_CPPFLAGS) $(HOST_CFLAGS) $(HOST_LDFLAGS) $(HOST_LDFLAGS) -I$(WIREOS_SRC)/system/core/libsparse -I$(WIREOS_SRC)/system/core/libsparse/include -I$(WIREOS_SRC)/system/core/include $(HOST_LIBSPARSE_SRCS) $(WIREOS_SRC)/system/core/libsparse/simg2img.c -o $(@D)/simg2img -lz
endef

define HOST_LIBSPARSE_INSTALL_CMDS
	$(INSTALL) -D -m 0755 $(@D)/img2simg $(HOST_DIR)/bin/img2simg
	$(INSTALL) -D -m 0755 $(@D)/simg2img $(HOST_DIR)/bin/simg2img
endef

$(eval $(host-generic-package))
