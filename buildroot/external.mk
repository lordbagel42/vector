# WireOS sources (the wire-os submodule) live next to this tree.
WIREOS_SRC = $(realpath $(BR2_EXTERNAL_WIREOS_PATH)/../wire-os)
include $(sort $(wildcard $(BR2_EXTERNAL_WIREOS_PATH)/package/*/*/*.mk))
