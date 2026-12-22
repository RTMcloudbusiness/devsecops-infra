#!/usr/bin/env bash
set -euo pipefail

LOCATION="germanywestcentral"
PROJECT="dsolab"
RG="rg-${PROJECT}-tfstate"
CONTAINER="tfstate"

SUB_ID=$(az account show --query id -o tsv)
SUFFIX=$(echo -n "$SUB_ID" | sha256sum | cut -c1-8)   # deterministické, skript je opakovateľný
SA="st${PROJECT}tf${SUFFIX}"                          # 3-24 znakov, malé písmená a čísla
TAGS=("project=${PROJECT}" "env=shared" "layer=bootstrap" "ttl=permanent" "owner=$(whoami)")

echo ">>> Registrácia providerov (Terraform ich už nebude registrovať sám)"
for p in Microsoft.Insights Microsoft.Consumption Microsoft.CostManagement \
         Microsoft.Resources Microsoft.Storage Microsoft.Authorization; do
  az provider register --namespace "$p" --wait
done

echo ">>> Resource group"
az group create -n "$RG" -l "$LOCATION" --tags "${TAGS[@]}" -o none

echo ">>> Storage account"
az storage account create -n "$SA" -g "$RG" -l "$LOCATION" \
  --sku Standard_GRS --kind StorageV2 \
  --min-tls-version TLS1_2 --https-only true \
  --allow-blob-public-access false \
  --allow-shared-key-access false \
  --tags "${TAGS[@]}" -o none

az storage account blob-service-properties update -n "$SA" -g "$RG" \
  --enable-versioning true \
  --enable-delete-retention true --delete-retention-days 14 \
  --enable-container-delete-retention true --container-delete-retention-days 14 -o none

SA_ID=$(az storage account show -n "$SA" -g "$RG" --query id -o tsv)
CONT_SCOPE="${SA_ID}/blobServices/default/containers/${CONTAINER}"

echo ">>> Dočasná rola pre mňa, len na vytvorenie kontajnera"
ME=$(az ad signed-in-user show --query id -o tsv)
az role assignment create --assignee-object-id "$ME" --assignee-principal-type User \
  --role "Storage Blob Data Contributor" --scope "$SA_ID" -o none

for i in {1..12}; do
  az storage container create --account-name "$SA" -n "$CONTAINER" \
    --auth-mode login -o none 2>/dev/null && break
  echo "Čakám na propagáciu role ($i/12)..."; sleep 15
done
[ "$(az storage container exists --account-name "$SA" -n "$CONTAINER" \
     --auth-mode login --query exists -o tsv)" = "true" ] || { echo "Kontajner sa nevytvoril"; exit 1; }

echo ">>> Odobratie mojej dátovej roly (žiadny trvalý ľudský prístup k state)"
az role assignment delete --assignee "$ME" --role "Storage Blob Data Contributor" --scope "$SA_ID"

echo ">>> Role pre automatizáciu (scope len na kontajner)"
PLAN_OID=$(az ad sp list --display-name sp-tf-plan --query "[0].id" -o tsv)
APPLY_OID=$(az ad sp list --display-name sp-tf-apply --query "[0].id" -o tsv)
az role assignment create --assignee-object-id "$PLAN_OID" --assignee-principal-type ServicePrincipal \
  --role "Storage Blob Data Reader" --scope "$CONT_SCOPE" -o none
az role assignment create --assignee-object-id "$APPLY_OID" --assignee-principal-type ServicePrincipal \
  --role "Storage Blob Data Contributor" --scope "$CONT_SCOPE" -o none

echo ">>> Zámok proti zmazaniu"
az lock create --name lock-no-delete --lock-type CanNotDelete -g "$RG" -o none

echo
echo "TFSTATE_RG=$RG"
echo "TFSTATE_SA=$SA"
echo "TFSTATE_CONTAINER=$CONTAINER"
