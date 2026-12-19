# ADR-0004: Remote state a doručovanie infraštruktúry
## Rozhodnutie
- State v Azure Storage: Entra ID auth, shared key vypnutý, versioning,
  soft delete, GRS, CanNotDelete zámok. Ľudia nemajú trvalý dátový prístup.
- Apply robí len pipeline (OIDC, environment azure-apply, vetva main).
- PR plan beží s Reader právami a bez zámku.
- Akcie pripnuté na SHA, Dependabot s cooldownom.
## Dôsledky
+ Žiadne statické kľúče, auditovateľné zmeny, minimálny blast radius PR kódu.
- Pomalšia spätná väzba; verejný endpoint storage (chránený len Entra ID).
- Vedomý dlh: apply identita má Contributor + RBAC Admin na predplatnom
  (zúžiť), plan a apply v jednom jobe (drift), sólo projekt bez 2. reviewera.
