# ADR-0002: Identity bez statických tajomstiev
## Kontext
Automatizácia potrebuje prístup do Azure. Statické kľúče sa dajú ukradnúť.
## Rozhodnutie
OIDC federácia (GitHub), oddelené identity plan (Reader) a apply
(Contributor + RBAC Admin) viazané na repo a environment.
Ľudia: oddelený admin účet, MFA, break-glass účet.
sp-tf-plan: Reader + AKS Cluster User Role (subscription), 
Storage Blob Data Reader (kontajner tfstate).
## Dôsledky
+ Žiadne tajomstvá na rotovanie, tokeny krátkodobé.
- Zložitejšie nastavenie; apply identita má široké práva (vedomý dlh,
  zúžime vopred vytvorenými RG a podmienkami na role).
- Bez PIM (licencia P2) sa spoliehame na zriedkavé použitie admin účtu.
## Packer identity
- GitHub variable: AZURE_PACKER_CLIENT_ID
- sp-packer-build
## VM vm-dsolab-buildhost 
- system-assigned managed identity, zatiaľ bez rolí
