#!/bin/bash
# Battery mode: starts macOS with the RTX 3050 powered off. Undo with gpu-on.sh, or from Linux by copying
# EFI/OC/config.plist.nvidia over EFI/OC/Config.plist.
stop() { echo "STOP: $1"; echo "Nothing was changed."; exit 1; }
D="$(cd "$(dirname "$0")" && pwd)"; [ -d "$D/EFI/OC" ] || D="$D/.."   # next to the EFI folder, or in scripts/ beside it
O="$D/EFI/OC"
[ -s "$O/Config.plist" ] && [ -s "$O/config.plist.battery" ] && [ -s "$O/ACPI/SSDT-GPU-OFF.aml" ] || stop "a needed file is missing."
grep -q 'SSDT-GPU-OFF.aml' "$O/config.plist.battery" || stop "config.plist.battery is damaged."
# The whole config is swapped, so both files must carry the same serial numbers or the Mac would change identity.
smbios() { tr -d '\r' < "$1" | sed -n '/<key>Generic<\/key>/,/<\/dict>/p' | tr -d '[:space:]'; }
[ -n "$(smbios "$O/Config.plist")" ] && [ "$(smbios "$O/Config.plist")" = "$(smbios "$O/config.plist.battery")" ] || stop "copy your PlatformInfo > Generic values from Config.plist into config.plist.battery first."
grep -q 'SSDT-GPU-OFF.aml' "$O/Config.plist" && stop "battery mode is already on."
cp "$O/Config.plist" "$O/config.plist.nvidia" && cmp -s "$O/Config.plist" "$O/config.plist.nvidia" || stop "could not save the current config."
cp "$O/config.plist.battery" "$O/Config.plist" && sync && cmp -s "$O/config.plist.battery" "$O/Config.plist" && { echo "DONE: battery mode is ON. Unplug any external monitor and restart."; exit 0; }
cp "$O/config.plist.nvidia" "$O/Config.plist"; sync; echo "FAILED: the normal config was put back."; exit 1
