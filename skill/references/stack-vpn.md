# VPN / Remote Access Hardening Reference

## Critical Checks

**Is the VPN or firewall appliance itself patched?** Exploited since April 2026 (a selection from KEV as of Dec 28, 2026; search KEV for the user's exact brand): **Cisco ASA/FTD** CVE-2026-131524; **SonicWall** SMA1000 CVE-2026-152654, SonicOS CVE-2026-19868; **Fortinet** CVE-2026-147577, -142383, CVE-2025-25249; **Palo Alto** CVE-2026-0342, -0257; **Ivanti** CVE-2026-104935, -111357, -118527; **Citrix NetScaler** CVE-2026-19490, -88771, -88772, -88779, -8452; **Check Point** CVE-2026-50751; **UniFi OS** CVE-2026-34908/-34909/-34910; **MikroTik** CVE-2026-67277, -86060, -67279; **Zyxel** GS1900 CVE-2026-7273; **Synology** DSM CVE-2024-10441. Remote support tools: ScreenConnect, SimpleHelp, BeyondTrust, N-able N-central.

**Patch, then check for compromise:** review admin accounts and VPN logins, end sessions, rotate stored passwords and keys. Full table: `stacks/vpn-remote-access.md` in the repo.

```bash
# Is RDP exposed? (run from outside network)
nmap -p 3389 your-public-ip  # Must NOT show "open"

# Is SSH exposed with password auth?
nmap -p 22 your-public-ip
sudo sshd -T | grep -i passwordauthentication  # On the server; must be "no"
```

## Rules

1. **Never expose RDP directly to the internet** — a leading ransomware entry point
2. Never expose SSH with password auth to the internet
3. No split tunneling for sensitive work
4. Each person gets their own VPN credentials/keys
5. Revoke access immediately on departure

## Recommended Solutions

| Solution | Best For |
|----------|---------|
| Tailscale | Non-technical teams. Zero-config WireGuard mesh. SSO integration. Free plan is non-commercial only; business use $8/user/mo. |
| Twingate | Application-level access. Free up to 5 users, commercial use allowed. |
| WireGuard | Technical teams. Fast, minimal attack surface, audited. |
| Cloudflare Access | Application-level ZTNA. Free up to 50 users. |
| OpenVPN | If already deployed. Enforce TLS 1.2+, cert-based auth, tls-crypt; delete `compress`/`comp-lzo` lines and set `allow-compression no`. |

## RDP If Required

- Only through VPN (never directly exposed)
- Network Level Authentication enabled
- Account lockout after 5 failed attempts
- Session timeout configured
- Consider cloud desktop (Windows 365) instead

## SSH Hardening

Confirm key login works first, list every needed account in AllowUsers, run `sudo sshd -t`, and keep a session open while testing a new login.

```
PermitRootLogin no
PasswordAuthentication no
PubkeyAuthentication yes
MaxAuthTries 3
AllowUsers specific-username
```

## Mythos Context
VPN software itself is an attack target, as the list above shows. Keep VPN software updated. WireGuard/Tailscale have minimal codebases (smaller attack surface).
