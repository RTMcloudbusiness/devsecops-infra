#!/usr/bin/env bash
set -euo pipefail
VERSION="${1:?použitie: $0 <verzia, napr. 1.0.3>}"
SUB=$(az account show --query id -o tsv)
RG="rg-dsolab-imagetest"
IMG="/subscriptions/${SUB}/resourceGroups/rg-dsolab-foundation/providers/Microsoft.Compute/galleries/gal_dsolab/images/ubuntu-24-04-hardened/versions/${VERSION}"

[ "${KEEP:-0}" = "1" ] || trap 'echo ">>> upratujem"; az group delete -n "$RG" --yes --no-wait' EXIT

az group create -n "$RG" -l eastus -o none \
  --tags project=dsolab env=dev owner="$(whoami)" ttl=1d layer=test
az vm create -g "$RG" -n vm-imgtest --image "$IMG" --size Standard_D2s_v4 \
  --admin-username azureuser --ssh-key-values ~/.ssh/id_ed25519.pub \
  --public-ip-address "" --nsg-rule NONE -o none

az vm run-command invoke -g "$RG" -n vm-imgtest --command-id RunShellScript \
  --scripts @packer/scripts/assert.sh --query "value[0].message" -o tsv | tee /tmp/assert.out
if grep -q "FAIL" /tmp/assert.out; then echo "SMOKE TEST: FAIL"; exit 1; fi
echo "SMOKE TEST: OK"
