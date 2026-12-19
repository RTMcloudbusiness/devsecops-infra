# Terraform break-glass (lokálny zásah)

## Kedy je to povolené
- GitHub / Actions je nedostupný a zmena je urgentná.
- State je poškodený alebo uzamknutý a CI ho nevie obnoviť.

Vo všetkých ostatných prípadoch ide zmena cez PR a pipeline.

## Postup
1. Pridaj sebe rolu na container so state:
   ```bash
   ME=$(az ad signed-in-user show --query id -o tsv)
   SCOPE=/subscriptions/<sub>/resourceGroups/<rg>/providers/Microsoft.Storage/storageAccounts/<sa>/blobServices/default/containers/<container>
   az role assignment create --assignee "$ME" \
     --role "Storage Blob Data Contributor" --scope "$SCOPE"
   ```
2. Inicializuj backend:
   ```bash
   terraform init \
     -backend-config="resource_group_name=<rg>" \
     -backend-config="storage_account_name=<sa>" \
     -backend-config="container_name=<container>" \
     -backend-config="key=<key>.tfstate" \
     -backend-config="use_azuread_auth=true"
   ```
3. Urob `terraform plan`, over výstup, potom `terraform apply`.
4. **Hneď** odober rolu:
   ```bash
   az role assignment delete --assignee "$ME" \
     --role "Storage Blob Data Contributor" --scope "$SCOPE"
   ```
5. Zapíš incident (čo, prečo, kedy, aký bol rozsah) do <issue tracker / docs/incidents>.
6. Zmenu dodatočne zaveď do repa cez PR, aby kód zodpovedal realite.

## Obnova state
Azure Portal → Storage account → Containers → `<container>` → blob `<key>.tfstate` → **Versions** → vyber poslednú dobrú verziu → **Promote**.
(Vyžaduje zapnuté blob versioning.)

## Poznámky
- Rola sa pridáva dočasne a len na container, nie na celý storage account.
- Po obnove state spusti `terraform plan` a over, že nehlási neočakávaný drift.
