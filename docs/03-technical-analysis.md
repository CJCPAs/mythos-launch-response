# Technical Analysis: Claude Mythos Capabilities and Discovered Vulnerabilities

*Educational only, provided "as is." Not professional advice. See the [full disclaimer](../README.md).*

**Date:** April 11, 2026
**Last Updated:** December 2026
**Audience:** IT staff, security teams, and technical decision makers

---

*Sections 1 and 2 describe Claude Mythos Preview as disclosed in April 2026 ([Anthropic's write-up](https://www.anthropic.com/research/mythos-preview)). That model was deprecated on June 9, 2026. For what has changed since, see [the intelligence brief](00-intelligence-brief.md#where-things-stand-december-29-2026).*

## 1. How Mythos Finds Vulnerabilities

Anthropic's red team used a standardized agentic scaffold:

1. Container isolation running target software
2. Claude Code + Mythos Preview receives a vulnerability-finding prompt
3. Model reads source code
4. Ranks files 1-5 for vulnerability likelihood
5. Focuses compute on high-probability targets
6. Hypothesizes bugs, writes and executes test cases
7. Adds debugging instrumentation as needed
8. Develops working exploit if bug confirmed
9. Secondary verification agent filters for genuine critical findings

**Key insight:** Mythos operates like a senior security researcher doing manual code audit — but at machine speed across millions of lines, without fatigue. Published costs vary: under $20,000 for about 1,000 runs on OpenBSD, roughly $10,000 for several hundred runs on FFmpeg, and under $2,000 for one Linux exploit chain ([Anthropic](https://www.anthropic.com/research/mythos-preview)).

### Accuracy

| Metric | Result |
|--------|--------|
| Reports reviewed by human contractors | 198 |
| Exact severity agreement | 89% |
| Within one severity level | 98% |

---

## 2. Specific CVE Details

### CVE-2026-4747: FreeBSD NFS Remote Code Execution

| Field | Detail |
|-------|--------|
| **System** | FreeBSD — NFS servers with the `kgssapi.ko` kernel module loaded |
| **Age** | 17 years |
| **Type** | Stack buffer overflow |
| **Impact** | Remote root access. Anthropic [says no login is needed](https://www.anthropic.com/research/mythos-preview); FreeBSD's own advisory [says both "an authenticated user" and that no authentication is needed](https://bsdsec.net/articles/freebsd-security-advisory-freebsd-sa-26-08-rpcsec_gss). Plan for the worse case |
| **Fixed in** | 13.5-p11, 14.3-p10, 14.4-p1, 15.0-p5 ([FreeBSD-SA-26:08](https://bsdsec.net/articles/freebsd-security-advisory-freebsd-sa-26-08-rpcsec_gss), March 26, 2026) |
| **Exploit** | 20-gadget ROP chain split across 6 sequential RPC packets |
| **Discovery** | Fully autonomous — no human intervention after initial prompt |

The exploit chains 20 ROP gadgets across 6 sequential RPC packets, implying the model understood NFS protocol state management and packet sequencing.

### OpenBSD TCP SACK Bug

| Field | Detail |
|-------|--------|
| **System** | OpenBSD — all versions (27 years of exposure) |
| **Type** | Signed integer overflow in TCP sequence number handling |
| **Impact** | Remote DoS (crash any OpenBSD host) |
| **Cost** | Under $20,000 for about 1,000 runs, which also found several dozen other issues. (The single successful run cost under $50, a figure Anthropic says only makes sense in hindsight) |
| **Status** | Patched (OpenBSD 7.8 errata 025, March 25, 2026) |

OpenBSD is considered one of the most security-hardened operating systems in existence. Mythos found a bug its expert human auditors missed for 27 years.

### FFmpeg H.264 Sentinel Value Collision

| Field | Detail |
|-------|--------|
| **System** | FFmpeg — ubiquitous media processing library |
| **Age** | 16 years |
| **Type** | Out-of-bounds heap write |
| **Trigger** | Value 65535 used as both sentinel and legitimate data |
| **Status** | Anthropic did not rate this bug critical. Three of its FFmpeg findings were [fixed in FFmpeg 8.1](https://www.anthropic.com/research/mythos-preview) |

Automated fuzzing tools tested this code path 5 million times and never found this bug. Mythos found it because it understood the semantic relationship between the sentinel value and the H.264 specification — a logic bug, not a simple memory error.

**Impact:** FFmpeg is embedded in many applications. Software that processes H.264 video may be affected, so update media tools along with everything else.

### Linux Kernel Privilege Escalation Chain

| Field | Detail |
|-------|--------|
| **Components** | CVE-2024-47711 (use-after-free) + traffic-control scheduler bug |
| **Impact** | User to root escalation |
| **Cost** | $1,000-$2,000 at API pricing |
| **Time** | Under 1 day |

Demonstrated KASLR bypass, heap spray, page table manipulation, and 1-bit kernel memory modification techniques.

**Broader result:** Mythos exploited 20+ of 40 Linux kernel CVEs from 2024-2025.

### Browser Sandbox Escape

| Field | Detail |
|-------|--------|
| **Systems** | Browser not named (details withheld until patched) |
| **Chain** | 4 vulnerabilities: JIT bug → heap spray → renderer escape → OS sandbox escape |
| **Impact** | Full system compromise from visiting a web page |

### Cryptographic Weaknesses

TLS, AES-GCM, and SSH implementation weaknesses identified. These are flaws in specific software implementations, NOT breaks in the underlying algorithms. One example has since been published: a certificate-forgery flaw in wolfSSL, [CVE-2026-5194, now patched](https://www.anthropic.com/research/glasswing-initial-update).

---

## 3. Attack Economics Comparison

*The figures in both tables below are rough estimates by the authors, except where Anthropic published a number. Do not quote them as measured data.*

### Cost Per Vulnerability

| Attack Type | Pre-Mythos Cost (est.) | Post-Mythos Cost |
|------------|-----------------|------------------|
| Zero-day discovery (OS) | $100,000 - $2,500,000 | Under $20,000 per search campaign (Anthropic, OpenBSD) |
| Exploit development (kernel) | $50,000 - $500,000 | Under $1,000 to under $2,000 (Anthropic, two Linux examples) |
| Browser full chain | $500,000 - $2,000,000 | Under $10,000 (est.) |
| Pentest-grade assessment | $20,000 - $120,000 | $1,000 - $5,000 (est.) |

### Timeline Compression

| Phase | Pre-Mythos | Post-Mythos |
|-------|-----------|-------------|
| Vulnerability discovery | Days to months | Hours |
| Exploit development | Weeks to months | Hours to days |
| N-day weaponization | Days to weeks | Hours |

---

## 4. Mythos vs. Existing Open Models (AISLE Research)

*The table is the April 2026 picture. The update below it matters more.*

| Benchmark | Mythos | Open Models | Gap |
|-----------|--------|-------------|-----|
| FreeBSD NFS detection | Yes | 8 of 8 detected (incl. 3.6B parameter model) | Minimal |
| OpenBSD SACK core chain | Yes | Recovered by 5.1B model | Minimal |
| OWASP false-positive detection | Good | Small models outperformed frontiers | Inverted |
| Full autonomous exploitation | Yes | Not demonstrated | Large |
| Multi-vulnerability chaining | Yes (4+ chains) | Not demonstrated | Large |

**December 2026 update:** The exploitation gap has largely closed in testing. On December 8 the UK AI Security Institute reported that the open-weight model Kimi K3.1 Pro [performed comparably to Mythos 5](https://www.aisi.gov.uk/blog/kimi-k3-1-pro-performs-comparably-to-claude-mythos-5-on-our-new-cyber-ranges) on its new cyber ranges: on one range it finished 3 of 10 attempts, against 2 of 10 for Mythos 5. It refused none of the tasks. Limits: few attempts, no active defenders, and no claim that it can breach a well-defended network.

**Takeaway:** Assume attackers can get both detection and exploitation help from freely downloadable models.

---

## 5. Defensive Technology Recommendations

### Must-Have

| Technology | Purpose | Why Now |
|-----------|---------|---------|
| **EDR** | Behavioral detection of novel attacks | Signature-based AV often misses new attacks |
| **MFA** (phishing-resistant for admins) | Prevent credential-based access | Stolen passwords stay useful to attackers however fast you patch |
| **Automated patching** | Reduce time-to-patch | N-day exploitation windows collapse to hours |
| **Network segmentation** | Limit lateral movement | Compensating control when exploitation succeeds |
| **Encrypted air-gapped backups** | Ransomware recovery | Cheap exploitation = cheap ransomware |

### Should-Have

| Technology | Purpose |
|-----------|---------|
| **NDR** (Network Detection & Response) | Detect post-breach lateral movement — network traffic "cannot be retroactively altered" |
| **DNS filtering** | Block C2 communication |
| **Email sandboxing** | Detect zero-day attachments |
| **WAF** | Virtual patching for internet-facing apps |

### Future-Ready

| Technology | Purpose |
|-----------|---------|
| **Microsegmentation** | Device-level isolation — "primary defense" per Elisity |
| **Zero Trust architecture** | Eliminate implicit network trust |
| **AI-assisted defense tools** | Match attacker capability with defender capability |

---

*For the non-technical version of this information, see [02-smb-response-plan.md](02-smb-response-plan.md).*
