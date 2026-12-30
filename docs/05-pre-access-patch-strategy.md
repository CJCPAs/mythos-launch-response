# Pre-Access Patch Strategy: Riding the Glasswing Wave

*Educational only, provided "as is." Not professional advice. See the [full disclaimer](../README.md).*

**Date:** April 11, 2026
**Last Updated:** December 2026
**Audience:** IT teams at organizations that rely on vendor patches (most of us)

---

## The Logic

Large vendors have been using Mythos-class models on their own code since April 2026: 12 founding partners and 40+ others at first, [about 150 more from June](https://www.anthropic.com/news/expanding-project-glasswing). The vulnerabilities they fix flow downstream as vendor patches — OS updates, browser updates, firmware updates, security product updates. (If you do want direct access, the [Cyber Verification Program](https://support.claude.com/articles/14604842) now takes applications.)

**You get that work for free, but only when you install the update. Patches are also public clues for attackers, so speed matters.**

---

## 1. What to Monitor

### Operating Systems

| Vendor | What to Monitor | URL |
|--------|----------------|-----|
| **Microsoft** | MSRC Blog, Patch Tuesday + out-of-band releases | https://www.microsoft.com/en-us/msrc |
| **Apple** | Security releases | https://support.apple.com/en-us/100100 |
| **Linux** | Kernel security advisories, distro updates | https://kernel.org |
| **Google** | Android security bulletins | https://source.android.com/docs/security/bulletin |

### Browsers

| Browser | Action |
|---------|--------|
| **Chrome** | Verify auto-update enabled. Watch [Chrome Releases blog](https://chromereleases.googleblog.com/) |
| **Firefox** | Verify auto-update enabled. Watch [Mozilla Security Advisories](https://www.mozilla.org/en-US/security/advisories/) |
| **Edge** | Verify auto-update enabled. Follows Chromium + Microsoft patches |
| **Safari** | Included in Apple security releases |

Browser sandbox escapes are among Mythos's confirmed findings. Mozilla alone [fixed 271 vulnerabilities in Firefox 150](https://www.anthropic.com/research/glasswing-initial-update) found while testing Mythos Preview. Browsers download updates on their own but need a **relaunch** to apply them.

### Infrastructure

| Vendor | Monitor |
|--------|---------|
| **Cisco** | https://sec.cloudapps.cisco.com/security/center/publicationListing.x |
| **Palo Alto Networks** | https://security.paloaltonetworks.com |
| **Intel** | https://www.intel.com/content/www/us/en/security-center/default.html |
| **Broadcom** | Broadcom Security Advisories |
| **NVIDIA** | NVIDIA Security Bulletins |

### Government

| Source | URL | What to Watch |
|--------|-----|---------------|
| **CISA KEV** | https://www.cisa.gov/known-exploited-vulnerabilities-catalog | New entries — actively exploited vulnerabilities |
| **CISA Advisories** | https://www.cisa.gov/advisories | Government guidance updates |
| **NVD** | https://nvd.nist.gov | CVE lookups. Since April 15, 2026 NIST [adds its own analysis only to some CVEs](https://www.nist.gov/news-events/news/2026/04/nist-updates-nvd-operations-address-record-cve-growth) (known-exploited, federal-use and critical software), so many entries have no NIST severity score. A missing score does not mean low risk |
| **GitHub Advisory Database** | https://github.com/advisories | Open-source packages |

---

## 2. Patch SLA Targets

The old 30-90 day patch cycle is no longer viable. These are our suggested targets. For comparison, CISA's [BOD 26-04](https://www.cisa.gov/news-events/directives/bod-26-04-prioritizing-security-updates-based-risk) (June 10, 2026) gives U.S. federal civilian agencies 3 days for the most urgent group, plus a check for signs of compromise. It is not binding on private businesses.

| Severity | Target | Rationale |
|----------|--------|-----------|
| **On the CISA KEV list and internet-facing** (any score) | **As soon as possible, 3 days at most. Then check whether you were already breached** | Attackers are using it now; patching does not remove someone who got in earlier |
| **Critical** (internet-facing, RCE) | **48 hours** | N-day exploits now develop in hours |
| **High** (privilege escalation, data exposure) | **7 days** | Active exploitation likely within weeks |
| **Medium** (local access required) | **14 days** | Lower immediacy but still accelerated |
| **Low** (theoretical) | **30 days** | Next maintenance window |

---

## 3. Weekly Monitoring Routine (15 minutes)

Every Monday:

- [ ] Check CISA KEV catalog for entries added in the last 7 days. Most entries added since June carry a 3-day deadline, so twice a week is better if you run firewalls, VPNs or servers
- [ ] Check your OS vendor's security advisories
- [ ] Verify auto-update is working on all systems (check a sample)
- [ ] Review any security vendor threat intelligence updates
- [ ] Check vendor advisories and the GitHub Advisory Database for software you run (NVD scores are often missing now)
- [ ] Restart anything with a pending update

Monthly:

- [ ] Full patch compliance audit
- [ ] Check for products that have reached end of support
- [ ] Review vendor patch cadence (are your vendors keeping up?)

---

## 4. CVE Tracking Table

These are the vulnerabilities named in the April announcement, plus two named since. VulnCheck counted [442 CVEs credited to Anthropic or Glasswing](https://www.vulncheck.com/blog/anthropic-glasswing-november-update) by November 9, 2026, so use the vendor advisories above rather than this table to track the rest.

| CVE | Vendor | Software | Affects Us? | Patched? | Date |
|-----|--------|----------|:-----------:|:--------:|------|
| CVE-2026-4747 | FreeBSD | NFS (fixed in 13.5-p11, 14.3-p10, 14.4-p1, 15.0-p5) | Check | | |
| None seen | OpenBSD | TCP SACK (fixed in 7.8 errata 025) | Check | | |
| None seen | FFmpeg | H.264 codec (three findings fixed in 8.1) | Likely (via media apps) | | |
| Many | Mozilla | Firefox (271 fixes in version 150) | If you use Firefox | | |
| CVE-2026-5194 | wolfSSL | Certificate forgery (common in embedded devices) | Ask device vendors | | |
| Various | Linux | Kernel | Check servers; reboot after updating | | |

---

## 5. Auto-Update Verification Checklist

Don't assume auto-update is working. Verify:

- [ ] **Windows Update:** Settings > Windows Update > Check status (Windows 10: Settings > Update & Security)
- [ ] **macOS:** System Settings > General > Software Update > Verify enabled
- [ ] **Linux servers:** Package manager auto-update configured (unattended-upgrades, dnf-automatic, etc.), and reboot if one is pending. A new kernel does nothing until you reboot
- [ ] **Chrome:** chrome://settings/help — should show "Chrome is up to date"
- [ ] **Firefox:** about:preferences > General > Firefox Updates > "Automatically install updates"
- [ ] **Router/firewall:** Check firmware version against vendor's latest
- [ ] **Business applications:** Confirm each vendor's update mechanism is active

**One exception to "patch fast": developer packages.** Several hijacked npm and PyPI releases in 2026 were caught within hours. Wait a few days before taking routine package updates, but take security fixes right away. See [supply chain safety](12-supply-chain-safety.md).

---

## 6. What You Can Do Right Now (Without Mythos)

| Tool | What It Does | Cost |
|------|-------------|------|
| **Qualys Community Edition** (replaced FreeScan) | External vulnerability scan | Free (limited) |
| **OpenVAS / Greenbone** | Network vulnerability scanner | Free / open source |
| **ZAP** (formerly OWASP ZAP) | Web application scanner | Free / open source |
| **Snyk** | Dependency and code scanning | Free tier available |
| **ClamAV** | Open source antivirus | Free |
| **Have I Been Pwned** | Credential breach checking | Free |

These don't have Mythos-class capability, but they catch the low-hanging fruit that attackers exploit first.

---

*The best defense against Mythos-class threats today is being patched against everything already known. The basics still matter — they matter more than ever.*
