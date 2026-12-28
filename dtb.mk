#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

MKDTBOIMG := $(HOST_OUT_EXECUTABLES)/mkdtboimg$(HOST_EXECUTABLE_SUFFIX)

$(DTB_OUT):
	mkdir -p $(DTB_OUT)

$(INSTALLED_DTBIMAGE_TARGET): $(DTC) $(DTB_OUT) $(MKDTBOIMG) $(BOARD_DTB_CFG)
	@echo "Building diff=0 DT_TABLE dtb.img"
	$(hide) find $(DTB_OUT)/arch/$(KERNEL_ARCH)/boot/dts -type f -name "*.dtb" | xargs rm -f
	$(call make-kernel-config,$(DTB_OUT),$(ALL_KERNEL_DEFCONFIG_SRCS))
	$(call make-dtb-target,$(TARGET_KERNEL_DTB))
	$(MKDTBOIMG) cfg_create $@ $(BOARD_DTB_CFG) -d $(DTB_OUT)/arch/$(KERNEL_ARCH)/boot/dts
	python3 -c 'import struct, sys; p = sys.argv[1]; b = open(p, "rb").read(); m, t = struct.unpack(">II", b[:8]); assert m == 0xd7b7ab1e and 64 < t <= len(b); open(p, "wb").write(b[:t])' $@
	$(hide) touch -c $(DTB_OUT)
