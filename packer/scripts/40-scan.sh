#!/usr/bin/env bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
mkdir -p /tmp/reports

# --- Lynis (hardening index)
apt-get install -y --no-install-recommends lynis
lynis audit system --quick --no-colors >/tmp/reports/lynis.txt 2>&1 || true
idx=$(awk -F= '/^hardening_index=/ {print $2}' /var/log/lynis-report.dat)
echo "Lynis hardening index: ${idx} (minimum ${LYNIS_MIN})" | tee -a /tmp/reports/summary.txt
apt-get purge -y lynis; rm -rf /var/log/lynis* /etc/lynis

# --- Trivy (OS zraniteľnosti + SBOM), z podpísaného apt repozitára
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://aquasecurity.github.io/trivy-repo/deb/public.key | gpg --dearmor -o /etc/apt/keyrings/trivy.gpg
echo "deb [signed-by=/etc/apt/keyrings/trivy.gpg] https://aquasecurity.github.io/trivy-repo/deb generic main" >/etc/apt/sources.list.d/trivy.list
apt-get update && apt-get install -y trivy

trivy rootfs --scanners vuln --severity HIGH,CRITICAL --ignore-unfixed \
  --format table --output /tmp/reports/trivy-os.txt /
trivy rootfs --format cyclonedx --output /tmp/reports/sbom.cdx.json /
vulns=$(trivy rootfs --scanners vuln --severity HIGH,CRITICAL --ignore-unfixed --quiet --format json / \
  | jq '[.Results[]?.Vulnerabilities[]?] | length')
echo "HIGH/CRITICAL (s opravou): ${vulns}" | tee -a /tmp/reports/summary.txt

apt-get purge -y trivy; rm -f /etc/apt/sources.list.d/trivy.list /etc/apt/keyrings/trivy.gpg
rm -rf /root/.cache/trivy
chmod -R a+rX /tmp/reports

if [ "${idx:-0}" -lt "$LYNIS_MIN" ]; then echo "FAIL: Lynis pod prahom"; exit 1; fi
if [ "$SCAN_FAIL" = "true" ] && [ "$vulns" -gt 0 ]; then echo "FAIL: zraniteľnosti s opravou"; exit 1; fi
