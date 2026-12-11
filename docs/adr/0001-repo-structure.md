# ADR-0001: Tri samostatné repozitáre
## Kontext
Oddeliť aplikačný kód, infraštruktúru a nasadzovaciu konfiguráciu.
## Rozhodnutie
Repá app, infra, gitops-config v GitHub organizácii.
## Dôsledky
+ Oddelená história a prístupy, čistý GitOps tok.
- Viac repozitárov, zmeny naprieč nimi vyžadujú viac commitov.
