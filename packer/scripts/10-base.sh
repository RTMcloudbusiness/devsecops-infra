#!/usr/bin/env bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get -y full-upgrade
apt-get install -y --no-install-recommends \
  auditd ufw unattended-upgrades ca-certificates curl gnupg jq

for p in autofs avahi-daemon cups rpcbind telnet; do
  if dpkg -s "$p" >/dev/null 2>&1; then apt-get purge -y "$p"; fi
done
apt-get autoremove -y
