# ADR-0007: Hardened image pipeline
## Rozhodnutie
Packer (azure-arm) buduje Ubuntu 24.04 Gen2 image do Compute Gallery.
CIS-orientovaný hardening vlastnými skriptmi (nie certifikovaný CIS profil).
Build cez GitHub environment s OIDC identitou s minimálnymi právami
(Contributor len na build RG a galériu). Overenie: assert.sh v builde aj na
bootnutej VM, Lynis index, Trivy rootfs a SBOM (CycloneDX).
## Dôsledky
+ Opakovateľný, auditovateľný image, žiadne kľúče, rýchly štart VM.
- Lynis a Trivy zatiaľ len s prahom/reportom, nie plný gate; Secure Boot/vTPM
  ešte nie je v buildu; image treba pravidelne prebudovať (záplaty).
- Build VM má dočasnú verejnú IP; shell skripty sú menej testovateľné než role.
