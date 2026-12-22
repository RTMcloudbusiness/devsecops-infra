SUB=$(az account show --query id -o tsv)
PLAN_OID=$(az ad sp list --display-name sp-tf-plan --query "[0].id" -o tsv)

az role assignment create --assignee-object-id "$PLAN_OID" \
  --assignee-principal-type ServicePrincipal \
  --role "Azure Kubernetes Service Cluster User Role" \
  --scope "/subscriptions/${SUB}"
