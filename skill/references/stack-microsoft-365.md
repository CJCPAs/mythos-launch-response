# Microsoft 365 Hardening Reference

## Critical Checks

1. **Security Defaults or Conditional Access** — MFA must be enforced, not optional
   - entra.microsoft.com → Entra ID → Overview → Properties → Manage security defaults
   - Or Conditional Access (Entra ID P1) with MFA for all users on all apps. **Exclude two break-glass admin accounts and start in report-only mode, or everyone can be locked out**
2. **Block legacy authentication** — password-only protocols cannot prompt for MFA. **SMTP AUTH basic auth is off by default in existing tenants from the end of December 2026**: find scanners, copiers and apps that send mail this way and move them to OAuth or a relay
   - Conditional Access → Client apps → Block Exchange ActiveSync + Other
3. **Safe Links + Safe Attachments** enabled (needs Defender for Office 365; use Preset security policies → Standard)
4. **DMARC/DKIM/SPF** configured:
   - SPF: `v=spf1 include:spf.protection.outlook.com -all`
   - DKIM: security.microsoft.com → Email authentication settings → DKIM → Enable
   - DMARC: `v=DMARC1; p=reject; rua=mailto:dmarc@domain.com`
   - One SPF record only; list every sender (payroll, invoicing, copiers) before `-all`. Start DMARC at `p=none`, read reports, then `quarantine`, then `reject`
5. **Mail forwarding rules audited** (PowerShell):
   ```
   Get-Mailbox -ResultSize Unlimited | Where-Object {$_.ForwardingSmtpAddress -or $_.ForwardingAddress}
   ```
6. **External sharing restricted** in SharePoint/OneDrive
7. **Admin accounts** — dedicated, cloud-only, no mailbox, MFA with hardware key
8. **Secure Score** reviewed weekly at security.microsoft.com
9. **On-premises Exchange or SharePoint?** Urgent. Exchange CVE-2026-145693 is exploited (KEV Dec 7, 2026) with only a mitigation: the December 2026 Exchange updates do not include the permanent fix, so confirm the Emergency Mitigation service applied it and it is still on. SharePoint has had seven KEV entries since April 2026: patch, take it off the internet, check for compromise

## Mythos Context

Microsoft was a Glasswing founding partner. It also had the most new KEV entries of any vendor from April 23 to December 28, 2026 (27). Ensure updates are installing. Configuration is the user's responsibility.
