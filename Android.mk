#
# Copyright (C) 2024 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := $(call my-dir)

ifneq ($(filter stanford victoria,$(TARGET_DEVICE)),)

include $(call all-makefiles-under,$(LOCAL_PATH))

include $(CLEAR_VARS)

FIRMWARE_MOUNT_POINT := $(TARGET_OUT_VENDOR)/modem/modem_fw
$(FIRMWARE_MOUNT_POINT): $(LOCAL_INSTALLED_MODULE)
	@echo "Creating $(FIRMWARE_MOUNT_POINT)"
	@mkdir -p $(TARGET_OUT_VENDOR)/modem/modem_fw

ALL_DEFAULT_INSTALLED_MODULES += $(FIRMWARE_MOUNT_POINT)

EGL_LIBS := hw/vulkan.hi3660.so

EGL_32_SYMLINKS := $(addprefix $(TARGET_OUT_VENDOR)/lib/,$(EGL_LIBS))
$(EGL_32_SYMLINKS): $(LOCAL_INSTALLED_MODULE)
	@echo "EGL 32 lib link: $@"
	@mkdir -p $(dir $@)
	@rm -rf $@
	$(hide) ln -sf /vendor/lib/egl/libGLES_mali.so $@

EGL_64_SYMLINKS := $(addprefix $(TARGET_OUT_VENDOR)/lib64/,$(EGL_LIBS))
$(EGL_64_SYMLINKS): $(LOCAL_INSTALLED_MODULE)
	@echo "EGL 64 lib link: $@"
	@mkdir -p $(dir $@)
	@rm -rf $@
	$(hide) ln -sf /vendor/lib64/egl/libGLES_mali.so $@

ALL_DEFAULT_INSTALLED_MODULES += $(EGL_32_SYMLINKS) $(EGL_64_SYMLINKS)

# Preserve the .bin build outputs; image packaging still depends on them.
NATIVE_PACKAGES_FIXUP := $(TARGET_OUT_VENDOR)/etc/native_packages.xml
$(NATIVE_PACKAGES_FIXUP): $(TARGET_OUT_VENDOR)/etc/native_packages.bin
	@echo "Copy vendor native_packages.bin to native_packages.xml"
	$(hide) cp $< $@

SYSTEM_NATIVE_PACKAGES_FIXUP := $(PRODUCT_OUT)/system/etc/native_packages.xml
$(SYSTEM_NATIVE_PACKAGES_FIXUP): $(PRODUCT_OUT)/system/etc/native_packages.bin
	@echo "Copy system native_packages.bin to native_packages.xml"
	$(hide) cp $< $@

ALL_DEFAULT_INSTALLED_MODULES += $(NATIVE_PACKAGES_FIXUP) $(SYSTEM_NATIVE_PACKAGES_FIXUP)

ifeq ($(AB_OTA_UPDATER),false)

# Android 17 no longer installs these non-A/B vendor files automatically.
# Use separate inputs so vendor image generation cannot depend on target-files.
HUAWEI_RECOVERY_INSTALL_DIR := $(call intermediates-dir-for,PACKAGING,huawei_recovery_install)
HUAWEI_RECOVERY_INSTALL_IMAGE := $(TARGET_OUT_VENDOR)/etc/recovery.img
HUAWEI_RECOVERY_INSTALL_SCRIPT := $(TARGET_OUT_VENDOR)/bin/install-recovery.sh

$(HUAWEI_RECOVERY_INSTALL_IMAGE): PRIVATE_RECOVERY_INSTALL_DIR := $(HUAWEI_RECOVERY_INSTALL_DIR)
$(HUAWEI_RECOVERY_INSTALL_IMAGE): .KATI_IMPLICIT_OUTPUTS := $(HUAWEI_RECOVERY_INSTALL_SCRIPT)
$(HUAWEI_RECOVERY_INSTALL_IMAGE): \
    $(PRODUCT_OUT)/boot.img \
    $(PRODUCT_OUT)/recovery.img \
    $(PRODUCT_OUT)/misc_info.txt \
    $(TARGET_RECOVERY_FSTAB) \
    $(MAKE_RECOVERY_PATCH)
	@echo "Generate Huawei recovery install files"
	$(hide) mkdir -p $(PRIVATE_RECOVERY_INSTALL_DIR)/META \
	    $(PRIVATE_RECOVERY_INSTALL_DIR)/BOOTABLE_IMAGES \
	    $(PRIVATE_RECOVERY_INSTALL_DIR)/RECOVERY/RAMDISK/system/etc \
	    $(PRIVATE_RECOVERY_INSTALL_DIR)/VENDOR/etc \
	    $(PRIVATE_RECOVERY_INSTALL_DIR)/VENDOR/bin \
	    $(dir $@) $(TARGET_OUT_VENDOR)/bin
	$(hide) cp $(PRODUCT_OUT)/misc_info.txt $(PRIVATE_RECOVERY_INSTALL_DIR)/META/misc_info.txt
	$(hide) cp $(PRODUCT_OUT)/boot.img $(PRIVATE_RECOVERY_INSTALL_DIR)/BOOTABLE_IMAGES/boot.img
	$(hide) cp $(PRODUCT_OUT)/recovery.img $(PRIVATE_RECOVERY_INSTALL_DIR)/BOOTABLE_IMAGES/recovery.img
	$(hide) cp $(TARGET_RECOVERY_FSTAB) $(PRIVATE_RECOVERY_INSTALL_DIR)/RECOVERY/RAMDISK/system/etc/recovery.fstab
	$(hide) $(MAKE_RECOVERY_PATCH) -p $(HOST_OUT) $(PRIVATE_RECOVERY_INSTALL_DIR) $(PRIVATE_RECOVERY_INSTALL_DIR)
	$(hide) cp $(PRIVATE_RECOVERY_INSTALL_DIR)/VENDOR/etc/recovery.img $@
	$(hide) cp $(PRIVATE_RECOVERY_INSTALL_DIR)/VENDOR/bin/install-recovery.sh $(TARGET_OUT_VENDOR)/bin/install-recovery.sh
	$(hide) chmod 0755 $(TARGET_OUT_VENDOR)/bin/install-recovery.sh

ALL_DEFAULT_INSTALLED_MODULES += $(HUAWEI_RECOVERY_INSTALL_IMAGE) $(HUAWEI_RECOVERY_INSTALL_SCRIPT)

endif

endif
