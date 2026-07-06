# Warp Agent Kernel Makeout
Build and packaging workflow for Motorola XT2131-1 (`denver`) kernel development, with a repeatable path from kernel compile to custom `boot.img` generation and validation.

## Goal
- Build a kernel `Image` for `denver`
- Repack a boot image with stock ramdisk/header metadata
- Verify kernel identity before any persistent flash

## Safety
- Kernel flashing can soft-brick devices and may wipe data.
- Keep a stock firmware restore path ready at all times.
- Use `fastboot boot <image>` (non-persistent) before `fastboot flash`.

## Project layout
```text
.
├── Makefile
├── artifacts/              # generated boot images
├── build/
│   └── stock/              # stock boot.img input
├── configs/
│   ├── denver.env.mk.example
│   └── README.md
├── logs/
├── out/                    # generated kernel build output
├── scripts/
│   ├── build.sh
│   ├── pack_boot.sh
│   └── README.md
└── src/                    # kernel source checkout location
```

## Prerequisites
- `make`
- `clang` toolchain (example: `clang-r383902b1`)
- `unpack_bootimg`
- `mkbootimg`
- Optional runtime validation tools: `adb`, `fastboot`

## Configuration
Use a local override file so paths and toolchain settings stay out of commits.

1. Copy `configs/denver.env.mk.example` to `configs/denver.env.mk`
2. Set at minimum:
   - `KERNEL_SRC`
   - `OUT_DIR`
   - `TOOLCHAIN_BIN`
   - `DEFCONFIG`

The wrapper scripts auto-load `configs/denver.env.mk` if present.

## Build workflow (recommended wrappers)
### 1) Configure + build kernel image
```bash
scripts/build.sh
```

This runs:
- `make init-dirs`
- `make check-env`
- `make configure`
- `make build-image`

### 2) Pack boot image + verify
Place a stock boot image at `build/stock/boot.img` (or override `STOCK_BOOT_IMG`), then run:

```bash
scripts/pack_boot.sh
```

This runs:
- `make init-dirs`
- `make check-env`
- `make pack-boot`
- `make verify`

Output boot image default:
- `artifacts/custom-candidate-boot.img`

## Direct Makefile usage
```bash
make help
make init-dirs
make check-env
make configure
make build-image
make pack-boot
make verify
```

## Common overrides
### Use a custom config file
```bash
scripts/build.sh --config /path/to/denver.env.mk
scripts/pack_boot.sh --config /path/to/denver.env.mk
```

### Run without config file
```bash
scripts/build.sh --no-config KERNEL_SRC=/path/to/src TOOLCHAIN_BIN=/path/to/clang/bin
scripts/pack_boot.sh --no-config STOCK_BOOT_IMG=/path/to/boot.img
```

### Add a local kernel version suffix
```bash
scripts/build.sh LOCALVERSION=-ozdiag1
```

## Verification checklist
After packaging:
- Confirm `make verify` outputs hash + `Linux version` string from the built kernel.
- Optionally inspect runtime after non-persistent boot:
  - `fastboot boot artifacts/custom-candidate-boot.img`
  - `adb shell uname -r`
  - `adb shell cat /proc/version`

## Notes
- This repository provides workflow/scaffolding and scripts.
- Device-specific flashing/recovery operations should be executed cautiously and only after validation.
