# ADR-0008: CI VM a prístup
## Rozhodnutie
Samostatná Terraform vrstva ci. VM bez verejnej IP, výstup cez NAT Gateway,
vstup cez Azure Bastion Standard (natívny klient, tunel) zapínaný len počas
session. NSG: SSH len z Bastion subnetu, explicitný DenyAllInbound.
Image z Compute Gallery s pripnutou verziou, Trusted Launch a šifrovanie
na hostiteľovi. Konfigurácia Ansiblom z pracovnej stanice cez tunel.
## Dôsledky
+ Žiadny port nie je dostupný z internetu, zmeny image idú cez PR.
- Platené komponenty (Bastion, NAT) = vrstva nebeží trvalo; Ansible je
  manuálny krok; NOPASSWD sudo; neobmedzený výstup (egress) z VM;
  AzureBastionSubnet bez vlastného NSG.
