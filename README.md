# Warp Agent Kernel Makeout
Reproducible notes and workflow for building and testing a custom kernel boot image for Motorola XT2131-1 (`denver`) while keeping a safe rollback path to stock firmware.

## Scope
- Device target: Motorola XT2131-1 (`denver`, A/B slots)
- Baseline ROM target: stock Android 12 firmware line (`S2RE32.29-16-1-5-18`)
- Kernel baseline: `5.4.210-moto`
- Primary goal: produce a bootable custom `boot.img` candidate and validate safely before persistent flashing

## Safety first
- Bootloader unlock and kernel flashing can wipe data or brick a device.
- Always keep a known stock firmware package and a tested rollback process.
- Prefer non-destructive testing first:
  - `fastboot boot <image>` before any `fastboot flash`.

## Known-good build inputs
- Source tree:
  - `kernel-msm-denver-s2res32.29-16-1-15-1-2`
- Toolchain:
  - `clang-r383902b1` (clang 11.0.2)
- Output image:
  - `arch/arm64/boot/Image`

## Build workflow (reference)
```bash
TOOL=/path/to/clang-r383902b1
SRC=/path/to/kernel-msm-denver-s2res32.29-16-1-15-1-2
OUT=/path/to/out-denver-s2res32-clean

cd "$SRC"
PATH="$TOOL/bin:$PATH" make O="$OUT" ARCH=arm64 LLVM=1 LLVM_IAS=1 \
  CC=clang CC_COMPAT=arm-linux-gnueabi-gcc \
  CROSS_COMPILE=aarch64-linux-gnu- CROSS_COMPILE_COMPAT=arm-linux-gnueabi- \
  vendor/holi-qgki_defconfig

PATH="$TOOL/bin:$PATH" make O="$OUT" -j"$(nproc)" ARCH=arm64 LLVM=1 LLVM_IAS=1 \
  CC=clang CC_COMPAT=arm-linux-gnueabi-gcc \
  CROSS_COMPILE=aarch64-linux-gnu- CROSS_COMPILE_COMPAT=arm-linux-gnueabi- \
  Image
```

## Pack custom boot image from stock ramdisk/header
```bash
BUILT_IMG=/path/to/out-denver-s2res32-clean/arch/arm64/boot/Image
STOCK_BOOT=/path/to/stock-firmware-extracted/boot.img
OUT_BOOT=custom-candidate-boot.img
TMP="$(mktemp -d)"

unpack_bootimg --boot_img "$STOCK_BOOT" --out "$TMP"
mkbootimg \
  --kernel "$BUILT_IMG" \
  --ramdisk "$TMP/ramdisk" \
  --header_version 3 \
  --os_version 11.0.0 \
  --os_patch_level 2023-06 \
  --cmdline "" \
  --output "$OUT_BOOT"
```

## Verify embedded kernel identity
```bash
TMP2="$(mktemp -d)"
unpack_bootimg --boot_img custom-candidate-boot.img --out "$TMP2"
sha256sum "$TMP2/kernel" /path/to/out-denver-s2res32-clean/arch/arm64/boot/Image
strings -a "$TMP2/kernel" | grep -m1 "Linux version"
```

## Test flow
1. Reboot to bootloader and verify fastboot visibility.
2. Non-destructive boot:
   - `fastboot boot custom-candidate-boot.img`
3. After Android boots, confirm runtime kernel:
   - `adb shell uname -r`
   - `adb shell cat /proc/version`
4. Only then consider persistent flash:
   - `fastboot flash boot_a custom-candidate-boot.img`
   - `fastboot flash boot_b custom-candidate-boot.img`

## Recovery / rollback
- If boot fails or loops, restore stock boot chain (`boot`, `vendor_boot`, `dtbo`) on both slots.
- For full reset, use complete stock firmware restore flow (includes userdata wipe).

## Current repo status
This repository currently tracks the project README/workflow documentation. Build artifacts and flashing scripts are maintained locally in the working environment.
