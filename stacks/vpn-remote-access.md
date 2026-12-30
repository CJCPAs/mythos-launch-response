# VPN and Remote Access Security Hardening Guide

*Educational only, provided "as is." Not professional advice. See the [full disclaimer](../README.md).*

**For organizations with remote employees in the post-Mythos era.**

Exposed Remote Desktop (RDP), unpatched VPN appliances and stolen VPN passwords are leading ways in for ransomware. In November 2026 CISA warned that attackers were using AI agent frameworks to speed up real intrusions; the tactics were familiar ones ([WaterISAC summary](https://www.waterisac.org/tlpclear-cisa-warns-of-threat-actors-using-agentic-ai-frameworks-to-accelerate-intrusions)). If your remote access isn't locked down, this is your highest priority.

> **Highest-risk item for most small businesses in 2026: the firewall or VPN box itself.** Attackers have used all of the flaws below. Data: [CISA KEV catalog](https://www.cisa.gov/known-exploited-vulnerabilities-catalog) as of December 28, 2026; confirm fixed versions with your vendor. This is a selection, not every entry: search the catalog for your own brand and model too.
>
> | Product | Exploited flaws added to KEV since April 2026 |
> |---------|-----------------------------------------------|
> | **Cisco ASA / FTD** | CVE-2026-131524 (Dec 16; full takeover without a login through the VPN web server; no workaround reported), CVE-2026-76418, CVE-2026-20349; Firewall Management Center (FMC) CVE-2026-20316 (ransomware), CVE-2026-20079 |
> | **SonicWall** | SMA1000 CVE-2026-152654 (Dec 28; fixed in 12.4.3-04052, and the October hotfix is not enough: [advisory](https://psirt.global.sonicwall.com/vuln-detail/SNWLID-2026-0024)), CVE-2026-83548 and -83549 (Sep 2), CVE-2026-15409 and -15410 (ransomware); SonicOS SSL VPN CVE-2026-19868 (MFA bypass) |
> | **Fortinet** | FortiManager/FortiAnalyzer CVE-2026-147577, FortiWeb CVE-2026-142383, CVE-2025-25249 and CVE-2025-61624 (several products), FortiOS CVE-2025-68686, FortiMail CVE-2026-104286, FortiSandbox CVE-2026-25089 and -39808 |
> | **Palo Alto PAN-OS** | CVE-2026-0342 (Dec 10), CVE-2026-0322, CVE-2026-0300, CVE-2026-0257 (ransomware) |
> | **Ivanti Connect Secure** | CVE-2026-104935, CVE-2026-111357, CVE-2026-118527 |
> | **Citrix NetScaler** | CVE-2026-19490, -88771, -88772, -88779, -8452 |
> | **Check Point** | CVE-2026-50751 (ransomware), -85102, -93616, -123039; SmartConsole CVE-2026-16232 |
> | **Ubiquiti UniFi OS** | CVE-2026-34908, -34909, -34910 (Jun 23) |
> | **MikroTik RouterOS** | CVE-2026-67277, -86060, -67279 (Sep) |
> | **Zyxel / D-Link / Synology** | GS1900 switches CVE-2026-7273; DIR-823X CVE-2025-29635; DSM CVE-2024-10441 (ransomware) |
> | **Remote support tools** | ScreenConnect CVE-2026-84869, CVE-2024-1708; SimpleHelp CVE-2026-48558, CVE-2024-57726, -57728; BeyondTrust CVE-2026-102764; N-able N-central CVE-2026-18556, -18577, -86218. **Ask your IT provider which of these they use on your machines.** |
>
> **Patch, then check for compromise.** A patch does not remove an attacker who is already in. Since June 2026 CISA has marked many entries for forensic triage as well as patching. Have your IT provider review admin accounts, configuration changes and VPN logins, end all active sessions, and rotate the passwords and keys stored on the device.


---

## 1. The Rules

### Rule #1: Never Expose RDP Directly to the Internet

This is non-negotiable. RDP on port 3389 exposed to the internet is an invitation to get ransomware'd.

```bash
# Check if RDP is internet-facing (run from outside your network)
nmap -p 3389 your-public-ip

# If this shows "open" — you have an emergency to fix right now
```

If you need remote desktop access, it MUST go through a VPN or zero-trust solution first.

### Rule #2: Never Expose SSH Directly to the Internet Without Key Auth

```bash
# Check if SSH is internet-facing
nmap -p 22 your-public-ip

# If open, verify password auth is disabled (run on the server; shows settings in force,
# including files in sshd_config.d that can override the main file)
sudo sshd -T | grep -i passwordauthentication
# Must show: passwordauthentication no
```

### Rule #3: No Split Tunneling for Sensitive Work

When connected to the VPN, ALL traffic should go through the VPN — not just traffic to office resources. Split tunneling lets an attacker on the employee's local network intercept non-VPN traffic.

---

## 2. VPN Solutions for SMBs

### Option A: WireGuard (Recommended for Technical Teams)

Fast, modern, audited, minimal attack surface.

```bash
# Server setup (Ubuntu)
sudo apt install wireguard

# Generate server keys (umask keeps the private key readable by root only)
umask 077
wg genkey | tee server_private.key | wg pubkey > server_public.key

# Allow forwarding, or connected clients will reach nothing
echo "net.ipv4.ip_forward=1" | sudo tee /etc/sysctl.d/99-wireguard.conf && sudo sysctl --system
```

```ini
# Server: /etc/wireguard/wg0.conf
[Interface]
Address = 10.0.0.1/24
ListenPort = 51820
PrivateKey = <server_private_key>

# Forwarding and NAT rules. Replace eth0 with your server's network interface (see: ip route)
PostUp = iptables -A FORWARD -i wg0 -j ACCEPT; iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
PostDown = iptables -D FORWARD -i wg0 -j ACCEPT; iptables -t nat -D POSTROUTING -o eth0 -j MASQUERADE

# For each client:
[Peer]
PublicKey = <client_public_key>
AllowedIPs = 10.0.0.2/32
```

```ini
# Client config
[Interface]
Address = 10.0.0.2/32
PrivateKey = <client_private_key>
DNS = 1.1.1.2  # Cloudflare malware-blocking DNS

[Peer]
PublicKey = <server_public_key>
Endpoint = your-server-ip:51820
AllowedIPs = 0.0.0.0/0, ::/0  # Route ALL traffic through VPN (no split tunnel, no IPv6 leak)
PersistentKeepalive = 25
```

- [ ] WireGuard port (51820) is the ONLY port exposed on the VPN server
- [ ] Each employee has their own key pair (no shared keys)
- [ ] Keys are revoked immediately when an employee leaves
- [ ] DNS goes through the VPN (prevents DNS leaks)

### Option B: Tailscale (Recommended for Non-Technical Teams)

Zero-config WireGuard mesh. Easiest to deploy and manage.

- [ ] Tailscale installed on all employee devices and office servers
- [ ] SSO/identity provider connected (Google Workspace, Microsoft, Okta)
- [ ] MFA enforced through your identity provider
- [ ] ACLs configured — not everyone needs access to everything
  ```json
  // tailscale ACL policy (outline: define the groups and hosts used here in
  // "groups" and "hosts", or the policy will not save)
  {
    "acls": [
      // All employees can reach the file server
      {"action": "accept", "src": ["group:employees"], "dst": ["fileserver:*"]},
      // Only IT can reach servers via SSH
      {"action": "accept", "src": ["group:it"], "dst": ["servers:22"]},
      // Only finance can reach accounting systems
      {"action": "accept", "src": ["group:finance"], "dst": ["accounting:443"]}
    ]
  }
  ```
- [ ] Exit nodes configured for full-tunnel when needed
- [ ] Device approval enabled (new devices require admin approval)
- [ ] Key expiry set (forces re-authentication periodically)

### Option C: OpenVPN (If You Already Have It)

Older but functional. If you're already running OpenVPN:

- [ ] **TLS 1.2+ enforced** (no older versions)
- [ ] **Strong cipher suite** (AES-256-GCM recommended)
- [ ] **Certificate-based authentication** (not just username/password)
- [ ] **Certificate revocation list (CRL) maintained** — revoke certs for departed employees
- [ ] **tls-auth or tls-crypt enabled** (adds HMAC to prevent DoS and fingerprinting)
- [ ] **Compression disabled** (VORACLE attack vector)
  ```
  # In server.conf: delete any comp-lzo or compress lines (server AND clients), then add:
  allow-compression no
  ```
- [ ] **Each user has their own certificate** (no shared certs)
- [ ] **Server certificate renewed before expiry**

### What NOT to Use

| Technology | Why Not |
|-----------|---------|
| **PPTP** | Broken encryption. Crackable in hours. Never use. |
| **L2TP/IPSec with pre-shared key** | Weak if PSK is reused or guessable. Certificate-based IPSec is acceptable. |
| **Free VPN services** | They see all your traffic. You are the product. |
| **TeamViewer / AnyDesk as VPN replacement** | Not designed as security boundaries. Fine for support sessions, not as persistent remote access. If you or your IT provider use any remote support tool, keep it patched: several are in the table above. |
| **Exposed RDP with "strong passwords"** | Passwords alone are not enough. Credential stuffing and brute force are automated. |

---

## 3. Zero Trust Network Access (ZTNA)

For organizations ready to move beyond traditional VPN:

| Solution | Cost | Notes |
|----------|------|-------|
| **Cloudflare Access** | Free (up to 50 users) | Application-level access, identity-aware, no network-level VPN needed |
| **Tailscale** | Free (up to 6 users, **non-commercial use only**); Standard $8/user/mo | WireGuard mesh with identity and ACLs |
| **Twingate** | Free (up to 5 users, commercial use allowed); Teams $5/user/mo | Application-level ZTNA |
| **Zscaler Private Access** | Enterprise pricing | Full ZTNA for larger orgs |

Prices as of December 2026, from secondary sources; confirm with each vendor.

Zero Trust approach:
- No implicit trust from being "on the network"
- Every access request is verified against identity, device health, and context
- Applications are accessed individually, not entire network segments
- Works for remote AND in-office employees

---

## 4. Remote Desktop (When You Need It)

If employees must use Remote Desktop:

### Behind VPN (Minimum)

```
Employee laptop → VPN tunnel → Office network → RDP to workstation
                  (encrypted)    (firewall)      (internal only)
```

- [ ] RDP port 3389 is NOT exposed to the internet (verify with external nmap scan)
- [ ] RDP only accessible through VPN
- [ ] Network Level Authentication (NLA) enabled on all target machines
  ```powershell
  # Check NLA status
  Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' -Name UserAuthentication
  # Must return 1
  ```
- [ ] RDP session timeout configured (don't leave sessions open indefinitely)
- [ ] Account lockout policy enabled (lock after 5 failed attempts)

### Better: RDP Gateway

- [ ] Remote Desktop Gateway deployed — authenticates before connecting
- [ ] Gateway requires MFA
- [ ] Gateway logs all connections for audit

### Best: Cloud Desktop

- [ ] Consider Windows 365 Cloud PC or Azure Virtual Desktop
- [ ] Employee accesses a cloud desktop, not your on-prem machine
- [ ] Data never leaves the cloud (no data on the laptop to steal)
- [ ] Managed patching, managed backups, managed security

---

## 5. Employee Device Security for Remote Work

### Company-Owned Devices

- [ ] Full disk encryption enabled (BitLocker on Windows, FileVault on Mac)
- [ ] EDR/endpoint protection installed and reporting
- [ ] VPN auto-connects or is always-on
- [ ] Screen lock after 5 minutes of inactivity
- [ ] USB storage blocked or audited (prevent data exfiltration)
- [ ] Local admin rights removed for daily-use accounts
- [ ] Remote wipe capability tested

### BYOD (Bring Your Own Device)

If employees use personal devices:

- [ ] **Never allow direct network access from BYOD** — use application-level access (ZTNA) instead
- [ ] Require current OS version (no unpatched personal machines on your network)
- [ ] Require endpoint protection installed
- [ ] Require full disk encryption
- [ ] Require screen lock
- [ ] Use MAM (Mobile Application Management) to containerize work data
- [ ] Enforce MFA on every application accessed from BYOD
- [ ] **Accept that BYOD is higher risk** — limit what BYOD devices can access compared to company-owned

---

## 6. SSH Access (For IT/Dev Teams)

```bash
# /etc/ssh/sshd_config.d/00-hardening.conf (or /etc/ssh/sshd_config on older systems)
# Confirm your key login works BEFORE turning passwords off.
PermitRootLogin no
# Key-only authentication
PasswordAuthentication no
PubkeyAuthentication yes
MaxAuthTries 3
ClientAliveInterval 300
ClientAliveCountMax 2
# List every account that needs SSH; anyone not listed is locked out
AllowUsers your-username
X11Forwarding no
# "no" also breaks SSH tunnels and tools such as VS Code Remote
AllowTcpForwarding no
AllowAgentForwarding no

# Check, then restart ("ssh" on Debian/Ubuntu, "sshd" on RHEL family).
# Keep this session open and test a NEW login before closing it.
sudo sshd -t && { sudo systemctl restart ssh || sudo systemctl restart sshd; }
```

- [ ] **SSH keys, not passwords** — disable password authentication entirely
- [ ] **Each person has their own key pair** — no shared keys
- [ ] **Keys protected with passphrases**
- [ ] **Old keys removed** when employees leave
  ```bash
  # Audit authorized keys for all users
  sudo find /home /root -name "authorized_keys" -exec echo "=== {} ===" \; -exec cat {} \;
  ```
- [ ] **fail2ban or similar** installed to block brute force attempts
- [ ] **SSH accessible only through VPN** if possible (not directly internet-facing)

---

## 7. Monitoring Remote Access

- [ ] **Log all VPN connections** — who connected, when, from where, for how long
- [ ] **Alert on impossible travel** — same user connecting from two cities within an hour
- [ ] **Alert on off-hours access** — connections at 3 AM from unusual locations
- [ ] **Alert on failed authentication attempts** — brute force indicator
- [ ] **Review VPN logs monthly** for anomalies
- [ ] **Revoke access immediately** when employees leave — VPN credentials, SSH keys, RDP access, all of it

---

## 8. Mythos-Specific Concerns

VPN software itself is a target, as the table at the top shows. AI-assisted scanning will keep finding flaws in:

- VPN server software (OpenVPN, WireGuard, IPSec implementations)
- VPN client software
- SSL/TLS libraries used by VPN connections (Anthropic's [May 2026 update](https://www.anthropic.com/research/glasswing-initial-update) names wolfSSL CVE-2026-5194)
- Authentication protocols

**Defense:**
- Keep VPN software updated (auto-update if possible)
- Use WireGuard or Tailscale (minimal codebase = smaller attack surface)
- Monitor for vendor security advisories
- Have a plan to switch the VPN off, or to another product, when a flaw is being exploited and no patch exists

---

## Quick Wins (Do Today)

1. Run `nmap -p 3389 your-public-ip` from outside your network — is RDP exposed?
2. Run `nmap -p 22 your-public-ip` — is SSH exposed with password auth?
3. If either is exposed, fix it TODAY — this is your highest-risk item
4. If you have a VPN or firewall appliance, compare it with the table at the top. If you have no VPN, look at Cloudflare Access (free to 50 users), Twingate (free to 5) or Tailscale (business use needs a paid plan)
5. Audit who has VPN access — remove anyone who shouldn't
