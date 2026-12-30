# Tax and Accounting Firms: Security Rules and a Filing-Season Checklist

*Educational only, provided "as is." Not professional advice. See the [full disclaimer](../README.md).*

**Last Updated:** December 2026
**Audience:** Tax preparers, CPA firms, bookkeepers and enrolled agents, including sole practitioners

*This is general education, not legal advice. We checked the IRS pages linked below in December 2026. We could not open the FTC pages and worked from summaries of them. Read them yourself, and ask your attorney how they apply to you.*

---

## Why This Page Exists

Tax firms hold names, Social Security numbers, bank details and income for every client, often for years. That makes them a target. It also puts them under a federal security rule that many small firms do not know covers them.

---

## 1. The FTC Safeguards Rule Probably Covers You

The rule (16 CFR Part 314) treats tax preparers as financial institutions, whatever their size ([Journal of Accountancy](https://www.journalofaccountancy.com/issues/2023/feb/how-the-ftc-safeguards-rule-may-affect-your-cpa-firm/), [FTC guidance](https://www.ftc.gov/business-guidance/resources/safeguards-rule-what-your-business-needs-know)). Being small does not get you out of it. Firms holding information on fewer than 5,000 consumers get a shorter list of duties.

| Requirement ([16 CFR 314.4](https://www.law.cornell.edu/cfr/text/16/314.4)) | Under 5,000 consumers | 5,000 or more |
|---|:---:|:---:|
| A written information security program (WISP) | Yes | Yes |
| A named "Qualified Individual" in charge. This can be an outside provider, but the firm stays responsible | Yes | Yes |
| Encryption of customer information, stored and sent | Yes | Yes |
| Multi-factor authentication for anyone using a system | Yes | Yes |
| Secure disposal, generally within two years after you last use the information to serve the customer. There are exceptions, such as records the law makes you keep | Yes | Yes |
| Staff training and oversight of service providers | Yes | Yes |
| Notice to the FTC when 500 or more consumers are affected (section 3) | Yes | Yes |
| Risk assessment **in writing** | Exempt | Yes |
| Continuous monitoring, or a yearly penetration test plus vulnerability scans every six months | Exempt | Yes |
| **Written** incident response plan | Exempt | Yes |
| Written report to the board or senior officer at least yearly | Exempt | Yes |

The exemptions are listed in [16 CFR 314.6](https://www.law.cornell.edu/cfr/text/16/314.6). We suggest writing the risk assessment and incident plan even if you are exempt. You still have to assess your risks, and insurers and clients often ask for both.

### Count People, Not Returns

The test is how many consumers you **hold information on**, not how many clients you served this year. Old files count while you keep them.

**Example** (made-up firm):

| Group | Returns | Joint returns | Taxpayers |
|---|---:|---:|---:|
| Current individual clients | 1,250 | 500 | 750 + (500 × 2) = 1,750 |
| Former clients still on file | 1,100 | 440 | 660 + (440 × 2) = 1,540 |
| **Total** | **2,350** | **940** | **3,290** |

The owner sees 1,250 current returns and assumes the firm is far below 5,000. Counting spouses and old files gives 3,290. The files also hold Social Security numbers for 1,730 dependents. If those count, the total is 5,020 and the exemptions are gone.

Ask your attorney whether dependents count for you. If you are close to the line, plan as if you are over it. Deleting files you no longer need, once your record-retention duties allow it, lowers both the count and the damage a break-in can do.

---

## 2. Your Written Plan (WISP)

The IRS publishes a free sample plan for small practices: [Publication 5708](https://www.irs.gov/pub/irs-pdf/p5708.pdf). [Publication 4557](https://www.irs.gov/pub/irs-pdf/p4557.pdf) covers the safeguards themselves. A plan you downloaded before August 2024 is out of date: that revision [added multi-factor authentication and the duty to report events affecting 500 or more people](https://taxschool.illinois.edu/post/applying-the-updated-wisp-requirements/).

A plan is only useful if it is true. Before you sign off on this year's version, check that:

- [ ] The named security lead still works there and knows about the job
- [ ] The device and software list matches what is in the office, including laptops at home
- [ ] MFA is on for email, tax software, file storage, the client portal, remote access and the IRS e-Services account
- [ ] No Windows 10 PC is still in use without Extended Security Updates. The consumer program is for personal devices only, so a firm needs the paid business program or a new PC ([Windows guide](../stacks/windows-workstations.md))
- [ ] Every outside provider with access is listed: IT company, cloud host, tax software, offshore preparers, AI tools
- [ ] People who left have no active accounts
- [ ] The incident contacts are filled in ([template](../templates/incident-response-contacts.md))

---

## 3. If Client Data May Have Been Taken

Work in this order. Several deadlines run at the same time.

| When | Do this |
|---|---|
| **Right away** | Follow the first-60-minutes list in the [contact sheet](../templates/incident-response-contacts.md): disconnect, do not wipe, call your insurer and attorney |
| **Same day** | Contact your [IRS Stakeholder Liaison](https://www.irs.gov/newsroom/tax-professionals-must-act-fast-after-discovering-a-data-breach). Early notice lets the IRS try to block false returns in your clients' names |
| **Same day** | Email the state tax agencies through StateAlert@taxadmin.org, run by the Federation of Tax Administrators |
| **First days** | Tell your tax software provider. File a police report. Ask your attorney about state notification laws, which differ |
| **As soon as possible, and within 30 days of discovery** | Notify the [FTC](https://www.ftc.gov/business-guidance/resources/safeguards-rule-what-your-business-needs-know) if unencrypted information on 500 or more consumers was acquired. Encrypted files count as unencrypted if the intruder also got the key |
| **When your attorney advises** | Tell affected clients. Suggest an IRS Identity Protection PIN |

**When the 30 days start:** on the first day any employee, officer or agent knows about it, other than the person responsible for the breach. If a seasonal preparer notices on January 11, 2027 and tells the owner on January 25, the FTC deadline is still **February 10, 2027**.

**[Signs the IRS lists](https://www.irs.gov/newsroom/tax-pros-know-the-potential-signs-of-a-data-breach):** client e-files rejected because a return was already filed, clients getting IRS letters about returns or online accounts they know nothing about, more returns filed under your EFIN than you have clients, people replying to emails you never sent, and computers that are unusually slow or lock you out.

---

## 4. Filing-Season Checklist

**Before you open for the season**

- [ ] Update and restart every computer. Update the firewall, VPN and remote-support tool, and check them against the [Patch These First table](11-immediate-patches.md)
- [ ] Test that scanners, copiers and tax software can still send email through Microsoft 365. Password-only sending is being [turned off by default at the end of December 2026](../stacks/microsoft-365.md)
- [ ] Restore one client file from backup to prove it works
- [ ] Unplug the offline backup drive after each backup
- [ ] Give each seasonal worker a personal login with MFA and an end date. No shared accounts

**Every week during the season**

- [ ] Compare the number of returns filed under your EFIN with your own count. The IRS [posts the EFIN number weekly](https://www.irs.gov/identity-theft-central/identity-theft-information-for-tax-professionals) in e-Services. Look into any difference
- [ ] Watch your PTIN and CAF number for use you do not recognize
- [ ] Look for email forwarding rules nobody recognizes

**Every time**

- [ ] **"New client" emails:** do not open attachments or links from a prospect until you have spoken by phone. The IRS has [warned about this scam](https://www.irs.gov/newsroom/tax-professionals-watch-out-for-new-client-email-scam) for years, and good grammar no longer tells you anything
- [ ] **Changed bank details:** if a client emails a new refund or payment account, call a number you already had on file
- [ ] **Requests for your EFIN, PTIN or CAF number:** treat as phishing. Go to the IRS site yourself instead of using the link

---

## 5. AI Tools and Client Data

- Do not paste client tax information into an AI tool until you have checked its data-retention and training terms, your engagement letters, and your attorney's view on **Internal Revenue Code section 7216**, which restricts how preparers disclose or use tax return information.
- An AI vendor with access to client files is a service provider under the Safeguards Rule. Add it to your WISP.
- Before connecting an AI tool to email or file storage, run the [four-channel vendor check](12-supply-chain-safety.md#four-channel-vendor-check).

---

**Next:** [Small Business Response Plan](02-smb-response-plan.md) for the general plan, and [Credential Security](../stacks/credential-security.md) for passwords, MFA and wire-fraud controls.
