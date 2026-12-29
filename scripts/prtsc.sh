#!/bin/bash
# Makes PrtSc act like Control+Shift+Command+4: select an area, copied to the clipboard.
# Run in macOS Terminal WITHOUT sudo: bash scripts/prtsc.sh
[ "$(id -u)" != 0 ] || { echo "STOP: run it without sudo. Nothing was changed."; exit 1; }
echo "Press PrtSc once now (you have 15 seconds)."
KEY=
if IFS= read -rsn1 -t 15 KEY; then
  # The rest of the key's code arrives together with the first byte.
  while IFS= read -rsn1 -t 1 C; do KEY=$KEY$C; done
fi
# Terminal sends ESC [ 2 5 ~ for F13, which is what PrtSc should arrive as.
if [ "$KEY" != $'\033[25~' ]; then
  echo "STOP: PrtSc did not arrive as F13. Nothing was changed."
  printf 'Received: '; printf '%s' "$KEY" | od -An -tx1; echo
  echo "If a screenshot started instead, PrtSc is already set in Keyboard Shortcuts."
  exit 1
fi
# 31 = copy picture of selected area; 105 = F13; 8388608 = the function-key flag.
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 31 '<dict><key>enabled</key><true/><key>value</key><dict><key>parameters</key><array><integer>65535</integer><integer>105</integer><integer>8388608</integer></array><key>type</key><string>standard</string></dict></dict>' || { echo "STOP: macOS refused the change."; exit 1; }
/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u 2>/dev/null
echo "DONE. Press PrtSc, drag over an area, then paste with Command+V."
echo "If nothing happens, log out and back in once."
