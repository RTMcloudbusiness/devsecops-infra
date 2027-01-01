#!/usr/bin/env bash
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

found=0

# Zástupné texty, ktoré treba nahradiť (SHA, verzie)
if grep -rnE '<(SHA|verzia|tvoja verzia|tvoj SHA)>|X\.Y\.Z' \
     --exclude-dir=.terraform --exclude-dir=.ansible \
     .github packer ansible terraform scripts/setup.sh; then
  found=1
fi

# Nenastavené hodnoty v defaults rolí (CHANGE_ME na konci riadku za dvojbodkou)
if grep -rnE ':[[:space:]]*CHANGE_ME[[:space:]]*$' ansible; then
  found=1
fi

if [ "$found" -ne 0 ]; then
  echo "Nahraď zástupné hodnoty vyššie reálnymi." >&2
  exit 1
fi
echo "Žiadne zástupné hodnoty."
