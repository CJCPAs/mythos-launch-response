# Project Glasswing Dossier

*Educational only, provided "as is." Not professional advice. See the [full disclaimer](../README.md).*

**Date:** April 11, 2026
**Last Updated:** December 2026
**Source confidence:** HIGH (primary sources: Anthropic official, major tech press, government reporting)

---

> **Status, December 29, 2026: Project Glasswing no longer runs as a separate program.** About 150 more organizations in over 15 countries [joined on June 2](https://www.anthropic.com/news/expanding-project-glasswing), and on October 6 Glasswing was [merged into the Cyber Verification Program](https://www.anthropic.com/news/cyber-verification-program), which has three tiers and accepts applications. If you want access, go to [section 2](#future-access-pathways). The rest of this dossier describes the original program.

## 1. Overview

**Project Glasswing** is Anthropic's restricted defensive cybersecurity initiative, announced simultaneously with the Claude Mythos Preview disclosure in early April 2026. It was not a product or a service available for purchase. It was a **controlled deployment of a highly capable vulnerability-discovery AI**, limited to pre-approved partners working on defensive security applications.

**Official URL:** https://www.anthropic.com/glasswing

**Stated mission:** *"Enabling defenders to begin securing the most important systems before models with similar capabilities become broadly available."*

---

## 2. Who Has Access

### Founding Partners (12 Named Organizations)

| # | Organization | Sector |
|---|-------------|--------|
| 1 | **Amazon Web Services** | Cloud infrastructure |
| 2 | **Anthropic** | AI model developer (internal use) |
| 3 | **Apple** | Consumer devices, macOS, Safari, iOS |
| 4 | **Broadcom** | Semiconductor, VMware, Symantec |
| 5 | **Cisco** | Network infrastructure, security |
| 6 | **CrowdStrike** | Endpoint security, threat intelligence |
| 7 | **Google** | Chrome, Android, cloud |
| 8 | **JPMorgan Chase** | Financial sector critical infrastructure |
| 9 | **Linux Foundation** | Linux kernel, open source ecosystem |
| 10 | **Microsoft** | Windows, Edge, Azure, Office |
| 11 | **NVIDIA** | GPU infrastructure, AI platforms |
| 12 | **Palo Alto Networks** | Network security, firewalls |

### Additional Access (40+ Unnamed Organizations)

Over 40 additional organizations maintaining critical software received access in April. About 150 more joined in June, covering power, water, healthcare, communications and hardware. Anthropic did not publish the full list of either group. Its [May update](https://www.anthropic.com/research/glasswing-initial-update) and [October post](https://www.anthropic.com/news/cyber-verification-program) mention a few by name, including Cloudflare, Mozilla, Oracle, Booz Allen and Comcast.

### Future Access Pathways

These are the live options as of December 29, 2026:

| Pathway | Status |
|---------|--------|
| **Ordinary Claude models, no application** | Open. Anthropic says generally available models can still be used for [code review, patching, finding vulnerabilities in source code you own, and alert triage](https://www.anthropic.com/news/cyber-verification-program). Safeguards may block some requests. |
| **Cyber Verification Program: Defense Access** | Open to organizations **and individuals** on paid plans. For incident response, malware analysis, and finding and validating vulnerabilities. [Review about two days](https://support.claude.com/articles/14604842). |
| **Cyber Verification Program: Red Team Access** | Organizations only, Enterprise or API plans. For authorized penetration testing. Review about two weeks, currently longer. |
| **Cyber Verification Program: Specialized Access** | Organizations only. For authorized testing of critical infrastructure. Glasswing members were moved here. |
| **OSS Scanner / Claude for Open Source** | [Free scanning](https://www.anthropic.com/research/oss-scanner-dec-2026) for open-source projects that opt in. |

Before you apply: data retention is required, and doing security work *for clients* needs [a separate approval](https://support.claude.com/articles/14604842). Defense Access applicants must attest to MFA and to API keys replaced at least every seven days. From February 28, 2027 it will also [require phishing-resistant MFA and end static API keys](https://support.claude.com/articles/14604842). If you hold confidential client data, check your own obligations first.

---

## 3. Funding

| Allocation | Amount |
|------------|--------|
| Model usage credits for partners | **$100,000,000** |
| Alpha-Omega + OpenSSF via Linux Foundation | **$2,500,000** |
| Apache Software Foundation | **$1,500,000** |
| **Total** | **$104,000,000** |

---

## 4. What Glasswing Does

| Activity | Detail |
|----------|--------|
| Vulnerability detection | Scanning codebases for zero-day flaws |
| Binary testing | Reverse engineering and testing closed-source software |
| Endpoint security | Integrating findings into endpoint protection products |
| Penetration testing | AI-assisted penetration testing of partner infrastructure |
| Coordinated disclosure | 90+45 day timelines, SHA-3 commitment hashes |

### Expected Outputs (and what happened)

| Expected in April | Result by December 2026 |
|----------|----------|
| Patches flowing through normal vendor channels (CVE process) | Happening. VulnCheck counted [442 credited CVEs](https://www.vulncheck.com/blog/anthropic-glasswing-november-update) by November 9. |
| First public report, about July 2026 | Interim figures were published [May 22](https://www.anthropic.com/research/glasswing-initial-update) and [October 6](https://www.anthropic.com/news/cyber-verification-program). We could not locate a separate July report. |
| New safeguards built into a future model before broader release | Done. The same underlying model is [sold to everyone as Claude Fable](https://www.anthropic.com/claude-fable-and-mythos-5-2) with strong cyber safeguards, and to vetted users as Mythos. |

---

## 5. What Glasswing Does NOT Do

This section matters most for organizations that were not at the table. It describes April 2026, with updates in italics:

| Gap | Impact |
|-----|--------|
| **No SMB access** | Small businesses could not use Mythos to scan their systems. *Changed October 6: smaller security teams and individuals can apply for Defense Access.* |
| **No proactive notification** | If Mythos finds a bug in software you run, you won't be told directly |
| **No patch acceleration** | Patches still flow through normal vendor channels at normal speed |
| **No threat intel sharing** | Findings are not broadly shared with the security community |
| **No small business guidance** | No tailored recommendations for SMBs |
| **No insurance guidance** | No cyber insurance impact assessment |
| **No regulatory framework** | Government response was meetings, not mandates. *Since June 10, [CISA BOD 26-04](https://www.cisa.gov/news-events/directives/bod-26-04-prioritizing-security-updates-based-risk) sets faster patch deadlines, for U.S. federal civilian agencies only.* |

### The Core Truth

**Glasswing protects the floor (major OS, browsers, cloud). It does not protect your walls, doors, or windows.**

Your niche business software, custom applications, specific configurations, and third-party integrations are probably not being scanned by anyone unless you arrange it yourself.

---

## 6. Criticism and Governance Concerns

| Concern | Detail |
|---------|--------|
| **Accountability gap** | Private company unilaterally controlling access to critical security capabilities |
| **Marketing motivation** | Critics tied the timing to an expected Anthropic IPO, which was [completed in November 2026](https://www.anthropic.com/news) |
| **False scarcity** | AISLE research shows open models can replicate many findings |
| **Defender asymmetry** | Big tech partners got about six months of lead time before the program opened up in October |
| **International gap** | No international government or non-US representation in founding partners. The [June expansion](https://www.anthropic.com/news/expanding-project-glasswing) added organizations in more than 15 countries |

### Fair Assessment

Glasswing was better than nothing and probably the right structural approach. Responsible disclosure, partner vetting, and coordinated patching are sound practices. The criticism is primarily about the gap between what was protected (big tech, critical infrastructure) and what was left exposed (everyone else).

The results are also disputed. Anthropic reports low false-positive rates. [VulnCheck's November review](https://www.vulncheck.com/blog/anthropic-glasswing-november-update) is less flattering: of 34 reports to the curl project, 19 were not vulnerabilities.

---

## 7. Dates to Watch

| Date | Event |
|------|-------|
| **April 16, 2026** | Cyber Verification Program launched (Opus 4.7) |
| **May 22, 2026** | [Initial Glasswing update](https://www.anthropic.com/research/glasswing-initial-update) |
| **June 2, 2026** | [About 150 organizations added](https://www.anthropic.com/news/expanding-project-glasswing) |
| **June 9, 2026** | Claude Fable 5 (public) and Mythos 5 (restricted) released; [paused June 12 under a U.S. export-control directive, Fable restored worldwide July 1](https://www.anthropic.com/news/redeploying-fable-5) |
| **October 6, 2026** | [Glasswing merged into the three-tier Cyber Verification Program](https://www.anthropic.com/news/cyber-verification-program) |
| **December 22, 2026** | [OSS Scanner early results](https://www.anthropic.com/research/oss-scanner-dec-2026) |
| **Ongoing** | CVE publications and the [disclosure dashboard](https://red.anthropic.com/2026/cvd) |

---

*This dossier will be updated as Glasswing developments are announced.*
