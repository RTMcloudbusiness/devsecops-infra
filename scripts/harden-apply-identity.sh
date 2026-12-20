#!/usr/bin/env bash
set -euo pipefail

: "${APPLY_CLIENT_ID:?nastav APPLY_CLIENT_ID (AZURE_APPLY_CLIENT_ID z dňa 1)}"
SUB_ID=$(az account show --query id -o tsv)
SCOPE="/subscriptions/${SUB_ID}"
OID=$(az ad sp show --id "$APPLY_CLIENT_ID" --query id -o tsv)

# Povolené roly (GUID zisťujeme dynamicky, nie z pamäte)
ROLES=(
  "AcrPull"
  "Key Vault Secrets User"
  "Azure Kubernetes Service RBAC Cluster Admin"
  "Azure Kubernetes Service RBAC Reader"
  "Azure Kubernetes Service Cluster User Role"
)
IDS=""
for r in "${ROLES[@]}"; do
  id=$(az role definition list --name "$r" --query "[0].name" -o tsv)
  [ -n "$id" ] || { echo "Rola nenájdená: $r"; exit 1; }
  IDS="${IDS:+$IDS, }$id"
done

COND="((!(ActionMatches{'Microsoft.Authorization/roleAssignments/write'})) OR (@Request[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {${IDS}})) AND ((!(ActionMatches{'Microsoft.Authorization/roleAssignments/delete'})) OR (@Resource[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {${IDS}}))"

echo ">>> Odoberám neobmedzenú RBAC Administrator rolu"
az role assignment delete --assignee "$OID" \
  --role "Role Based Access Control Administrator" --scope "$SCOPE" || true

echo ">>> Pridávam RBAC Administrator s podmienkou"
az role assignment create --assignee-object-id "$OID" --assignee-principal-type ServicePrincipal \
  --role "Role Based Access Control Administrator" --scope "$SCOPE" \
  --condition "$COND" --condition-version "2.0" -o none

echo ">>> Resource Policy Contributor"
az role assignment create --assignee-object-id "$OID" --assignee-principal-type ServicePrincipal \
  --role "Resource Policy Contributor" --scope "$SCOPE" -o none

az role assignment list --assignee "$OID" --scope "$SCOPE" \
  --query "[].{rola:roleDefinitionName,podmienka:condition!=null}" -o table
