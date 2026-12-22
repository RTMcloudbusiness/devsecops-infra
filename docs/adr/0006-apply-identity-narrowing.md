# ADR-0006: Zúženie apply identity
## Rozhodnutie
RBAC Administrator s ABAC podmienkou (len AcrPull, Key Vault Secrets User,
AKS RBAC roly). Resource Policy Contributor pre policy assignments.
## Dôsledky
+ Kompromitovaný apply job nevie priradiť Owner.
- Každá nová rola vyžaduje úpravu podmienky (skript harden-apply-identity.sh).
- Zostávajúci dlh: Contributor na celom predplatnom; ideálne vopred
  vytvorené RG a Contributor len na ne.
- PR plan identity potrebuje AKS Cluster User Role, lebo provider pri refreshi číta kubeconfig.
