# Linux Server Hardening Reference

## Critical Checks

```bash
# 1. System updates, and is a reboot pending?
sudo apt update && apt list --upgradable 2>/dev/null | grep -c "upgradable"
ls /var/run/reboot-required 2>/dev/null   # RHEL family: needs-restarting -r

# 2. Open ports
ss -tlnp

# 3. SSH config
# Settings in force, including sshd_config.d files that can override the main file
sudo sshd -T | grep -iE "^(permitrootlogin|passwordauthentication|maxauthtries)"

# 4. Firewall
ufw status verbose

# 5. Auto-updates
dpkg -l unattended-upgrades 2>/dev/null && echo "installed" || echo "NOT installed"
```

## Hardening Actions

1. Full system update: `sudo apt update && sudo apt upgrade -y`, then reboot if one is pending
2. Enable auto-updates: `sudo apt install unattended-upgrades && sudo dpkg-reconfigure -plow unattended-upgrades`
3. SSH: PermitRootLogin no, PasswordAuthentication no, MaxAuthTries 3. **First confirm key login works, and keep the current session open while testing a new one**
4. Firewall: `sudo ufw default deny incoming && sudo ufw allow ssh && sudo ufw enable` (allow the real SSH port first if it is not 22; Docker-published ports bypass UFW)
5. Install fail2ban: `sudo apt install fail2ban && sudo systemctl enable fail2ban`
6. Audit SUID binaries: `find / -perm -4000 -type f 2>/dev/null`
7. Audit authorized SSH keys: `find /home -name "authorized_keys" -exec cat {} \;`
8. Audit cron jobs for all users
9. Verify /etc/shadow permissions (640 or more restrictive)

## Mythos Context
Mythos found Linux kernel privilege escalation exploits for under $2,000. Exploited in real attacks since then (in KEV): Copy Fail CVE-2026-31431, Fragnesia CVE-2026-46300, CVE-2026-53266, CVE-2026-52910 (kernel; update AND reboot); PHP2Shell CVE-2026-109618/-109619 (fixed in PHP 8.5.12, 8.4.27, 8.3.36, 8.2.35); OpenSSH CVE-2026-123158 (musl builds without PAM, mainly Alpine). Consider kernel live patching if uptime is essential.
