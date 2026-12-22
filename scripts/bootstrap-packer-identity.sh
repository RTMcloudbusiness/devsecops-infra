#!/usr/bin/env bash
set -euo pipefail

ORG="RTMcloudbusiness"
REPO="devsecops-infra"
ENVNAME="azure-image-build"

SUB_ID=$(az account show --query id -o tsv)
TENANT_ID=$(az account show --query tenantId -o tsv)

APP_ID=$(az ad app create --display-name "sp-packer-build" --query appId -o tsv)
az ad sp create --id "$APP_ID" -o none
az ad app federated-credential create --id "$APP_ID" --parameters "{
  \"name\": \"sp-packer-build-gh\",
  \"issuer\": \"https://token.actions.githubusercontent.com\",
  \"subject\": \"repo:${ORG}/${REPO}:environment:${ENVNAME}\",
  \"audiences\": [\"api://AzureADTokenExchange\"]
}" -o none

OID=$(az ad sp show --id "$APP_ID" --query id -o tsv)
BUILD_RG=$(az group show -n rg-dsolab-imagebuild --query id -o tsv)
GALLERY=$(az sig show -g rg-dsolab-foundation --gallery-name gal_dsolab --query id -o tsv)

assign () { az role assignment create --assignee-object-id "$OID" \
  --assignee-principal-type ServicePrincipal --role "$1" --scope "$2" -o none; }

assign "Contributor" "$BUILD_RG"                 # dočasné VM, siete, disky
assign "Contributor" "$GALLERY"                  # publikovanie verzií
assign "Reader"      "/subscriptions/${SUB_ID}"  # čítanie marketplace image

echo "AZURE_PACKER_CLIENT_ID=$APP_ID"
