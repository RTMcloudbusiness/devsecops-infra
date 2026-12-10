#!/usr/bin/env bash
set -euo pipefail

ORG="RTMcloudbusiness"
REPO="devsecops-infra"
SUB_ID=$(az account show --query id -o tsv)
TENANT_ID=$(az account show --query tenantId -o tsv)

make_identity () {
  local name="$1" subject="$2"
  local app_id
  app_id=$(az ad app create --display-name "$name" --query appId -o tsv)
  az ad sp create --id "$app_id" >/dev/null
  az ad app federated-credential create --id "$app_id" --parameters "{
    \"name\": \"$name-gh\",
    \"issuer\": \"https://token.actions.githubusercontent.com\",
    \"subject\": \"$subject\",
    \"audiences\": [\"api://AzureADTokenExchange\"]
  }" >/dev/null
  echo "$app_id"
}

# 1) PLAN identita: len na pull requesty, len čítanie
PLAN_ID=$(make_identity "sp-tf-plan" "repo:${ORG}/${REPO}:pull_request")
az role assignment create --assignee "$PLAN_ID" --role "Reader" \
  --scope "/subscriptions/${SUB_ID}" >/dev/null

# 2) APPLY identita: len z GitHub environmentu "azure-apply"
APPLY_ID=$(make_identity "sp-tf-apply" "repo:${ORG}/${REPO}:environment:azure-apply")
az role assignment create --assignee "$APPLY_ID" --role "Contributor" \
  --scope "/subscriptions/${SUB_ID}" >/dev/null
az role assignment create --assignee "$APPLY_ID" \
  --role "Role Based Access Control Administrator" \
  --scope "/subscriptions/${SUB_ID}" >/dev/null

echo "TENANT_ID=$TENANT_ID"
echo "SUBSCRIPTION_ID=$SUB_ID"
echo "PLAN_CLIENT_ID=$PLAN_ID"
echo "APPLY_CLIENT_ID=$APPLY_ID"
