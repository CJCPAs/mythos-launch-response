# Google Workspace Hardening Reference

## Critical Checks

1. **2-Step Verification enforced** — Admin console → Security → 2-Step Verification → Enforcement On
2. **App passwords audited** and removed where possible (they skip the 2-Step prompt). The old "less secure apps" toggle no longer matters: Google ended that sign-in on May 1, 2025
3. **Advanced Protection** enrolled for high-risk users (CEO, CFO, controller)
4. **Anti-phishing protections** enabled — Admin → Apps → Gmail → Safety → all protections on
5. **DMARC/DKIM/SPF** configured:
   - SPF: `v=spf1 include:_spf.google.com -all`
   - DKIM: Admin → Apps → Gmail → Authenticate email → Generate + enable
   - DMARC: `v=DMARC1; p=reject; rua=mailto:dmarc@domain.com`
   - One SPF record only; list every sender (payroll, invoicing, copiers) before `-all`. Start DMARC at `p=none`, read reports, then `quarantine`, then `reject`
6. **External sharing restricted** — Admin → Apps → Drive → Sharing settings
7. **OAuth app grants reviewed** — Admin → Security → API Controls → App Access Control
8. **Auto-forwarding disabled or monitored** — Admin → Apps → Gmail → Auto-forwarding
9. **DLP rules** configured for sensitive data patterns (SSN, credit card, tax ID)
10. **Alert Center** configured for suspicious login, phishing, device compromise

## Mythos Context

Google was a Glasswing founding partner. Chrome zero-days still entered KEV on June 9, September 4, September 9 and November 10, 2026. Verify Chrome auto-update on all machines, **and relaunch the browser** so updates apply. Review OAuth grants — a compromised third-party app bypasses all other security.
