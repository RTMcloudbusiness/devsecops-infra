# ADR-0005: Návrh AKS clustra
## Rozhodnutie
Free tier, Entra ID + Azure RBAC, lokálne účty a run command vypnuté,
Azure CNI Overlay s Cilium, ephemeral OS disky, system pool 1-2 uzly,
Spot pool 0-2 (taint), ACR pull cez kubelet managed identity,
API server obmedzený na moju IP. Foundation (ACR, KV, policy) oddelená.
## Dôsledky
+ Žiadne statické prístupové údaje, lacná prevádzka, NetworkPolicy od začiatku.
- Bez SLA, verejný API server (IP allowlist), verejné endpointy ACR a KV,
  Basic ACR bez private link/retention. Spot uzly sa môžu strácať.
- Zámok pri zmene domácej IP, prístup závisí od Entra ID.
