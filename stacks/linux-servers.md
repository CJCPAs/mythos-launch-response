# Linux Server Hardening Guide

*Educational only, provided "as is." Not professional advice. See the [full disclaimer](../README.md).*

**For teams running Linux servers (VPS, dedicated, cloud instances) in the post-Mythos era.**

---

## Patch These First (as of 29 December 2026)

All are in the [CISA KEV catalog](https://www.cisa.gov/known-exploited-vulnerabilities-catalog), meaning attackers have used them. Get fixed packages from your distribution; the version number often does not change.

| Issue | Added to KEV | What to do |
|-------|--------------|------------|
| **Copy Fail** CVE-2026-31431 (any local user or container process to root) | May 1, 2026 | Kernel update **and reboot**. Stopgap: block the `algif_aead` module ([Ubuntu notice](https://ubuntu.com/blog/copy-fail-vulnerability-fixes-available)) |
| **Fragnesia** CVE-2026-46300 (local to root; seen chained with the PHP flaws below) | Oct 28, 2026 | Kernel update and reboot. It is a separate patch from Copy Fail |
| Kernel CVE-2026-53266, CVE-2025-39964, CVE-2025-39682 | Sep 18, 2026 | Kernel update and reboot |
| Kernel BPF reuseport CVE-2026-52910 (local to root) | Dec 9, 2026 | Kernel update and reboot |
| **PHP2Shell** CVE-2026-109618 / -109619 (remote code execution, no login) | Oct 26, 2026 | PHP 8.5.12, 8.4.27, 8.3.36, 8.2.35 or your distribution's fixed package ([Help Net Security](https://www.helpnetsecurity.com/2026/10/21/php2shell-php-vulnerabilities-patched-cve-2026-109618-cve-2026-109619/)) |
| **OpenSSH** CVE-2026-123158 (password bypass) | Nov 9, 2026 | Affects musl-libc builds without PAM, mainly **Alpine**. Debian, Ubuntu and RHEL-family builds are reported not affected. Update to 10.6p2 or later; `PasswordAuthentication no` avoids it |

**A pending reboot means the old kernel is still running.** Check with `ls /var/run/reboot-required` (Debian/Ubuntu) or `needs-restarting -r` (RHEL family). If a server faced the internet unpatched, look for compromise as well as patching.

---

## Immediate Actions

```bash
# 1. Full system update, then reboot if one is pending
sudo apt update && sudo apt upgrade -y
[ -f /var/run/reboot-required ] && echo "REBOOT NEEDED"

# 2. Check kernel version - ensure it's current
uname -r

# 3. Review open ports
ss -tlnp

# 4. Review running services
systemctl list-units --type=service --state=running

# 5. Check for unauthorized users
cat /etc/passwd | grep -v nologin | grep -v false

# 6. Check for unauthorized SSH keys
sudo find /home /root -name "authorized_keys" -exec echo "=== {} ===" \; -exec cat {} \;

# 7. Check cron jobs for all users
for user in $(cut -f1 -d: /etc/passwd); do echo "=== $user ==="; sudo crontab -u "$user" -l 2>/dev/null; done

# 8. Review firewall rules
sudo ufw status verbose  # or iptables -L -n

# 9. Check for SUID binaries (potential privilege escalation)
sudo find / -xdev -perm -4000 -type f 2>/dev/null

# 10. Enable automatic security updates
sudo apt install unattended-upgrades
sudo dpkg-reconfigure -plow unattended-upgrades
```

---

## SSH Hardening

> **Avoid locking yourself out.** Before turning off passwords, confirm you can log in with your key. Keep your current session open, and test a **new** session after the change. Replace `your-username` with your real account.

Create `/etc/ssh/sshd_config.d/00-hardening.conf` (or edit `/etc/ssh/sshd_config` if your system has no such folder). Files in that folder can override the main file, so a cloud image may still allow passwords even when the main file says no.

```
PermitRootLogin no
PasswordAuthentication no
PubkeyAuthentication yes
MaxAuthTries 3
ClientAliveInterval 300
ClientAliveCountMax 2
AllowUsers your-username
```

```bash
sudo sshd -t                                   # check for errors before restarting
sudo systemctl restart ssh || sudo systemctl restart sshd   # "ssh" on Debian/Ubuntu, "sshd" on RHEL family
sudo sshd -T | grep -iE "^(permitrootlogin|passwordauthentication|maxauthtries|allowusers)"   # settings in force
```

---

## Firewall (UFW)

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow ssh
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
# Add specific ports as needed
sudo ufw enable
```

**Docker bypasses UFW.** A port published with `-p 5432:5432` is reachable from the network even when UFW says it is denied. Bind it to localhost (`-p 127.0.0.1:5432:5432`) or do not publish it. If SSH runs on a custom port, allow that port before enabling UFW.

---

## Monitoring

```bash
# Install and configure fail2ban
sudo apt install fail2ban
sudo systemctl enable --now fail2ban

# Monitor SSH logs (service is "sshd" on RHEL family)
sudo journalctl -u ssh -f

# Check for recent failed login attempts
sudo journalctl -u ssh --since "7 days ago" | grep "Failed password" | tail -20
```

---

## Post-Mythos: Key Concerns

Mythos found vulnerabilities in the Linux kernel itself, and since April 2026 several kernel flaws have been exploited in real attacks (table above). Your servers are running that kernel.

- **Enable automatic kernel updates** and plan for regular reboots
- **Use kernel live patching** if uptime is critical (Ubuntu Livepatch, KernelCare)
- **Minimize installed software** - every binary is potential attack surface
- **Container isolation** - run services in containers to limit blast radius, but remember that containers share the host kernel: Copy Fail matters inside them too
- **Network segmentation** - don't let a compromised service pivot to others
