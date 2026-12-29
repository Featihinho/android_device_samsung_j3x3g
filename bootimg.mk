# Copyright (C) 2026 ReQo (SM-J320H / j3x3g)
# Samsung SC8830 DHTB-signed recovery.img + Odin recovery.tar builder

J3X3G_MKBOOTIMG := vendor/recovery/tools/mkbootimg
J3X3G_DHTB_SIGNER := device/samsung/j3x3g/dhtb_sign.py
J3X3G_DHTB_HEADER := device/samsung/j3x3g/prebuilt/dhtb_header.bin
J3X3G_DT_IMAGE := device/samsung/j3x3g/prebuilt/dt.img
J3X3G_ODIN_TAR := $(PRODUCT_OUT)/recovery.tar

$(INSTALLED_RECOVERYIMAGE_TARGET): $(J3X3G_MKBOOTIMG) $(recovery_ramdisk) $(recovery_kernel) $(J3X3G_DT_IMAGE) $(J3X3G_DHTB_SIGNER) $(J3X3G_DHTB_HEADER)
	@echo "----- Building raw ANDROID! v0+DT recovery image (j3x3g) -----"
	$(hide) rm -f $@ $@.raw $@.ramdisk $(J3X3G_ODIN_TAR)
	$(hide) /usr/bin/lzma -d -c $(recovery_ramdisk) | /usr/bin/lzma -9 -c > $@.ramdisk
	$(hide) $(J3X3G_MKBOOTIMG) \
	    --kernel $(recovery_kernel) \
	    --ramdisk $@.ramdisk \
	    --dt $(J3X3G_DT_IMAGE) \
	    --base $(BOARD_KERNEL_BASE) \
	    --kernel_offset 0x00008000 \
	    --ramdisk_offset 0x01000000 \
	    --second_offset 0x00f00000 \
	    --tags_offset 0x00000100 \
	    --pagesize $(BOARD_KERNEL_PAGESIZE) \
	    --cmdline "$(BOARD_KERNEL_CMDLINE)" \
	    --output $@.raw
	$(hide) rm -f $@.ramdisk
	@echo "----- Signing recovery image with Samsung DHTB + 660B zero sig slot -----"
	$(hide) python3 $(J3X3G_DHTB_SIGNER) $@.raw $(J3X3G_DHTB_HEADER) $@ $(BOARD_RECOVERYIMAGE_PARTITION_SIZE)
	$(hide) rm -f $@.raw
	$(hide) $(call assert-max-image-size,$@,$(BOARD_RECOVERYIMAGE_PARTITION_SIZE))
	$(hide) /bin/tar -C $(PRODUCT_OUT) -H ustar -c recovery.img > $(J3X3G_ODIN_TAR)
	@echo "----- Made DHTB recovery image: $@ and Odin tar: $(J3X3G_ODIN_TAR) -----"
