#!/usr/bin/env bash
set -euo pipefail
RG="rg-dsolab-buildhost"; VM="vm-dsolab-buildhost"; BAS="bas-dsolab-buildhost"
PORT="${1:-22}"; LOCAL="${2:-2222}"

VM_ID=$(az vm show -g "$RG" -n "$VM" --query id -o tsv)
echo ">>> tunel 127.0.0.1:${LOCAL} -> ${VM}:${PORT} (Ctrl+C ukončí)"
exec az network bastion tunnel --name "$BAS" --resource-group "$RG" \
  --target-resource-id "$VM_ID" --resource-port "$PORT" --port "$LOCAL"
