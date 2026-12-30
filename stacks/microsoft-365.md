# Microsoft 365 / Entra ID (formerly Azure AD) Security Hardening Guide

*Educational only, provided "as is." Not professional advice. See the [full disclaimer](../README.md).*

**For organizations using Microsoft 365 for email, files, and identity in the post-Mythos era.**

Microsoft 365 is the front door to most small businesses. If an attacker owns your M365 tenant, they own your email, your files, your contacts, and your identity. Harden it.

> **Act now (as of 29 December 2026)**
>
> - **Scanners, copiers and accounting software may stop sending email.** Microsoft is turning off basic authentication for SMTP AUTH by default in existing tenants at the end of December 2026. Admins can turn it back on for now; a final removal date is due in 2027 ([Microsoft Exchange team](https://techcommunity.microsoft.com/blog/Exchange/updated-exchange-online-smtp-auth-basic-authentication-deprecation-timeline/4489835)). Move devices to OAuth, SMTP relay or another mail service.
> - **On-premises Exchange Server: CVE-2026-145693** is being exploited through emails opened in Outlook on the web. It entered the [CISA KEV catalog](https://www.cisa.gov/known-exploited-vulnerabilities-catalog) on December 7, 2026. There is only a mitigation so far. The December 2026 Exchange updates [do not include the permanent fix](https://techcommunity.microsoft.com/blog/exchange/released-december-2026-exchange-server-security-updates/4579442): install them anyway, and confirm the Exchange Emergency Mitigation service applied the mitigation and that it is still on. Exchange 2016 and 2019 are not expected to get a fix. Exchange Online is not affected ([Help Net Security](https://www.helpnetsecurity.com/2026/12/07/exchange-server-zero-day-cve-2026-145693-exploited/)).
> - **On-premises SharePoint:** seven flaws added to KEV since April 2026, including CVE-2026-45659 (used in ransomware attacks). Patch it, take it off the internet, and check for compromise.
> - **Outlook desktop: CVE-2026-124194** (KEV November 10, 2026). Make sure Office updates are installing.

---

## 1. Identity and Access (Entra ID)

### MFA Enforcement — Non-Negotiable

MFA must be enforced, not just available. Check:

- [ ] **Security Defaults enabled** (minimum) — forces MFA for all users
  - entra.microsoft.com → Entra ID → Overview → Properties → Manage security defaults → Enabled
- [ ] **Or Conditional Access policies** (better) if you have Entra ID P1 or P2 (P1 is included in Business Premium). Security defaults must be off to use them, so create the policies first:
  - Require MFA for all users on all cloud apps
  - Require MFA for all admin roles always
  - Block legacy authentication protocols (they bypass MFA)

```
Conditional Access → New Policy:
  Users: All users   (EXCLUDE your two break-glass admin accounts)
  Cloud apps: All cloud apps
  Conditions: None
  Grant: Require multi-factor authentication
  Session: Sign-in frequency = 24 hours
  Enable policy: Report-only first; switch to On after checking the sign-in logs
```

> **Do not lock yourself out.** A policy for "all users" with no exclusions can shut out every admin. Exclude two break-glass accounts, protect them with hardware keys or passkeys, and test them. Microsoft's own mandatory MFA for Azure and admin tools applies to break-glass accounts too.

- [ ] **Block legacy auth protocols** — this is critical. Password-only sign-in over older protocols cannot prompt for MFA. Most are already off in Exchange Online; SMTP AUTH is the last one (see the notice above).
  - Conditional Access → New Policy → Conditions → Client apps → Check "Exchange ActiveSync clients" and "Other clients" → Block

### Admin Account Security

- [ ] All Global Admin accounts have MFA enforced (no exceptions)
- [ ] Global Admin accounts are cloud-only (not synced from on-prem AD)
- [ ] Global Admin accounts have no mailbox (reduces phishing risk)
- [ ] Separate admin accounts from daily-use accounts (admins log in with admin@... only for admin tasks)
- [ ] Two emergency "break glass" admin accounts exist, documented, secured with hardware keys or passkeys, and tested
- [ ] Review admin role assignments: Entra admin center → Roles & admins → check each role

### User Access Review

- [ ] Disable all inactive accounts (no sign-in in 90+ days)
  - Entra admin center → Users → add the "Last sign-in" column (needs P1) → disable inactive. Skip break-glass and service accounts
- [ ] Remove guest accounts that are no longer needed
- [ ] Review and remove app consent grants users have approved
  - Entra admin center → Enterprise applications → Consent and permissions; set user consent to "verified publishers only" or off

---

## 2. Email Security (Exchange Online)

### Anti-Phishing

AI-written phishing is often impossible to spot by eye. Defense must be technical, not visual.

Safe Links and Safe Attachments need Defender for Office 365 (included in Business Premium). The simplest route is Defender portal → Email & collaboration → Policies & rules → Threat policies → **Preset security policies** → Standard.

- [ ] **Safe Links** enabled — rewrites URLs to check at click time
  - security.microsoft.com → Threat policies → Safe Links
- [ ] **Safe Attachments** enabled — detonates attachments in sandbox
  - security.microsoft.com → Threat policies → Safe Attachments
- [ ] **Anti-phishing policy** configured:
  - Impersonation protection for key users (CEO, CFO, controller)
  - Impersonation protection for your domain
  - Mailbox intelligence enabled
  - First-contact safety tip enabled
- [ ] **External email tagging** enabled — Outlook shows an "External" label on outside emails
  - Exchange Online PowerShell: `Set-ExternalInOutlook -Enabled $true`

### DMARC / DKIM / SPF

- [ ] **SPF record** published in DNS:
  ```
  v=spf1 include:spf.protection.outlook.com -all
  ```
- [ ] **DKIM** enabled for your domain:
  - security.microsoft.com → Email authentication settings → DKIM → Select domain → Enable
- [ ] **DMARC record** published in DNS:
  ```
  v=DMARC1; p=reject; rua=mailto:dmarc-reports@yourdomain.com
  ```

> **SPF and DMARC can block your own mail.** Publish only one SPF record, and list every service that sends as your domain (invoicing, payroll, newsletters, copiers) before using `-all`. Start DMARC at `p=none`, read the reports for a few weeks, then move to `quarantine` and `reject`.

### Mailbox Audit

- [ ] Mailbox auditing is enabled (on by default since 2019, but verify)
- [ ] Audit log search is enabled in the Microsoft Purview portal
- [ ] Mail forwarding rules are reviewed — attackers create forwarding rules to exfiltrate email silently
  ```powershell
  # Needs the ExchangeOnlineManagement module
  Connect-ExchangeOnline

  # Find mailboxes that forward mail (both kinds of forwarding)
  Get-Mailbox -ResultSize Unlimited | Where-Object {$_.ForwardingSmtpAddress -or $_.ForwardingAddress} |
    Select-Object Name, ForwardingSmtpAddress, ForwardingAddress
  
  # Find all inbox rules that forward mail
  Get-Mailbox -ResultSize Unlimited | ForEach-Object {
    Get-InboxRule -Mailbox $_.UserPrincipalName | 
    Where-Object {$_.ForwardTo -or $_.ForwardAsAttachmentTo -or $_.RedirectTo}
  }
  ```

---

## 3. File Security (SharePoint / OneDrive)

- [ ] **External sharing** restricted (warn staff first if clients use shared links) to specific domains or disabled entirely
  - SharePoint admin center → Policies → Sharing → Most restrictive that works for your business
- [ ] **Anonymous sharing links** disabled or set to expire
- [ ] **DLP policies** configured for sensitive data (SSN, account numbers, tax IDs)
  - Microsoft Purview → Data Loss Prevention → Policies
- [ ] **Sensitivity labels** applied to confidential documents
- [ ] **File activity audit** — know who accessed what
  - Microsoft Purview portal → Audit → Search for file and page activities

---

## 4. Device Security

- [ ] **Microsoft Intune** (if available) managing all devices
- [ ] **BitLocker** enabled on all Windows devices (full disk encryption)
- [ ] **Device compliance policies** — block access from non-compliant devices
- [ ] **Remote wipe capability** tested — can you wipe a lost laptop?
- [ ] **Windows Update for Business** configured — automated patching

---

## 5. Monitoring and Alerts

Set up these alerts in the Microsoft Defender portal (security.microsoft.com); some need Entra ID P2 or a higher Defender plan:

- [ ] Alert on impossible travel (user logs in from two countries within an hour)
- [ ] Alert on mass file downloads (data exfiltration indicator)
- [ ] Alert on new inbox forwarding rules (attacker persistence)
- [ ] Alert on admin role changes (privilege escalation)
- [ ] Alert on failed MFA attempts (brute force indicator)
- [ ] Review Microsoft Secure Score weekly and act on recommendations
  - security.microsoft.com → Secure Score

---

## 6. Mythos-Specific Concerns

Microsoft was a Glasswing founding partner; the program was [folded into Anthropic's Cyber Verification Program on October 6, 2026](https://www.anthropic.com/news/cyber-verification-program). But:

- AI scanning covers Microsoft's **code**, not your **configuration**
- A perfectly patched Exchange Online is still vulnerable if you have no MFA, forwarding rules to attacker mailboxes, and external sharing enabled
- Microsoft products still lead the [CISA KEV catalog](https://www.cisa.gov/known-exploited-vulnerabilities-catalog): 27 entries were added between April 23 and December 28, 2026, more than any other vendor. Make sure updates are installing on every device

**Your configuration is your responsibility. Microsoft's code is theirs.**

---

## Quick Wins (Do Today)

1. Enable Security Defaults (if no Conditional Access) — 5 clicks; check SMTP AUTH devices first
2. List every device and app that sends mail with a username and password, and move it off SMTP AUTH
3. Run the forwarding rule PowerShell audit — 2 commands
4. Check your DMARC record — 1 DNS lookup
5. Review Secure Score — 1 URL visit

---

*This guide covers Microsoft 365 Business and Enterprise plans. Some features require specific license tiers (Entra ID P1/P2, Defender for Office 365). Check your plan.*
