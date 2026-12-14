WIREOS_FLUORIDE_VERSION = 1.0.0
WIREOS_FLUORIDE_SITE = $(WIREOS_SRC)/system/bt
WIREOS_FLUORIDE_SITE_METHOD = local
WIREOS_FLUORIDE_LICENSE = Apache-2.0
WIREOS_FLUORIDE_SUBDIR = .
WIREOS_FLUORIDE_AUTORECONF = YES
WIREOS_FLUORIDE_INSTALL_STAGING = YES
WIREOS_FLUORIDE_DEPENDENCIES = zlib libglib2 wireos-libbt-vendor wireos-libhardware wireos-libaudioutils host-pkgconf
WIREOS_FLUORIDE_CONF_ENV = WORKSPACE=$(WIREOS_SRC)
WIREOS_FLUORIDE_MAKE_ENV = WORKSPACE=$(WIREOS_SRC)
WIREOS_FLUORIDE_MAKE_OPTS = AM_CPPFLAGS="-I$(WIREOS_SRC)/vendor/qcom/opensource/bluetooth/hal/include -I$(WIREOS_SRC)/hardware/libhardware/include -I$(WIREOS_SRC)/vendor/qcom/opensource/bluetooth/system_bt_ext -I$(WIREOS_SRC)/vendor/qcom/opensource/bluetooth/system_bt_ext/device/include -I$(WIREOS_SRC)/external/tinyxml2 -I$(STAGING_DIR)/usr/include -I$(@D)/osi_shim -I$(WIREOS_SRC)/vendor/qcom/opensource/bluetooth/vhal/include -I$(WIREOS_SRC)/vendor/qcom/opensource/bluetooth/hal/include -I$(WIREOS_SRC)/frameworks/av/include -I$(WIREOS_SRC)/system/media/audio/include -I$(WIREOS_SRC)/system/media/audio_utils/include -I$(WIREOS_SRC)/frameworks/system/media/audio_utils/include -I$(WIREOS_SRC)/frameworks/av/media/libaudioclient/include -I$(WIREOS_SRC)/frameworks/native/include -I$(WIREOS_SRC)/frameworks/system/media/audio/include -I$(WIREOS_SRC)/frameworks/system/media/audio/include -I$(WIREOS_SRC)/frameworks/av/include -I$(WIREOS_SRC)/vendor/qcom/opensource/bluetooth/system_bt_ext/bta/ar -I$(WIREOS_SRC)/vendor/qcom/opensource/bluetooth/system_bt_ext/bta/include -I$(WIREOS_SRC)/vendor/qcom/opensource/bluetooth/system_bt_ext/btc/include -I$(WIREOS_SRC)/vendor/qcom/opensource/bluetooth/system_bt_ext/btif/include -I$(WIREOS_SRC)/vendor/qcom/opensource/bluetooth/system_bt_ext/udrv/include -I$(WIREOS_SRC)/vendor/qcom/opensource/bluetooth/system_bt_ext/device/include -I$(WIREOS_SRC)/system/bt/audio_a2dp_hw -I$(WIREOS_SRC)/system/bt/bta/ag -I$(WIREOS_SRC)/system/bt/bta/ar -I$(WIREOS_SRC)/system/bt/bta/av -I$(WIREOS_SRC)/system/bt/bta/dm -I$(WIREOS_SRC)/system/bt/bta/gatt -I$(WIREOS_SRC)/system/bt/bta/hf_client -I$(WIREOS_SRC)/system/bt/bta/hh -I$(WIREOS_SRC)/system/bt/bta/hl -I$(WIREOS_SRC)/system/bt/bta/include -I$(WIREOS_SRC)/system/bt/bta/jv -I$(WIREOS_SRC)/system/bt/bta/mce -I$(WIREOS_SRC)/system/bt/bta/pan -I$(WIREOS_SRC)/system/bt/bta/pb -I$(WIREOS_SRC)/system/bt/bta/sdp -I$(WIREOS_SRC)/system/bt/bta/sys -I$(WIREOS_SRC)/system/bt/btcore/include -I$(WIREOS_SRC)/system/bt/btif/include -I$(WIREOS_SRC)/system/bt/device/include -I$(WIREOS_SRC)/system/bt/device/include/classic -I$(WIREOS_SRC)/system/bt/embdrv/sbc/decoder/include -I$(WIREOS_SRC)/system/bt/embdrv/sbc/encoder/include -I$(WIREOS_SRC)/system/bt/hci/include -I$(WIREOS_SRC)/system/bt/include -I$(WIREOS_SRC)/system/bt/osi/test -I$(WIREOS_SRC)/system/bt/profile/include -I$(WIREOS_SRC)/system/bt/service -I$(WIREOS_SRC)/system/bt/service/common/bluetooth -I$(WIREOS_SRC)/system/bt/service/common/bluetooth/binder -I$(WIREOS_SRC)/system/bt/service/common/bluetooth/util -I$(WIREOS_SRC)/system/bt/service/example/heart_rate -I$(WIREOS_SRC)/system/bt/service/hal -I$(WIREOS_SRC)/system/bt/service/ipc -I$(WIREOS_SRC)/system/bt/service/ipc/binder -I$(WIREOS_SRC)/system/bt/service/test -I$(WIREOS_SRC)/system/bt/stack/a2dp -I$(WIREOS_SRC)/system/bt/stack/avct -I$(WIREOS_SRC)/system/bt/stack/avdt -I$(WIREOS_SRC)/system/bt/stack/avrc -I$(WIREOS_SRC)/system/bt/stack/bnep -I$(WIREOS_SRC)/system/bt/stack/btm -I$(WIREOS_SRC)/system/bt/stack/gap -I$(WIREOS_SRC)/system/bt/stack/gatt -I$(WIREOS_SRC)/system/bt/stack/hid -I$(WIREOS_SRC)/system/bt/stack/include -I$(WIREOS_SRC)/system/bt/stack/l2cap -I$(WIREOS_SRC)/system/bt/stack/mcap -I$(WIREOS_SRC)/system/bt/stack/pan -I$(WIREOS_SRC)/system/bt/stack/rfcomm -I$(WIREOS_SRC)/system/bt/stack/sdp -I$(WIREOS_SRC)/system/bt/stack/smp -I$(WIREOS_SRC)/system/bt/stack/srvc -I$(WIREOS_SRC)/system/bt/test/suite/adapter -I$(WIREOS_SRC)/system/bt/test/suite/gatt -I$(WIREOS_SRC)/system/bt/udrv/include -I$(WIREOS_SRC)/system/bt/udrv/ulinux -I$(WIREOS_SRC)/system/bt/utils/include -I$(WIREOS_SRC)/system/bt/vendor_libs/test_vendor_lib/include -I$(WIREOS_SRC)/system/bt/vnd/ble -I$(WIREOS_SRC)/system/bt/vnd/include -I$(WIREOS_SRC)/system/bt/stack/avdt -I$(WIREOS_SRC)/system/bt/stack/btm -I$(WIREOS_SRC)/system/bt/stack/rfcomm -I$(WIREOS_SRC)/system/bt/stack/btu -I$(WIREOS_SRC)/system/bt/stack/hcic -I$(WIREOS_SRC)/system/bt/stack/hid -I$(WIREOS_SRC)/system/bt/stack/gap -I$(WIREOS_SRC)/system/bt/stack/include -I$(WIREOS_SRC)/system/bt/stack/bnep -I$(WIREOS_SRC)/system/bt/stack/gatt -I$(WIREOS_SRC)/system/bt/stack/avct -I$(WIREOS_SRC)/system/bt/stack/pan -I$(WIREOS_SRC)/system/bt/stack/a2dp -I$(WIREOS_SRC)/system/bt/stack/avrc -I$(WIREOS_SRC)/system/bt/stack/mcap -I$(WIREOS_SRC)/system/bt/stack/smp -I$(WIREOS_SRC)/system/bt/stack/sdp -I$(WIREOS_SRC)/system/bt/stack/l2cap -I$(WIREOS_SRC)/system/bt/stack/srvc -I$(WIREOS_SRC)/system/bt/stack/include -I$(WIREOS_SRC)/system/bt/hci/include -I$(WIREOS_SRC)/system/bt/include -I$(WIREOS_SRC)/system/bt/utils/include -I$(WIREOS_SRC)/system/bt/bta/include -I$(WIREOS_SRC)/system/bt/btcore/include" CFLAGS="$(TARGET_CFLAGS) -Wno-error -Wno-implicit-function-declaration -Wno-implicit-int -Wno-incompatible-pointer-types -Wno-return-mismatch -fpermissive -DUSE_LIBHW_AOSP -DUSE_ANDROID_LOGGING -D_GNU_SOURCE -D_BSD_SOURCE"
WIREOS_FLUORIDE_CONF_OPTS = --with-zlib --with-common-includes=$(WIREOS_SRC)/vendor/qcom/opensource/bluetooth/hal/include --with-lib-path=$(STAGING_DIR)/usr/lib --enable-target=apq8009 --enable-rome=robot-rome
WIREOS_FLUORIDE_CFLAGS = -fno-strict-aliasing -fno-tree-vectorize -DUSE_ANDROID_LOGGING -DUSE_LIBHW_AOSP -Wno-implicit-function-declaration -Wno-return-mismatch -Wno-incompatible-pointer-types -Wno-int-conversion
WIREOS_FLUORIDE_LDFLAGS = -llog -Wl,--allow-multiple-definition
WIREOS_FLUORIDE_MAKE_OPTS += LDFLAGS="$(TARGET_LDFLAGS) -Wl,--allow-multiple-definition"
define WIREOS_FLUORIDE_USERS
	bluetooth 2904 bluetooth 2904 "*" - /bin/false anki,system Bluetooth user
endef

define WIREOS_FLUORIDE_INSTALL_EXTRA_TARGET_CMDS
	mkdir -p $(TARGET_DIR)/misc/bluetooth
	cd $(TARGET_DIR)/usr/lib && ln -sf libbluetoothdefault.so.0 bluetooth.default.so
	cd $(TARGET_DIR)/usr/lib && ln -sf libaudioa2dpdefault.so.0 audio.a2dp.default.so || true
	$(INSTALL) -D -m 0660 $(@D)/conf/bt_did.conf $(TARGET_DIR)/misc/bluetooth/bt_did.conf
	$(INSTALL) -D -m 0660 $(@D)/conf/bt_stack.conf $(TARGET_DIR)/misc/bluetooth/bt_stack.conf
	$(INSTALL) -D -m 0660 $(@D)/conf/iot_devlist.conf $(TARGET_DIR)/misc/bluetooth/iot_devlist.conf
endef
WIREOS_FLUORIDE_PERMISSIONS = \
	/misc/bluetooth d 750 2904 2904 - - - - - \
	/misc/bluetooth/bt_did.conf f 660 2904 2904 - - - - - \
	/misc/bluetooth/bt_stack.conf f 660 2904 2904 - - - - - \
	/misc/bluetooth/iot_devlist.conf f 660 2904 2904 - - - - -

WIREOS_FLUORIDE_POST_INSTALL_TARGET_HOOKS += WIREOS_FLUORIDE_INSTALL_EXTRA_TARGET_CMDS


define WIREOS_FLUORIDE_POST_RSYNC_HOOKS_CMDS
	find $(@D) -name Makefile.am -exec sed -i 's#\$${WORKSPACE}#$(WIREOS_SRC)#g; s#\$$\(WORKSPACE\)#$(WIREOS_SRC)#g; s#$${WORKSPACE}#$(WIREOS_SRC)#g' {} +
	mkdir -p $(@D)/m4
	mv $(@D)/osi/include/time.h $(@D)/osi/include/bt_osi_time.h 2>/dev/null || true
	sed -i 's|osi/include/time.h|osi/include/bt_osi_time.h|g; s|"time.h"|"bt_osi_time.h"|g' $(@D)/osi/src/time.c 2>/dev/null || true
	mkdir -p $(@D)/osi_shim/osi/include
	echo '#pragma once' > $(@D)/osi_shim/osi/include/time.h
	echo '#include "../../../osi/include/bt_osi_time.h"' >> $(@D)/osi_shim/osi/include/time.h
	grep -rl 'AM_CFLAGS' $(@D) --include=Makefile.am | xargs sed -i 's/AM_CFLAGS =/AM_CFLAGS = -D_GNU_SOURCE -D_DEFAULT_SOURCE/' 2>/dev/null || true
endef
WIREOS_FLUORIDE_POST_RSYNC_HOOKS += WIREOS_FLUORIDE_POST_RSYNC_HOOKS_CMDS

$(eval $(autotools-package))
