#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MAKEFILE_PATH="${ROOT_DIR}/Makefile"
CONFIG_PATH_DEFAULT="${ROOT_DIR}/configs/denver.env.mk"

CONFIG_PATH="${CONFIG_PATH:-${CONFIG_PATH_DEFAULT}}"
USE_CONFIG=1

usage() {
  cat <<'EOF'
Usage: scripts/pack_boot.sh [--no-config] [--config /path/to/env.mk] [make variable overrides...]

Examples:
  scripts/pack_boot.sh
  scripts/pack_boot.sh --config ./configs/denver.env.mk STOCK_BOOT_IMG=/tmp/boot.img
  scripts/pack_boot.sh --no-config PACKED_BOOT_IMG=./artifacts/test.img
EOF
}

while (($#)); do
  case "$1" in
    --no-config)
      USE_CONFIG=0
      shift
      ;;
    --config)
      CONFIG_PATH="${2:-}"
      if [[ -z "${CONFIG_PATH}" ]]; then
        echo "Missing value for --config"
        usage
        exit 1
      fi
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      break
      ;;
  esac
done

MAKE_ARGS=(-f "${MAKEFILE_PATH}")
if [[ "${USE_CONFIG}" -eq 1 && -f "${CONFIG_PATH}" ]]; then
  MAKE_ARGS+=(-f "${CONFIG_PATH}")
  echo "Using config file: ${CONFIG_PATH}"
elif [[ "${USE_CONFIG}" -eq 1 ]]; then
  echo "Config file not found, continuing without it: ${CONFIG_PATH}"
fi

cd "${ROOT_DIR}"
make "${MAKE_ARGS[@]}" init-dirs check-env pack-boot verify "$@"
