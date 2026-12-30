# Immediate Patches: Known Mythos-Discovered CVEs

*Educational only, provided "as is." Not professional advice. See the [full disclaimer](../README.md).*

**Last Updated:** December 2026

This page has two parts: what to patch first as of December 29, 2026, and the two vulnerabilities from the original April announcement. For the wider picture, see [what changed from April to December](19-what-changed-april-december-2026.md).

---

## Patch These First (as of December 29, 2026)

These are not Mythos findings. They are flaws attackers are known to be using, taken from [CISA's Known Exploited Vulnerabilities (KEV) catalog](https://www.cisa.gov/known-exploited-vulnerabilities-catalog), version 2026.12.28. The list covers common small-business products only and will go out of date quickly, so check the catalog itself. Fix versions come from vendor or press reports; confirm with the vendor before relying on them.

| If you run... | Look for | Added to KEV | What to do |
|---------------|----------|--------------|------------|
| **SonicWall SMA1000** | CVE-2026-152654 | Dec 28 | Update to 12.4.3-04052 or later. The October hotfix [is not enough](https://psirt.global.sonicwall.com/vuln-detail/SNWLID-2026-0024) |
| **SonicWall firewall (SonicOS)** | CVE-2026-19868, bypasses SAML MFA | Nov 6 | Update the firmware |
| **iPhone or iPad** | CVE-2026-145459 | Dec 22 | Install the latest iOS or iPadOS |
| **Cisco ASA or FTD firewall with VPN** | CVE-2026-131524 | Dec 16 | Patch now; there is no workaround. Exploited since November, so check for a break-in |
| **Next.js app you host yourself** | CVE-2025-29927 | Dec 16 | Use a [supported release](https://nextjs.org/blog/december-2026-security-release) (16.5.3 or 15.5.31). Versions 13 and 14 no longer get fixes |
| **Windows Server with IIS or ASP.NET** | CVE-2026-142748 and CVE-2026-105519 | Dec 9, Dec 10 | You need both the December Patch Tuesday updates and the [separate December 10 update](https://www.microsoft.com/en-us/msrc/blog/2026/12/customer-guidance-for-the-out-of-band-iis-security-update-cve-2026-105519). CVE-2026-142748 has been used by ransomware |
| **Palo Alto Networks firewall** | CVE-2026-0342, CVE-2026-0257 | Dec 10, May 29 | Update PAN-OS. CVE-2026-0257 has been used by ransomware |
| **Exchange Server (on your own hardware)** | CVE-2026-145693 | Dec 7 | [Mitigation only](https://thehackernews.com/2026/12/new-microsoft-exchange-zero-day-cve.html). The December 2026 Exchange updates [do not include the permanent fix](https://techcommunity.microsoft.com/blog/exchange/released-december-2026-exchange-server-security-updates/4579442). Install them anyway, and confirm the mitigation is still on. Exchange Online is not affected |
| **WordPress** | CVE-2026-63030, CVE-2026-60137, CVE-2026-87902, CVE-2026-119977 | Jul 21 to Nov 3 | Update to 7.2, or at least 7.1.4. If the site was unpatched between July and November, have it checked for a break-in |
| **PHP** | CVE-2026-109618, CVE-2026-109619 | Oct 26 | [8.5.12, 8.4.27, 8.3.36 or 8.2.35](https://www.helpnetsecurity.com/2026/10/21/php2shell-php-vulnerabilities-patched-cve-2026-109618-cve-2026-109619/) or later. Ask your web host |
| **Linux servers** | CVE-2026-31431, CVE-2026-46300, CVE-2026-52910 | May 1, Oct 28, Dec 9 | Update the kernel **and reboot** |
| **Remote-support tools** (ScreenConnect, SimpleHelp, BeyondTrust, N-able N-central) | Several | 2026 | Ask your IT provider in writing whether theirs is patched |

For step-by-step help, see the [stack guides](../stacks/). For anything on this list that faced the internet, **patch first, then check for compromise**. A patch does not remove an attacker who is already inside.

---

## CVE-2026-4747 — FreeBSD NFS Remote Code Execution

| Field | Value |
|-------|-------|
| **What** | RPCSEC_GSS stack buffer overflow in FreeBSD's NFS server |
| **Impact** | Remote code execution as root. Anthropic [says no login is needed](https://www.anthropic.com/research/mythos-preview); FreeBSD's advisory [contradicts itself on this point](https://bsdsec.net/articles/freebsd-security-advisory-freebsd-sa-26-08-rpcsec_gss). Assume the worse case |
| **CVSS** | 8.8 HIGH (scored by CISA-ADP) |
| **Exploit code** | **PUBLIC.** A working `exploit.py` exists in a public GitHub repo referenced by NVD |
| **Source** | https://nvd.nist.gov/vuln/detail/CVE-2026-4747 |
| **Fixed in** | FreeBSD 13.5-p11, 14.3-p10, 14.4-p1, 15.0-p5 (March 26, 2026) |
| **Who is exposed** | Systems with the `kgssapi.ko` kernel module loaded, mainly NFS servers using Kerberos |
| **Action** | **Patch immediately** if running FreeBSD. If you use a storage or firewall appliance built on FreeBSD, ask the vendor |

---

## OpenBSD 7.8 Errata 025 — TCP SACK Kernel Crash

| Field | Value |
|-------|-------|
| **What** | TCP packets with invalid SACK options crash the kernel remotely |
| **Impact** | Remote denial of service — crash any OpenBSD machine by connecting to it |
| **Age** | 27 years undetected |
| **Patch** | https://ftp.openbsd.org/pub/OpenBSD/patches/7.8/common/025_sack.patch.sig |
| **Code changes** | In `tcp_input.c` |
| **Action** | **Patch immediately** if running OpenBSD 7.8 or older; better, move to a release that still gets errata |

---

## What's Still Under Disclosure

On April 11, 2026 these were the only two publicly confirmed Mythos-discovered vulnerabilities, and over 99% of findings were unpatched. That has changed:

- VulnCheck counted [442 CVEs credited to Anthropic or Glasswing](https://www.vulncheck.com/blog/anthropic-glasswing-november-update) by November 9, 2026. Two were known to be exploited: CVE-2026-61500 (HTTP File Server, on the KEV list since November 30) and CVE-2026-26980.
- By December 15, maintainers had patched [25% of Anthropic's OSS Scanner reports, and 36% of the high/critical ones](https://www.anthropic.com/research/oss-scanner-dec-2026). The rest are still open.

The patch wave has no end date. Neither CVE-2026-4747 nor the Linux bug CVE-2024-47711 is on the KEV list as of December 28, so do not wait for a KEV entry before patching.

### Track New Disclosures

| Source | URL |
|--------|-----|
| NVD (many entries [no longer get a NIST score](https://www.nist.gov/news-events/news/2026/04/nist-updates-nvd-operations-address-record-cve-growth)) | https://nvd.nist.gov/ |
| GitHub Advisory Database | https://github.com/advisories |
| Anthropic disclosure dashboard | https://red.anthropic.com/2026/cvd |
| CISA KEV | https://www.cisa.gov/known-exploited-vulnerabilities-catalog |
| OpenBSD Errata | https://www.openbsd.org/errata.html |
| FreeBSD Advisories | https://www.freebsd.org/security/advisories/ |

---

## Key Dates

| Date | Event |
|------|-------|
| March 25, 2026 | OpenBSD errata patch for SACK crash (first confirmed Mythos-discovered fix) |
| March 26, 2026 | CVE-2026-4747 published (FreeBSD NFS RCE, CVSS 8.8) |
| March 26, 2026 | Mythos existence leaked via CMS misconfiguration (~3,000 Anthropic assets exposed) |
| March 31, 2026 | Trojanized Claude Code forks appear as malware lures |
| April 7, 2026 | Official Mythos Preview + Project Glasswing announcement |
| May 22, 2026 | [First Glasswing results published](https://www.anthropic.com/research/glasswing-initial-update). We could not locate a separate July 90-day report |
| June 10, 2026 | [CISA BOD 26-04](https://www.cisa.gov/news-events/directives/bod-26-04-prioritizing-security-updates-based-risk) replaces the older federal patch deadlines |
| October 6, 2026 | [More Glasswing figures; program opens to more applicants](https://www.anthropic.com/news/cyber-verification-program) |
| December 8, 2026 | UK AI Security Institute: an open-weight model [performs comparably to Mythos 5](https://www.aisi.gov.uk/blog/kimi-k3-1-pro-performs-comparably-to-claude-mythos-5-on-our-new-cyber-ranges) on its cyber ranges (Stamos had estimated about October) |

---

*This document will be updated as new CVEs are disclosed. Watch this file for changes.*
