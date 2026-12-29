#!/bin/bash
# Leaves battery mode: puts back the config saved by gpu-off.sh, so the RTX 3050 works again.
stop() { echo "STOP: $1"; echo "Nothing was changed."; exit 1; }
D="$(cd "$(dirname "$0")" && pwd)"; [ -d "$D/EFI/OC" ] || D="$D/.."   # next to the EFI folder, or in scripts/ beside it
O="$D/EFI/OC"
grep -q 'SSDT-GPU-OFF.aml' "$O/Config.plist" || stop "battery mode is not on."
[ -s "$O/config.plist.nvidia" ] && ! grep -q 'SSDT-GPU-OFF.aml' "$O/config.plist.nvidia" || stop "the saved normal config is missing or damaged."
cp "$O/config.plist.nvidia" "$O/Config.plist" && sync && cmp -s "$O/config.plist.nvidia" "$O/Config.plist" && { echo "DONE: battery mode is OFF. Restart to use the RTX 3050."; exit 0; }
echo "FAILED: could not write the config. Do not restart; run this again."; exit 1
