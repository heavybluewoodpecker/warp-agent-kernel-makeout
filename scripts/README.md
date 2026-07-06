# scripts
Helper scripts for build, packaging, validation, and flashing.

## Included wrappers
- `build.sh`: runs `init-dirs`, `check-env`, `configure`, `build-image`
- `pack_boot.sh`: runs `init-dirs`, `check-env`, `pack-boot`, `verify`

Both wrappers can load an optional override file:
- default: `configs/denver.env.mk` (if present)
- custom: `--config /path/to/file.mk`
- disable: `--no-config`
