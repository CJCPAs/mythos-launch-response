# Network Equipment Security Hardening Guide

*Educational only, provided "as is." Not professional advice. See the [full disclaimer](../README.md).*

**For organizations managing routers, firewalls, switches, and access points in the post-Mythos era.**

Network equipment is the forgotten attack surface. It runs 24/7, rarely gets updated, often has default passwords, and sits between your business and the internet. Cisco and Palo Alto Networks were Glasswing founding partners, but the table below shows that did not stop attacks on their products. And the router in your office closet with the 4-year-old firmware and admin/admin credentials is on you.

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

## 1. The Emergency Audit (Do Right Now)

### Check for Default Credentials

Many newer devices ship with a unique password on the label or force a change at setup. These are the common older defaults. If ANY of these work on your equipment, change them immediately:

| Vendor | Default Username | Default Password | Default Admin URL |
|--------|-----------------|-----------------|-------------------|
| Netgear | admin | password | 192.168.1.1 or routerlogin.net |
| Linksys | admin | admin | 192.168.1.1 |
| TP-Link | admin | admin | 192.168.0.1 or tplinkwifi.net |
| Ubiquiti | ubnt | ubnt | 192.168.1.20 |
| Cisco (small business) | cisco | cisco | 192.168.1.1 |
| Meraki | (cloud managed) | — | dashboard.meraki.com |
| SonicWall | admin | password | 192.168.168.168 |
| Fortinet | admin | (blank) | 192.168.1.99 |
| pfSense | admin | pfsense | 192.168.1.1 |
| ISP-provided router | (varies) | (often on a sticker on the device) | (varies) |

- [ ] **Change the admin password** on every piece of network equipment to a strong unique password stored in your password manager
- [ ] **Change the Wi-Fi password** if it's a default or has been shared widely
- [ ] **Change SNMP community strings** if SNMP is enabled (default "public" and "private" are the first thing attackers try)

### Check Firmware Version

- [ ] **Log into every router, firewall, switch, and access point**
- [ ] **Check the current firmware version** against the vendor's website
- [ ] **Update firmware** if not current (save the configuration first, and do it after hours: the office will go offline briefly)
- [ ] If the device is **end-of-life** (no more firmware updates from vendor) — plan replacement

```bash
# For Ubiquiti via SSH
ssh admin@192.168.1.20
info
# Compare version against https://ui.com/download

# For most routers: log into web admin → System / Administration → Firmware
```

---

## 2. Router and Firewall Configuration

### Firewall Rules

- [ ] **Default inbound policy: DENY ALL** — only allow specific traffic you need
- [ ] **Review every port forwarding rule** — for each one, ask:
  - Is this still needed?
  - Can the service be accessed through VPN instead?
  - Is the destination device patched and monitored?
- [ ] **No port forwarding to RDP (3389)** — use VPN instead (see [vpn-remote-access.md](vpn-remote-access.md))
- [ ] **No port forwarding to database ports** (3306, 5432, 6379, 27017, 1433)
- [ ] **No port forwarding to SMB (445)** — ever
- [ ] **UPnP disabled** — UPnP lets any device on your network open ports automatically. Malware uses this.

### WAN-Side Security

- [ ] **Remote management disabled from WAN** — admin interface should only be accessible from inside the network
  - If you MUST manage remotely, use VPN + management VLAN
- [ ] **ICMP (ping) from WAN disabled** if your provider does not need it (minor benefit; it only cuts casual scanning)
- [ ] **DNS rebinding protection enabled** (if available)
- [ ] **SPI (Stateful Packet Inspection) firewall enabled**

---

## 3. Wi-Fi Security

### Encryption

- [ ] **WPA3 enabled** (if all devices support it)
- [ ] **Or WPA2-AES at minimum** — never WPA, never WEP, never TKIP
  ```
  WPA3 > WPA2-AES >>> WPA2-TKIP >>> WPA > WEP (completely broken)
  ```
- [ ] **Wi-Fi password is strong** (16+ characters, not the company name or address)
- [ ] **SSID is not your company name** (reduces targeting — a neutral name is better than "SmithCPA-Office"; also avoid naming your router brand)

### Network Separation

This is one of the most impactful things you can do:

- [ ] **Guest Wi-Fi on a separate VLAN/subnet** — guests cannot reach business systems
- [ ] **IoT devices on a separate VLAN** — security cameras, printers, smart TVs, thermostats
- [ ] **Business devices on their own network** — computers, phones used for work
- [ ] **Sensitive systems on a restricted VLAN** — accounting, payroll, client data servers

```
Example VLAN layout for a small office:

VLAN 10 - Management (192.168.10.0/24)
  Router admin, switch admin, AP admin
  Access: IT team only

VLAN 20 - Business (192.168.20.0/24)
  Employee workstations, business phones
  Access: Internet + internal servers

VLAN 30 - Sensitive (192.168.30.0/24)
  Accounting server, file server with client data
  Access: Only from VLAN 20, no direct internet

VLAN 40 - IoT (192.168.40.0/24)
  Printers, cameras, smart devices
  Access: Limited internet, no access to other VLANs

VLAN 50 - Guest (192.168.50.0/24)
  Guest Wi-Fi, visitor devices
  Access: Internet only, nothing internal
```

Most business routers (Ubiquiti, pfSense, Meraki, Fortinet) support VLANs. Even consumer routers support guest networks — use them.

### Wireless Audit

- [ ] **Check for rogue access points** — unauthorized Wi-Fi devices plugged into your network
- [ ] **Disable WPS** (Wi-Fi Protected Setup) — has known vulnerabilities, allows PIN brute force
- [ ] **Disable Wi-Fi if not needed** on wired-only servers or network equipment
- [ ] **Check connected devices list** on your router — recognize every device? If not, investigate.

---

## 4. Switch Security (If You Have Managed Switches)

- [ ] **Change default admin credentials** on all switches
- [ ] **Firmware updated to latest**
- [ ] **Unused ports disabled** — a port that nothing's plugged into should be administratively shut down
- [ ] **DHCP snooping enabled** (prevents rogue DHCP servers)
- [ ] **Port security enabled** (limits MAC addresses per port — prevents network device impersonation)
- [ ] **Spanning tree protection enabled** (prevents network topology attacks)
- [ ] **Management VLAN separated** from user traffic

For unmanaged switches: they have no settings to secure. Ensure they're physically secured (locked closet) and replace with managed switches when budget allows.

---

## 5. DNS Security

Your router is likely your DNS server for the office.

- [ ] **Use a DNS provider with malware filtering:**
  | Provider | IP | What It Blocks |
  |----------|-----|---------------|
  | Cloudflare for Families | 1.1.1.2 (backup 1.0.0.2) | Malware |
  | Cloudflare for Families | 1.1.1.3 (backup 1.0.0.3) | Malware + adult content |
  | Quad9 | 9.9.9.9 (backup 149.112.112.112) | Malware |
  | OpenDNS | 208.67.222.222 (backup 208.67.220.220) | Configurable |

  Use the backup address from the **same** provider. An unfiltered backup such as 8.8.8.8 lets lookups skip the filter. If you run Windows domain controllers, computers must keep using those for DNS; set the filter as the forwarder instead.

- [ ] Configure these as the DNS servers in your router's DHCP settings (so all devices on the network automatically use them)
- [ ] **DNSSEC validation enabled** (if your router supports it)
- [ ] **DNS-over-HTTPS (DoH) or DNS-over-TLS (DoT)** enabled if supported

---

## 6. Logging and Monitoring

Most network equipment can log — but most SMBs don't look at the logs.

- [ ] **Syslog enabled** and sending to a central log server (or at minimum, storing locally with enough retention)
- [ ] **Log all denied firewall connections** (shows what's hitting your perimeter)
- [ ] **Log all admin access** (who logged into the router and when)
- [ ] **Review logs monthly** for:
  - Denied connections from internal devices to unusual destinations (malware calling home)
  - Admin logins from unexpected times or IPs
  - Port scan patterns from external IPs
  - DHCP requests from unknown MAC addresses

### Free Monitoring Options

| Tool | What It Does |
|------|-------------|
| **Uptime Kuma** | Free, self-hosted uptime monitoring for your services |
| **Grafana + SNMP** | Network traffic visualization |
| **ntopng** | Network traffic analysis |
| **Router's built-in logging** | Better than nothing — enable it and check it |

---

## 7. Physical Security

Network equipment is often in unlocked closets, under desks, or in public areas.

- [ ] **Router/firewall in a locked closet or cabinet**
- [ ] **Console/serial ports not physically accessible** to visitors
- [ ] **No unauthorized devices plugged into network ports** in public areas (conference rooms, lobbies)
- [ ] **Ethernet ports in public areas disabled** or on a guest VLAN
- [ ] **Label all cables and ports** — know what's plugged into what

---

## 8. ISP-Provided Equipment

Many SMBs use the router their ISP provided. These are often poorly configured and rarely updated.

**Options:**
1. **Replace it** with your own router (pfSense, Ubiquiti, Fortinet) and put the ISP device in bridge mode
2. **Harden it** — change passwords, update firmware, disable remote management, disable WPS, configure as above
3. **Put your own firewall behind it** — ISP device handles the WAN connection, your firewall handles security

Option 1 is best. Option 3 is easiest. Option 2 is the minimum.

- [ ] **ISP remote management disabled** (ISPs often leave remote access enabled for support — it is another way in)
- [ ] **ISP device firmware updated** (call your ISP and ask for the latest firmware)
- [ ] **Default ISP admin password changed**

---

## 9. End-of-Life Equipment

Network equipment that no longer receives firmware updates stays vulnerable forever once a flaw is found.

- [ ] **Inventory all network equipment** with model and firmware version
- [ ] **Check each device against vendor's end-of-life list**
- [ ] **Replace any EOL equipment** — no firmware updates means no patch when the next flaw is found, by AI or by people
- [ ] **Budget for replacement** if not immediate — network equipment typically lasts 5-7 years before EOL

Patches ship for supported hardware only. EOL hardware gets nothing.

**Buying a replacement router in the US:** since March 23, 2026 the FCC does not authorize new *models* of foreign-made consumer routers without conditional approval ([FCC DA 26-278](https://docs.fcc.gov/public/attachments/DA-26-278A1.pdf)). Routers already authorized remain legal to own, sell and use, so this is not a reason to throw yours out. An FCC waiver lets makers keep shipping firmware updates for them to at least March 1, 2027 ([FCC DA 26-286](https://docs.fcc.gov/public/attachments/DA-26-286A1.pdf)); later reports of an extension to 2029 are not confirmed here. Ask how long the maker promises security updates before you buy.

---

## 10. Mythos-Specific Concerns

Cisco, Palo Alto Networks and Broadcom (which owns VMware and Symantec) were Glasswing founding partners. Fortinet, SonicWall and the consumer brands were not on that list. The program expanded in June 2026 without [naming the new organizations](https://www.anthropic.com/news/expanding-project-glasswing), and was [folded into Anthropic's Cyber Verification Program on October 6, 2026](https://www.anthropic.com/news/cyber-verification-program). This means:

- Partner vendors had early access to AI scanning, but the table at the top shows their products were still exploited in 2026
- We found no public confirmation that consumer brands (Netgear, TP-Link, Linksys) took part

**If you run consumer-grade network equipment:**
- Turn on automatic firmware updates if the router offers them
- Consider a business-class device with a published end-of-support date. No brand is immune: Ubiquiti, MikroTik, Zyxel and Cisco all had exploited flaws in 2026, so choose one you will actually keep updated
- At minimum, keep firmware current and default credentials changed

---

## Quick Wins (Do Today)

1. Log into your router — is the admin password still the default? Change it NOW.
2. Compare your firewall, VPN and NAS models with the table at the top, then check firmware against the vendor's website — update if behind
3. Disable UPnP
4. Disable remote management from WAN
5. Set up a guest Wi-Fi network separated from your business network
