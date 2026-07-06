# Basic kernel build scaffold for XT2131-1 / denver workflows.

SHELL := /bin/bash

PROJECT_ROOT := $(abspath .)
KERNEL_SRC ?= $(PROJECT_ROOT)/src/kernel-msm-denver-s2res32
OUT_DIR ?= $(PROJECT_ROOT)/out/denver
ARTIFACTS_DIR ?= $(PROJECT_ROOT)/artifacts
STOCK_BOOT_IMG ?= $(PROJECT_ROOT)/build/stock/boot.img
PACKED_BOOT_IMG ?= $(ARTIFACTS_DIR)/custom-candidate-boot.img
KERNEL_IMAGE ?= $(OUT_DIR)/arch/arm64/boot/Image

TOOLCHAIN_BIN ?=
CC ?= clang
DEFCONFIG ?= vendor/holi-qgki_defconfig
JOBS ?= $(shell nproc)
LOCALVERSION ?=

.PHONY: help init-dirs check-env configure build-image pack-boot verify clean

help:
	@echo "Kernel build scaffold targets:"
	@echo "  make init-dirs      - create standard project layout"
	@echo "  make check-env      - print and validate key paths/tools"
	@echo "  make configure      - run defconfig in KERNEL_SRC"
	@echo "  make build-image    - build kernel Image"
	@echo "  make pack-boot      - repack boot image using stock ramdisk/header"
	@echo "  make verify         - print image checksums and embedded Linux version"
	@echo "  make clean          - remove generated out/artifacts contents"

init-dirs:
	@mkdir -p $(PROJECT_ROOT)/src
	@mkdir -p $(PROJECT_ROOT)/configs
	@mkdir -p $(PROJECT_ROOT)/scripts
	@mkdir -p $(PROJECT_ROOT)/build/stock
	@mkdir -p $(OUT_DIR)
	@mkdir -p $(ARTIFACTS_DIR)
	@mkdir -p $(PROJECT_ROOT)/logs
	@echo "Initialized project directories."

check-env:
	@echo "PROJECT_ROOT=$(PROJECT_ROOT)"
	@echo "KERNEL_SRC=$(KERNEL_SRC)"
	@echo "OUT_DIR=$(OUT_DIR)"
	@echo "ARTIFACTS_DIR=$(ARTIFACTS_DIR)"
	@echo "DEFCONFIG=$(DEFCONFIG)"
	@echo "TOOLCHAIN_BIN=$(TOOLCHAIN_BIN)"
	@command -v unpack_bootimg >/dev/null || (echo "Missing tool: unpack_bootimg" && exit 1)
	@command -v mkbootimg >/dev/null || (echo "Missing tool: mkbootimg" && exit 1)
	@if [ -n "$(TOOLCHAIN_BIN)" ]; then \
		test -x "$(TOOLCHAIN_BIN)/clang" || (echo "clang not found in TOOLCHAIN_BIN" && exit 1); \
		test -x "$(TOOLCHAIN_BIN)/ld.lld" || (echo "ld.lld not found in TOOLCHAIN_BIN" && exit 1); \
	fi
	@echo "Environment check complete."

configure: init-dirs
	@test -d "$(KERNEL_SRC)" || (echo "Missing kernel source directory: $(KERNEL_SRC)" && exit 1)
	PATH="$(TOOLCHAIN_BIN):$$PATH" \
	make -C "$(KERNEL_SRC)" O="$(OUT_DIR)" ARCH=arm64 LLVM=1 LLVM_IAS=1 \
		CC="$(CC)" "$(DEFCONFIG)"

build-image: init-dirs
	@test -d "$(KERNEL_SRC)" || (echo "Missing kernel source directory: $(KERNEL_SRC)" && exit 1)
	PATH="$(TOOLCHAIN_BIN):$$PATH" \
	make -C "$(KERNEL_SRC)" O="$(OUT_DIR)" ARCH=arm64 LLVM=1 LLVM_IAS=1 \
		CC="$(CC)" LOCALVERSION="$(LOCALVERSION)" -j"$(JOBS)" Image
	@test -f "$(KERNEL_IMAGE)" || (echo "Kernel Image not produced: $(KERNEL_IMAGE)" && exit 1)
	@echo "Built kernel image: $(KERNEL_IMAGE)"

pack-boot: init-dirs
	@test -f "$(KERNEL_IMAGE)" || (echo "Missing kernel image: $(KERNEL_IMAGE). Run make build-image first." && exit 1)
	@test -f "$(STOCK_BOOT_IMG)" || (echo "Missing stock boot image: $(STOCK_BOOT_IMG)" && exit 1)
	@tmp_dir="$$(mktemp -d)"; \
		unpack_bootimg --boot_img "$(STOCK_BOOT_IMG)" --out "$$tmp_dir" >/dev/null; \
		mkbootimg \
			--kernel "$(KERNEL_IMAGE)" \
			--ramdisk "$$tmp_dir/ramdisk" \
			--header_version 3 \
			--os_version 11.0.0 \
			--os_patch_level 2023-06 \
			--cmdline "" \
			--output "$(PACKED_BOOT_IMG)"; \
		rm -rf "$$tmp_dir"
	@echo "Packed boot image: $(PACKED_BOOT_IMG)"

verify:
	@test -f "$(KERNEL_IMAGE)" || (echo "Missing kernel image: $(KERNEL_IMAGE)" && exit 1)
	@sha256sum "$(KERNEL_IMAGE)"
	@strings -a "$(KERNEL_IMAGE)" | grep -m1 "Linux version" || true
	@if [ -f "$(PACKED_BOOT_IMG)" ]; then \
		echo "Packed boot image:"; \
		sha256sum "$(PACKED_BOOT_IMG)"; \
	fi

clean:
	@rm -rf "$(OUT_DIR)"/*
	@rm -rf "$(ARTIFACTS_DIR)"/*
	@echo "Cleaned generated output in out/ and artifacts/."
