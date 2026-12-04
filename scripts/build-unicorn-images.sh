#!/usr/bin/env bash
# Assemble the unicorn payload and boot image from an already built kernel.
#
#   1. dts/unicorn.dts -> build/unicorn/unicorn.dtb            (scripts/build-unicorn-dtb.sh)
#   2. kernel.macho   -> payload/payload.img + kernel.macho.adt (unixnu build payload)
#   3. BootShim + FD + payload -> boot/boot.img                 (unixnu bootimg)
#
# The kernel comes from a macOS/Xcode build (CI) or a Mac; this script never
# builds it. The firmware volume is an input: there is no unicorn platform
# package yet, so the only available FD is the experimental one built from
# mondrianPkg with FD_BASE=0xA7400000 (see board.toml [firmware]).
#
# Nothing here is flashed. The boot image is for "fastboot boot" only and the
# firmware in it is not a unicorn firmware.
#
# usage: scripts/build-unicorn-images.sh FD [--kernel FILE]
#   FD       firmware volume (SILICIUM_UEFI.fd)
#   --kernel prelinked kernel.macho (default: the output of "unixnu build kernel")
#
# Environment: UNIXNU_DIR (UniXNU checkout, default: board.toml [package] unixnu),
#              PATH must carry dtc, mtools, clang, llvm-objcopy and llvm-nm.
set -euo pipefail
DEVICE=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
FD=${1:?usage: build-unicorn-images.sh FD [--kernel FILE]}
shift
KERNEL=
while [ $# -gt 0 ]; do
  case "$1" in
    --kernel) KERNEL=$2; shift 2 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done

UNIXNU=$(python3 - "$DEVICE/board.toml" <<'PY'
import sys, tomllib
print(tomllib.load(open(sys.argv[1], 'rb')).get('package', {}).get('unixnu', ''))
PY
)
case "$UNIXNU" in /*) ROOT=$UNIXNU ;; *) ROOT=$(cd "$DEVICE/$UNIXNU" && pwd) ;; esac
OUT=$ROOT/out/unicorn/ios-27.0.1-24A446/unicorn_ios27
UEFI=${UNIXNU_UEFI:-$ROOT/../uefi-sheng}

[ -f "$FD" ] || { echo "FD not found: $FD" >&2; exit 1; }

echo "== device tree"
"$DEVICE/scripts/build-unicorn-dtb.sh"

if [ -n "$KERNEL" ]; then
  mkdir -p "$OUT/kernel"
  install -m 0644 "$KERNEL" "$OUT/kernel/kernel.macho"
fi
[ -f "$OUT/kernel/kernel.macho" ] || { echo "no kernel: run unixnu build kernel or pass --kernel FILE" >&2; exit 1; }

echo "== payload"
( cd "$ROOT" && ./unixnu build payload -D "$DEVICE" )

echo "== boot image"
( cd "$ROOT" && ./unixnu bootimg -D "$DEVICE" --uefi "$UEFI" --fd "$FD" --dtb "$DEVICE/build/unicorn/unicorn.dtb" )

echo
echo "payload  $OUT/payload/payload.img"
echo "boot     $OUT/boot/boot.img"
echo "report   $OUT/boot/boot.json"
