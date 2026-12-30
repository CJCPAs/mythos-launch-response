# Incident Response Contact Sheet

**Print this. Fill it in. Store it somewhere accessible when your email is down.**

---

## Internal Contacts

| Role | Name | Phone | Email | Backup |
|------|------|-------|-------|--------|
| Incident Commander | | | | |
| IT Lead / MSP | | | | |
| Business Owner / CEO | | | | |
| Office Manager | | | | |

## External Contacts

| Service | Company | Phone | Policy/Account # |
|---------|---------|-------|-----------------|
| Cyber Insurance | | | |
| Legal Counsel | | | |
| IT Support / MSP | | | |
| Incident Response Firm | | | |
| Bank (fraud department) | | | |
| Domain Registrar | | | |

## Law Enforcement

| Agency | Contact | When to Call |
|--------|---------|-------------|
| FBI IC3 | ic3.gov | All cyber incidents. Online reports only: if money was wired, **call your bank first** |
| FBI Local Field Office | | Major incidents, ransomware |
| CISA | cisa.gov/report | Ransomware and serious intrusions (free federal help) |
| Local Police (non-emergency) | | If physical security involved |
| State Attorney General | | Data breach notification (check your state's requirements) |

## Key System Access

**Store this securely. Do NOT leave it taped to a monitor.**

| System | Admin URL | Who Has Access |
|--------|----------|---------------|
| Email admin | | |
| Cloud hosting | | |
| Domain / DNS | | |
| Firewall / router | | |
| Backup system | | |
| Website CMS | | |

## Breach Notification Requirements

| Obligation | Deadline | Contact |
|-----------|----------|---------|
| State data breach law | (varies by state — look up yours) | State AG office |
| HIPAA (if health data) | Without unreasonable delay, no later than 60 days after discovery | Affected people and HHS |
| **FTC Safeguards Rule** (covers tax preparers, many accounting firms, lenders and other non-bank financial businesses) | As soon as possible, no later than 30 days after discovery, if unencrypted information of 500 or more consumers was acquired | [FTC](https://www.ftc.gov/business-guidance/resources/safeguards-rule-what-your-business-needs-know) |
| Client tax data stolen | Immediately | IRS Stakeholder Liaison for your state; state tax agencies (StateAlert@taxadmin.org). See the [tax firm page](../docs/20-tax-and-accounting-firms.md) |
| PCI DSS (if card data) | Immediately | Payment processor |
| Client notification | Per contract terms | Check each client agreement |
| Cyber insurance | Per policy terms (often 24-72 hours) | See above |

## First 60 Minutes Checklist

If you suspect a breach, do these in order:

1. [ ] **Don't panic.** Follow this sheet.
2. [ ] **Call the Incident Commander** (top of this page)
3. [ ] **Do NOT turn off compromised systems** (preserves forensic evidence) — unless actively spreading (ransomware)
4. [ ] **Disconnect compromised systems from the network** (unplug ethernet, disable Wi-Fi)
5. [ ] **Change passwords** for any accounts that may be compromised — from a DIFFERENT device — and sign out all sessions
6. [ ] **Call your cyber insurance carrier** — they often have an IR firm on retainer for you
7. [ ] **Document everything** with timestamps: what you observed, when, what actions you took
8. [ ] **Do NOT communicate about the incident via potentially compromised systems** — use personal phones if needed
9. [ ] **Do NOT pay ransom** without consulting legal counsel and your insurance carrier first (paying a sanctioned group can itself be illegal)
10. [ ] **Preserve evidence** — don't delete logs, don't wipe systems, don't "clean up"

---

*Legal deadlines above are a starting point as of December 2026. Have your attorney confirm which apply to you.*

*Fill this out now, while nothing is happening. The worst time to look up your insurance policy number is during a breach.*

---

*Template only, provided "as is." It is not professional or legal advice and may not meet the rules that apply to you. Adapt it and have a qualified professional review it. See the [full disclaimer](../README.md). Remove this line from your own copy.*
