# Network Equipment Hardening Reference

## Emergency Checks

1. **Default credentials changed?** — Check against common defaults:
   - Netgear: admin/password
   - TP-Link: admin/admin
   - Ubiquiti: ubnt/ubnt
   - Cisco: cisco/cisco
   - pfSense: admin/pfsense
2. **Firmware current, and any exploited flaw in this product?** — Check manufacturer's support site and KEV. Exploited since April 2026 (a selection from KEV as of Dec 28, 2026; search KEV for the user's exact brand): **Cisco ASA/FTD** CVE-2026-131524; **SonicWall** SMA1000 CVE-2026-152654, SonicOS CVE-2026-19868; **Fortinet** CVE-2026-147577, -142383, CVE-2025-25249; **Palo Alto** CVE-2026-0342, -0257; **Ivanti** CVE-2026-104935, -111357, -118527; **Citrix NetScaler** CVE-2026-19490, -88771, -88772, -88779, -8452; **Check Point** CVE-2026-50751; **UniFi OS** CVE-2026-34908/-34909/-34910; **MikroTik** CVE-2026-67277, -86060, -67279; **Zyxel** GS1900 CVE-2026-7273; **Synology** DSM CVE-2024-10441. Remote support tools: ScreenConnect, SimpleHelp, BeyondTrust, N-able N-central.

   **Patch, then check for compromise:** review admin accounts and VPN logins, end sessions, rotate stored passwords and keys. Full table: `stacks/vpn-remote-access.md` in the repo.
3. **Remote management from WAN disabled?**
4. **UPnP disabled?**

## Hardening Actions

1. Change admin password on ALL network equipment (strong, unique, in password manager)
2. Update firmware to latest
3. Disable UPnP
4. Disable remote management from WAN
5. Disable WPS on Wi-Fi
6. Set WPA3 or WPA2-AES (never WPA, WEP, or TKIP)
7. Create separate VLANs: Business, Guest, IoT, Sensitive, Management
8. Set DNS to filtered provider (Cloudflare 1.1.1.2 for malware, 1.1.1.3 for malware plus adult content, or Quad9 9.9.9.9). Use the same provider's backup address; domain-joined PCs keep the domain's DNS
9. Enable syslog and review monthly
10. Disable unused switch ports
11. Replace any end-of-life equipment

## VLAN Layout Example

```
VLAN 10 - Management: Router/switch admin (IT only)
VLAN 20 - Business: Employee workstations
VLAN 30 - Sensitive: Accounting, client data servers
VLAN 40 - IoT: Printers, cameras, smart devices
VLAN 50 - Guest: Guest Wi-Fi (internet only)
```

## Mythos Context
Cisco and Palo Alto were Glasswing founding partners, yet their products were still exploited in 2026. No brand is immune: choose equipment with a published support end date that the user will actually keep updated. New foreign-made consumer router models have needed special FCC approval since March 23, 2026; routers already authorized remain legal to use.
