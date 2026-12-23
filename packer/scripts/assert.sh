#!/usr/bin/env bash
set -uo pipefail
fail=0
check() {  # popis, očakávané, skutočné
  if [ "$2" = "$3" ]; then echo "PASS  $1"; else echo "FAIL  $1 (očakávané '$2', skutočné '$3')"; fail=1; fi
}

# Na Ubuntu 24.04 vzniká /run/sshd až pri štarte ssh.service (socket activation)
mkdir -p /run/sshd
sshd_out=$(sshd -T 2>&1) || { echo "FAIL  sshd -T zlyhal: ${sshd_out}"; fail=1; }
sshd_val() { printf '%s\n' "$sshd_out" | awk -v k="$1" '$1==k {print $2; exit}'; }

check "sshd permitrootlogin"        no  "$(sshd_val permitrootlogin)"
check "sshd passwordauthentication" no  "$(sshd_val passwordauthentication)"
check "sshd x11forwarding"          no  "$(sshd_val x11forwarding)"
check "sshd allowtcpforwarding"     no  "$(sshd_val allowtcpforwarding)"
check "sshd maxauthtries"           3   "$(sshd_val maxauthtries)"
check "sysctl rp_filter"            1   "$(sysctl -n net.ipv4.conf.all.rp_filter)"
check "sysctl tcp_syncookies"       1   "$(sysctl -n net.ipv4.tcp_syncookies)"
check "sysctl randomize_va_space"   2   "$(sysctl -n kernel.randomize_va_space)"
check "sysctl kptr_restrict"        2   "$(sysctl -n kernel.kptr_restrict)"
check "sysctl dmesg_restrict"       1   "$(sysctl -n kernel.dmesg_restrict)"
check "ufw active"                  active "$(ufw status | awk '/^Status:/ {print $2}')"
check "auditd enabled"              enabled "$(systemctl is-enabled auditd 2>/dev/null)"
check "auditd pravidlá načítané"    yes "$([ "$(auditctl -l 2>/dev/null | grep -vc 'No rules')" -gt 0 ] && echo yes || echo no)"
check "unattended-upgrades enabled" enabled "$(systemctl is-enabled unattended-upgrades 2>/dev/null)"
check "cramfs zakázaný"             "install /bin/true" "$(modprobe -n -v cramfs 2>/dev/null | tail -n1 | xargs)"
check "udf NIE je zakázaný"         ""  "$(grep -rl 'install udf' /etc/modprobe.d 2>/dev/null)"
check "sshd config syntax"          ok "$(sshd -t 2>&1 && echo ok)"
exit $fail
