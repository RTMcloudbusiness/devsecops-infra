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
- Región eastus, VM Standard_D2ds_v4 (rodina DDSv4 mala kvótu, v5 rodiny a 
  B-séria 0, žiadosť o navýšenie bola zamietnutá). Ephemeral OS    disk je 
  podporovaný. Výber robí scripts/find-vm-size.sh ako pre-flight kontrolu. 
  Regionálny limit 10 vCPU určuje poradie prác: Packer build sa spúšťa pri zastavenom AKS.
