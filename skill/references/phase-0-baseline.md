# Phase 0: Baseline Security Verification

Walk through each section interactively with the user. Record PASS/FAIL/WARN for each check.

## 0.1 Patch Currency

Check every component against latest security patches:

1. Operating system — is it current? Is it still receiving security updates? Is a reboot pending? (Windows 10 free support ended Oct 14, 2025; Windows 11 24H2 Home/Pro ended Oct 13, 2026)
2. Web browsers — auto-update verified (not assumed), and browser relaunched since the last update?
3. Business software — all applications current?
4. Runtime/framework versions — Node.js, Python, etc. current?
5. Database engine — current version with security patches?
6. Network equipment firmware — router, firewall, VPN appliance, switches, NAS updated?
7. Remote support tools used by the IT provider (ScreenConnect, SimpleHelp, BeyondTrust, N-central) — on the latest version?

**Check exploited flaws first.** Compare the user's products with the CISA KEV catalog (https://www.cisa.gov/known-exploited-vulnerabilities-catalog). If the repo is available: `bash scripts/check-cisa-kev.sh [vendor]`. Anything both internet-facing and in KEV: fix within 3 days, then check for signs of compromise.

Notable flaws from the April 2026 Mythos disclosures (historical; not in KEV as of Dec 28, 2026 where a CVE is given):
- CVE-2026-4747 (FreeBSD RPCSEC_GSS / NFS, CVSS 8.8) — fixed in 13.5-p11, 14.3-p10, 14.4-p1, 15.0-p5
- OpenBSD TCP SACK (Errata 025) — affects OpenBSD
- FFmpeg H.264 sentinel collision — affects anything processing video
- Linux kernel CVE-2024-47711 chain — affects Linux servers
- Browser and TLS/SSH library flaws — covered by keeping browsers and system packages current

**CRITICAL gate:** Any product with an unpatched KEV-listed flaw, or any internet-facing system out of support = FAIL. Fix before proceeding. Other missing patches = WARN with a date to fix.

## 0.2 MFA Verification

Check MFA is ENABLED AND ENFORCED (not just available) on:

1. Email (Gmail, Outlook, etc.) — this is #1 priority
2. Password manager
3. Banking and financial services
4. Cloud hosting (AWS, Vercel, Supabase, etc.)
5. Domain registrar
6. Code repository (GitHub, etc.)
7. Accounting software (QuickBooks, Xero, etc.)
8. VPN / remote access

Prefer passkeys or hardware keys for admins and finance. Codes and push prompts can be phished.

**CRITICAL gate:** Email without MFA = FAIL. Banking without MFA = FAIL. Fix before proceeding.

## 0.3 Password and Credential Hygiene

1. Password manager deployed for all team members?
2. No shared passwords?
3. No password reuse across accounts?
4. API keys rotated within 90 days, or replaced with short-lived credentials? (Do not force routine password changes on people; change on compromise or departure)
5. All inactive user accounts disabled?
6. All former employee access revoked?
7. Check haveibeenpwned.com for all business email addresses

**CRITICAL gate:** No password manager = FAIL. Known compromised credentials unfixed = FAIL.

## 0.4 Backup and Recovery

1. Backups exist for all critical data?
2. At least one backup is air-gapped (physically disconnected)?
3. Backup restore tested within last 90 days?
4. Recovery Time Objective (RTO) documented?
5. Incident response plan documented?
6. IR plan accessible when email is down?
7. Contact list for IR (legal, insurance, IT, law enforcement) documented?

**CRITICAL gate:** No backups = FAIL. Untested backups = WARN (test within 7 days).

## 0.5 Network Basics

1. No RDP (port 3389) exposed to the internet?
2. No database ports exposed to the internet?
3. Guest Wi-Fi separated from business network?
4. Default passwords changed on all network equipment?
5. UPnP disabled on router?

**CRITICAL gate:** Exposed RDP = FAIL. Fix immediately.

## Completion Gate

Do NOT proceed to Phase 1 until ALL CRITICAL items pass. Present summary:

| Section | Status | Critical Items |
|---------|--------|---------------|
| 0.1 Patches | PASS/FAIL | |
| 0.2 MFA | PASS/FAIL | |
| 0.3 Credentials | PASS/FAIL | |
| 0.4 Backups | PASS/FAIL | |
| 0.5 Network | PASS/FAIL | |
