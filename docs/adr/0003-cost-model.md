# ADR-0003: Nákladový model (dve vrstvy)
## Kontext
Pay-as-you-go nemá stropy, budget len upozorňuje.
## Rozhodnutie
Terraform vrstvy: foundation (trvalá: state, ACR, Key Vault, gallery, budget)
a platform (dočasná: AKS, VM). Budget 60 €/mesiac s alertmi 50/80/100 %
a forecast. Povinné tagy project, env, layer, owner, ttl.
Počas týždňa `az aks stop`, `terraform destroy` na konci fáz.
## Dôsledky
+ Najdrahšie zdroje existujú len keď sa používajú; destroy platformy nemôže
  zmazať foundation.
- Dva state súbory a závislosti medzi vrstvami; alert nie je real-time poistka
  (dáta o nákladoch meškajú hodiny).
