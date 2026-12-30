# Honeytokens and Deception

*Educational only, provided "as is." Not professional advice. See the [full disclaimer](../README.md).*

**Date:** April 17, 2026
**Last Updated:** December 2026
**Audience:** SMBs, IT teams, security leaders
**Maps to:** SANS/CSA Priority Action PA9 — Build a Deception Capability (next 90 days)

---

## The Core Idea in One Sentence

**A honeytoken is bait that has no legitimate reason to be touched — so if anyone touches it, you know something is wrong.**

Unlike detection systems that try to distinguish attacker behavior from normal behavior (hard), honeytokens work because a real user has zero reason to click a file called `passwords_backup.kdbx` they've never seen before, or log into an AWS account they don't know exists. Any interaction is, by definition, malicious or mistaken.

Honeytokens tell you about a break-in. They do not stop one. Do MFA, patching and backups first.

In the post-Mythos landscape, honeytokens matter more than before. AI-assisted attackers move at machine speed and often operate via automated agents — which scan, enumerate, and exfiltrate indiscriminately. We expect fast, automated attackers to trip bait more often than careful human attackers, though we know of no published measurement.

---

## What a Good Honeytoken Program Looks Like

| Layer | Example Bait | If Tripped, It Means |
|-------|-------------|----------------------|
| **File system** | `customer_database_backup.csv` on a shared drive | Someone is browsing shares they shouldn't |
| **Cloud storage** | A canary AWS access key in `~/.aws/credentials` | Credential theft on a developer workstation |
| **Directory/AD** | A powerless account that *looks* like an admin account and that no one ever logs into | Domain enumeration and credential-attack attempts |
| **Email** | A fake internal contact list including bait addresses | Email system compromise or data exfiltration |
| **Code repos** | A Canarytokens AWS key committed to a private repo (never a real key, even a rotated one) | Repo cloning and secret-scanning by attackers |
| **Database** | A row with fake PII tied to a specific identifier | Data-exfiltration queries |
| **Web app** | A hidden admin URL that returns a canary | Attacker reconnaissance |

The test of a good honeytoken: **would a normal user, or a normal internal script, ever touch this?** If yes, it's not a honeytoken — it's a false-positive factory.

---

## Free Tools to Start Today

### Thinkst Canarytokens (Free Tier)

**URL:** https://www.canarytokens.org

The easiest on-ramp. Free. Hosted by Thinkst Labs (the people who built Canary). No signup required.

Token types it generates:
- DNS canaries (alerts when a specific DNS name is looked up)
- AWS API keys (alerts when the key is used anywhere)
- Microsoft Word / Excel / PDF docs (alerts when opened)
- Web bug URLs (alerts when visited)
- MySQL / SQL Server dump files (alerts when imported)
- Slow redirect URLs
- Cloned website alerts
- Kubernetes config
- Azure login certificates

**Setup time:** ~10 minutes per token. You get an email or webhook alert when tripped.

### Thinkst Canary (Paid — for organizations that can spend)

**URL:** https://canary.tools

A physical or virtual appliance that impersonates a whole fake server (Windows file server, Linux SSH, router, network share). Attackers scanning your network find it first and trip alerts. ~$7,500/year minimum. Worth it for organizations with real sensitive data.

### DNS Canary via Your Own Domain (Free, DIY)

If you own a domain, you can build DIY DNS canaries:
1. Create a hard-to-guess subdomain like `finance-backups-7f3k.[yourdomain].com`
2. Delegate it (an NS record) to a DNS server you run that logs queries. An ordinary DNS record at your registrar will not log lookups
3. Put the name inside a bait file or config. Any lookup = someone read the bait

Most small businesses should use the free Canarytokens DNS token instead. It does the same job without a server.

---

## Starter Honeytoken Deployment (for an SMB)

You can deploy a meaningful starter set in an afternoon. In priority order:

### 1. Credential honeytoken in your password manager (10 minutes)
Create a fake entry named something like "AWS — Ops Admin" in Bitwarden/1Password, and paste a Canarytokens AWS key or web-bug link into it. If anyone uses the key or opens the link, someone has read your vault. The bait has to carry its own alarm, because opening an entry does not normally send an alert.

### 2. Canary AWS key on your bookkeeper's workstation (15 minutes)
Generate a Canarytokens AWS key. Save it to `C:\Users\[bookkeeper]\.aws\credentials` (Windows) or `~/.aws/credentials` (Mac). If that file already exists, the person uses AWS: do not overwrite it. If anyone uses that key, your bookkeeper's machine is compromised.

### 3. Canary document on your shared drive (10 minutes)
Create a Word doc named `Q4 2026 Payroll Backup — DO NOT DELETE.docx` using Canarytokens. Upload to the same shared folder as real payroll data. Anyone browsing the share and opening files they shouldn't will usually trip the alert (the file has to be opened in a program with internet access).

### 4. Fake AD admin account (30 minutes, if you have Active Directory)
Create `svc_backup_admin` or similar. **Do not give it any real privileges, and never add it to Domain Admins.** A working admin account kept as bait is a gift to an attacker. The name is the bait. Set a 100-character random password, deny it logon rights, and alert on failed and successful logon attempts for that name (Windows Security events 4624, 4625, 4768, 4771). Never use it. Any login attempt is a red alert.

### 5. Canary in your customer database (30 minutes)
Insert a row with a fake customer named something like "Alexandra Ziegler" with a unique, distinctive email. Use an address on a domain you control that is used nowhere else, and forward its mail to your response lead. If that address ever receives mail, or shows up in a [Have I Been Pwned](https://haveibeenpwned.com) alert, the customer list has leaked. This warns you late, but it costs nothing. Exclude the row from billing, mailings and reports.

---

## Rules for Honeytokens That Actually Work

1. **Make them plausible.** A file named `hackme.txt` will be ignored. A file named `2026_Q4_payroll_final.xlsx` placed where real payroll lives will not.
2. **Make them irresistible to automated tooling.** AI-assisted attacker agents scan for `.env`, `credentials`, `backup`, `database`, `payroll`, `admin`, `keys`, `secrets`. Use those names.
3. **Put them where real data is.** A canary on an isolated network that no one visits catches little. A canary alongside real data catches far more.
4. **Tell no one except the response lead.** Honeytoken effectiveness degrades as awareness spreads. Keep the list in a sealed document, not in the company wiki.
5. **Test the alert path once a quarter.** A silent canary is worse than no canary.
6. **Treat any trip as a P1 incident until proven otherwise.** Don't downgrade "probably a curious employee" without investigation. The whole point of honeytokens is that the trip itself is high-signal.

---

## What Honeytokens Do NOT Replace

- **Perimeter security** (firewall, EDR, patching) — honeytokens detect late-stage compromise
- **Backups** — honeytokens don't recover data, they just tell you data was touched
- **Incident response plans** — when a canary trips, you need a playbook ready
- **MFA** — honeytokens catch attackers who are already in; MFA keeps them out

Think of honeytokens as the smoke detectors of your security program. You still need the fire extinguisher and the escape route.

---

## Named Example: What a Canary Would Have Caught at Vercel *(added in v1.6.0)*

On April 19, 2026, Vercel disclosed that attackers pivoted through a compromised third-party AI tool (Context.ai) into a Vercel employee's Google Workspace, then into Vercel internal systems, and enumerated customer environment variables that were not marked "sensitive." Vercel's own monitoring did not catch the pivot because the attacker activity looked like legitimate employee activity.

**What a well-placed honeytoken would have done:**

A canary environment variable named something like `INTERNAL_PROD_DB_URL` or `LEGACY_ADMIN_TOKEN` — placed on a representative Vercel project, wired to a Canarytokens DNS trigger or HTTP canary — could have warned Vercel's customers once the attacker *used* the stolen value. **Correction (December 2026):** earlier versions of this page said the canary would fire the moment environment variables were listed. That was wrong. Reading or copying a variable triggers nothing. The alert fires only when someone tries the key, opens the link, or connects to the hostname inside it. A canary AWS key is the strongest choice, because attackers tend to test stolen keys.

**Why this works:** the attacker does not know which variables are real and which are bait. Automated agentic attackers — and increasingly human attackers relying on LLM assistance — tend to dump everything and sort later. The bait goes into the pile with the real data, and the alarm goes off when they start testing what they took.

**Takeaway:** For any platform where you store environment variables or secrets in cloud panels (Vercel, Railway, Fly, Render, Cloudflare Pages, Netlify, GitHub Codespaces secrets), plant at least one canary env var per project. It is free and takes 10 minutes. Mark real secrets as Secret (Vercel's name since August 2026 for "sensitive"); that is the control that protected data in this incident.

**Primary source:** https://vercel.com/kb/bulletin/vercel-april-2026-security-incident

---

## Why This Matters More After Mythos

Three specific post-Mythos reasons to deploy honeytokens this quarter:

1. **Automated agentic attackers scan aggressively.** AI-driven attack agents are not careful. (Picus Security reported in April 2026 that one LLM attack chain hit 2,500 organizations in under an hour; we have not confirmed that figure elsewhere.) They scan fast, enumerate shares, and dump credentials. That makes them likely to trip honeytokens.

2. **The discovery-to-exploitation window collapsed.** You do not have time to retrofit detection after an attacker is already in. Honeytokens deployed today detect tomorrow's attack.

3. **SANS Priority Action PA9 calls for it explicitly.** The April 2026 joint briefing lists deception as a priority action for the first 90 days. See [docs/17-industry-consensus-framework.md](17-industry-consensus-framework.md) for the full framework.

---

## A 90-Day Deception Capability Plan

| Week | Action | Cost |
|------|--------|------|
| 1 | Deploy 5 free Canarytokens (credential, AWS key, Word doc, DNS, web bug) | Free |
| 2 | Document alert escalation path; test every token | Free |
| 3-4 | Add one AD honey-account (if applicable) and one database canary row | Free, ~2 hours labor |
| 5-8 | Identify 3 places normal users never reach; place a canary in each | Free |
| 9-10 | Review trip log; retire any false-positive-prone tokens; replace with better bait | Free |
| 11-12 | If budget allows, evaluate Thinkst Canary appliance or equivalent | $7.5K/year if purchased |

By day 90 you should have ~10 active honeytokens covering credentials, files, network, database, and cloud — for under $100 out-of-pocket and <10 hours of labor.

---

## Further Reading

- Thinkst Labs research and blog: https://blog.thinkst.com
- MITRE ATT&CK — Deception techniques: https://attack.mitre.org
- "The Canary Guide" (Thinkst, free PDF after email signup)
- NIST SP 800-53 SC-26 (Honeypots) — formal US federal control

---

*Part of the mythos-launch-response community response plan. Contributions welcome — particularly specific deployment guides for AD, Azure, and Google Workspace environments.*
