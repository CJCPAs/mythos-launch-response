# The Mythos Threat: What Every Business Needs to Know Right Now

*Educational only, provided "as is." Not professional advice. See the [full disclaimer](../README.md).*

*If you read nothing else in this repo, read this page.*

**Last Updated:** December 2026

---

## What Happened

On April 7, 2026, Anthropic announced an AI model (Claude Mythos Preview) that found and exploited security holes in every major operating system and web browser, including one that human experts had missed for 27 years. That bug came out of a search that cost [under $20,000 for about 1,000 runs](https://www.anthropic.com/research/mythos-preview). Work like this used to need scarce, expensive experts.

**Since then (as of December 29, 2026):** the access program that began as Project Glasswing [was opened to vetted security teams, including smaller ones, and to individuals, in October](https://www.anthropic.com/news/cyber-verification-program). In December the UK's AI Security Institute reported that a freely downloadable model [performed comparably to Mythos 5](https://www.aisi.gov.uk/blog/kimi-k3-1-pro-performs-comparably-to-claude-mythos-5-on-our-new-cyber-ranges) in its attack simulations, so attackers no longer need restricted access. CISA warned on November 30 that AI attack tools [are being used in real break-ins](https://www.waterisac.org/tlpclear-cisa-warns-of-threat-actors-using-agentic-ai-frameworks-to-accelerate-intrusions).

## Why It Matters to You

- **AI makes attacking your business much cheaper.** Attackers need less skill than before. CISA's November warning says these tools add speed, not new tricks, so the basics below still work.
- **Attacks can be developed within hours** of a vulnerability becoming public. You no longer have weeks to install updates.
- **Small businesses benefit only indirectly** from the big-vendor effort: fixes reach you as updates, and only if you install them.
- **Government guidance now exists, but little is written for small firms.** The UK's NCSC told [organizations of all sizes](https://www.resultsense.com/news/2026-05-04-ncsc-warns-ai-patch-wave) to prepare for a wave of patches: internet-facing systems first, automatic updates on, unsupported products replaced. We found no CISA advisory about Mythos written specifically for small businesses.

## What to Do This Week

1. **Turn on automatic updates** on every computer, phone, and tablet, then restart so they take effect. Replace or [enroll in extended updates](https://www.microsoft.com/en-us/windows/extended-security-updates) any Windows 10 PC; normal support ended October 14, 2025.
2. **Enable multi-factor authentication** on your email, banking, and cloud accounts. Start with email — it's the master key.
3. **Get a password manager** (Bitwarden has a free plan). Stop reusing passwords.
4. **Back up your data** to a drive you physically disconnect from your network.
5. **Ask yourself:** Is anything internet-facing that doesn't need to be? If yes, take it offline. For what must stay (firewall, VPN, remote-support tool, website), ask your IT provider to confirm it has the latest security update. These products appear again and again in [CISA's list of vulnerabilities under active attack](https://www.cisa.gov/known-exploited-vulnerabilities-catalog).

## What to Do This Month

6. **Get cyber insurance** if you don't have it, and ask your broker about AI-related exclusions. They are [spreading in general liability policies](https://labs.cloudsecurityalliance.org/research/csa-research-note-ai-insurance-exclusion-wave-20260830-csa-s/); most cyber policies have not added them so far.
7. **Replace your antivirus** with Endpoint Detection and Response (EDR) — traditional antivirus can't catch new AI-discovered threats.
8. **Write down your incident response plan** — who do you call if you get hacked? Know before it happens.
9. **Separate your guest Wi-Fi** from your business network.
10. **Train your staff:** The new rule is "verify everything sensitive through a second channel." AI makes phishing emails perfect.

## The Key Numbers

| Fact | Number |
|------|--------|
| Vulnerabilities verified by Glasswing partners, April-July 2026 | [**At least 129,000**](https://www.anthropic.com/news/cyber-verification-program) (Anthropic's count, from partner surveys) |
| Patched so far | **No single figure.** Of reports from Anthropic's OSS Scanner, maintainers had fixed [**25%**, or **36%** of high/critical ones](https://www.anthropic.com/research/oss-scanner-dec-2026), by December 15. In April it was under 1% |
| Cost of one Linux kernel exploit chain (April) | [**Under $2,000**](https://www.anthropic.com/research/mythos-preview) |
| Working exploits vs. Firefox 147 test setup | [**181**](https://www.anthropic.com/research/mythos-preview) (previous Anthropic model: 2; bugs already fixed in Firefox 148) |
| Age of oldest bug found | **27 years** |
| Your cost to implement the 5 basics above | **$0 - $100**, mostly the backup drive (our estimate) |
| U.S. losses reported from business email compromise, 2025 | [**About $3 billion**](https://securityweek.com/fbi-cybercrime-losses-neared-21-billion-in-2025) (FBI) |

## Go Deeper

| Your Role | Start Here |
|-----------|-----------|
| Business owner | [Small Business Response Plan](02-smb-response-plan.md) — full checklist with costs |
| IT professional | [Technical Analysis](03-technical-analysis.md) + [Pre-Access Patch Strategy](05-pre-access-patch-strategy.md) |
| Security team | [Mythos Prompt Series](08-mythos-prompt-series.md) — 19 copy-paste prompts for systematic scanning |
| Tax or accounting firm | [Tax and Accounting Firms](20-tax-and-accounting-firms.md) — FTC and IRS rules, filing-season checklist |
| Read this in April | [What Changed](19-what-changed-april-december-2026.md) — April to December 2026 on one page |
| Just want the facts | [Intelligence Brief](00-intelligence-brief.md) — what Mythos is, what it found |

---

**This page is designed to be printed, emailed, or texted. Share it.**

[Full repo →](https://github.com/CJCPAs/mythos-launch-response)
