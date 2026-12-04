#!/usr/bin/env bash
# Build the unicorn firmware device tree (the one appended to boot.img).
#
# The board DTS is dts/unicorn.dts; it includes the SoC DTSI from the pinned
# public SM8475 feed, which `unixnu fetch` leaves under
# <UniXNU>/out/feeds/UniXNU-sm8475-common-*/dts.
#
# Output: build/unicorn/unicorn.dtb (git-ignored).
#
# Environment overrides (use a local checkout instead of the fetched feed):
#   UNIXNU_SOC_DTS   directory that holds sm8475.dtsi
#   UNIXNU_DTC       dtc binary (default: dtc on PATH)
set -euo pipefail
DEVICE=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
DTC=${UNIXNU_DTC:-dtc}
OUT=$DEVICE/build/unicorn

command -v "$DTC" >/dev/null || { echo "missing tool: dtc" >&2; exit 1; }

if [ -z "${UNIXNU_SOC_DTS:-}" ]; then
  UNIXNU=$(python3 - "$DEVICE/board.toml" <<'PY'
import sys, tomllib
print(tomllib.load(open(sys.argv[1], 'rb')).get('package', {}).get('unixnu', ''))
PY
)
  case "$UNIXNU" in
    /*) ROOT=$UNIXNU ;;
    *)  ROOT=$(cd "$DEVICE/$UNIXNU" && pwd) ;;
  esac
  UNIXNU_SOC_DTS=$(ls -d "$ROOT"/out/feeds/UniXNU-sm8475-common-*/dts 2>/dev/null | head -1)
fi
[ -n "${UNIXNU_SOC_DTS:-}" ] && [ -f "$UNIXNU_SOC_DTS/sm8475.dtsi" ] ||
  { echo "no sm8475.dtsi: set UNIXNU_SOC_DTS or run unixnu fetch for the soc feed" >&2; exit 1; }

mkdir -p "$OUT"
"$DTC" -I dts -O dtb -i "$UNIXNU_SOC_DTS" -o "$OUT/unicorn.dtb" "$DEVICE/dts/unicorn.dts"
echo "== $OUT/unicorn.dtb $(wc -c < "$OUT/unicorn.dtb") bytes"
