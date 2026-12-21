#!/usr/bin/env bash
set -euo pipefail
LOC="${1:-eastus}"
CANDIDATES=(
  Standard_D2ds_v5 Standard_D2ads_v5 Standard_D2d_v5
  Standard_D2s_v5 Standard_D2as_v5
  Standard_D2s_v3 Standard_D2ds_v4 Standard_D2s_v4
  Standard_DS2_v2 Standard_B2ms Standard_B2s_v2
)

USAGE=$(az vm list-usage -l "$LOC" -o json)
printf "%-20s %-22s %5s %5s %6s %-9s %s\n" SIZE FAMILY LIMIT USED MEM_GB EPHEMERAL RESTRICTIONS

for s in "${CANDIDATES[@]}"; do
  info=$(az vm list-skus -l "$LOC" --size "$s" --resource-type virtualMachines -o json)
  if [ "$(echo "$info" | jq length)" -eq 0 ]; then
    printf "%-20s nedostupná v %s\n" "$s" "$LOC"; continue
  fi
  fam=$(echo "$info"   | jq -r '.[0].family')
  mem=$(echo "$info"   | jq -r '[.[0].capabilities[]? | select(.name=="MemoryGB") | .value][0] // "?"')
  eph=$(echo "$info"   | jq -r '[.[0].capabilities[]? | select(.name=="EphemeralOSDiskSupported") | .value][0] // "False"')
  restr=$(echo "$info" | jq -r '[.[0].restrictions[]?.reasonCode] | join(",")')
  lim=$(echo "$USAGE"  | jq -r --arg f "$fam" '[.[] | select(.name.value==$f) | .limit][0] // "n/a"')
  used=$(echo "$USAGE" | jq -r --arg f "$fam" '[.[] | select(.name.value==$f) | .currentValue][0] // "n/a"')
  printf "%-20s %-22s %5s %5s %6s %-9s %s\n" "$s" "$fam" "$lim" "$used" "$mem" "$eph" "${restr:--}"
done

echo
echo "Celkový regionálny limit a Spot:"
echo "$USAGE" | jq -r '.[] | select(.name.value=="cores" or .name.value=="lowPriorityCores") | "\(.name.value): \(.currentValue)/\(.limit)"'
