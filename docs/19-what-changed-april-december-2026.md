# What Changed, April to December 2026

*Educational only, provided "as is." Not professional advice. See the [full disclaimer](../README.md).*

**Last Updated:** December 2026

*For readers who used this repo in April and want to know what is different. It covers events to December 29, 2026.*

---

## The Short Version

1. **The restricted capability is no longer rare.** In December the UK AI Security Institute found that a freely downloadable model performed comparably to Mythos 5 in its attack simulations.
2. **The attacks that hurt small businesses in 2026 mostly came through ordinary, unpatched products:** firewalls, VPN boxes, WordPress and PHP, Windows servers, and remote-support tools. None of these needed Mythos to be dangerous.
3. **The time to patch shrank.** Of the 253 flaws CISA added to its exploited list from June 11 to December 28, 202 (80%) carried a three-day federal deadline.
4. **The basics did not change.** Updates, strong MFA, backups, and fewer things exposed to the internet are still the best use of your time.

---

## Do These First

| If this is you | Do this | Guide |
|---|---|---|
| You have a firewall or VPN box | Install the latest fixed firmware, then have someone check it for a break-in | [VPN](../stacks/vpn-remote-access.md), [network equipment](../stacks/network-equipment.md) |
| You have a WordPress site | Update WordPress core **and** PHP. If it was unpatched between July and November 2026, check it for a break-in | [WordPress](../stacks/wordpress.md) |
| You run Windows 10, or Windows 11 24H2 Home or Pro | Upgrade, or enroll Windows 10 in Extended Security Updates. Both are out of normal support | [Windows](../stacks/windows-workstations.md) |
| You use Microsoft 365 with scanners, copiers, or accounting software that send email | Check that they still work. Password-only sending (SMTP AUTH basic authentication) is being turned off by default at the end of December 2026 | [Microsoft 365](../stacks/microsoft-365.md) |
| You run your own Exchange Server | Confirm the emergency mitigation for CVE-2026-145693 is on. The December updates do not contain the permanent fix | [Microsoft 365](../stacks/microsoft-365.md) |
| An outside IT provider looks after you | Ask in writing which remote-support tool it uses on your computers and whether it is patched | [Vendor email template](../templates/vendor-security-inquiry.md) |
| You host a Next.js app | Move to 16.5.2 or 15.5.31, or later. Versions 13 and 14 get no patches | [Next.js](../stacks/nextjs-vercel.md) |
| You prepare tax returns | Check your written security plan before filing season | [Tax and accounting firms](20-tax-and-accounting-firms.md) |

The full table, with CVE numbers and fixed versions, is in [doc 11](11-immediate-patches.md).

---

## Timeline

| Date (2026) | What happened |
|---|---|
| May 11 | Google reported [the first zero-day exploit it believes was built with AI](https://www.scworld.com/news/google-reports-first-known-ai-assisted-zero-day-exploit-in-the-wild) |
| May 22 | [First Glasswing results](https://www.anthropic.com/research/glasswing-initial-update): more than 10,000 high or critical findings by partners |
| June 2 | Glasswing [grew by about 150 organizations](https://www.anthropic.com/news/expanding-project-glasswing) in more than 15 countries |
| June 9 to July 1 | Anthropic released Claude Fable 5 (public) and Mythos 5 (restricted), [paused both on June 12](https://www.anthropic.com/news/fable-mythos-access) under a US export directive, and [brought Fable 5 back on July 1](https://www.anthropic.com/news/redeploying-fable-5). Mythos Preview was [deprecated](https://platform.claude.com/docs/en/about-claude/model-deprecations) |
| June 10 | CISA issued [BOD 26-04](https://www.cisa.gov/news-events/directives/bod-26-04-prioritizing-security-updates-based-risk), with patch deadlines as short as three days. It binds federal civilian agencies only |
| July 21 | WordPress core flaw "wp2shell" added to CISA's exploited list |
| August 4 | Microsoft described ["ChainDrop"](https://www.microsoft.com/en-us/security/blog/2026/08/04/chaindrop-supply-chain-compromise-anatomy-self-propagating-worm/), a self-spreading worm in more than 400 npm packages. More in [doc 12](12-supply-chain-safety.md#other-2026-supply-chain-attacks) |
| October 6 | Glasswing became part of the [Cyber Verification Program](https://www.anthropic.com/news/cyber-verification-program), which also takes applications from individuals |
| October 13 | Windows 11 24H2 Home and Pro [stopped getting security updates](https://smallbizitguide.com/windows-11-version-end-of-servicing-dates/) |
| October 26 | "PHP2Shell" [PHP flaws](https://www.helpnetsecurity.com/2026/10/21/php2shell-php-vulnerabilities-patched-cve-2026-109618-cve-2026-109619/) added to CISA's exploited list |
| November 30 | CISA warned that [AI agent attack tools were being used in real intrusions](https://www.waterisac.org/tlpclear-cisa-warns-of-threat-actors-using-agentic-ai-frameworks-to-accelerate-intrusions). It said they add speed, not new tactics |
| December 8 | UK AI Security Institute: the open-weight model Kimi K3.1 Pro [performed comparably to Mythos 5](https://www.aisi.gov.uk/blog/kimi-k3-1-pro-performs-comparably-to-claude-mythos-5-on-our-new-cyber-ranges) |
| December 16 to 28 | Cisco ASA/FTD, Next.js and SonicWall SMA1000 flaws added to [CISA's exploited list](https://www.cisa.gov/known-exploited-vulnerabilities-catalog) |
| December 22 | Anthropic's [OSS Scanner results](https://www.anthropic.com/research/oss-scanner-dec-2026): 21,337 of 85,077 reports patched (25%) by December 15 |

---

## How the April Forecasts Turned Out

| What we said in April | What happened |
|---|---|
| A Glasswing report would arrive around July | Figures came out in May and October. We could not locate a separate July report |
| Open-weight models might catch up around October | Largely borne out in December. The test had few attempts and no active defenders, and AISI does not claim the model can breach a well-defended network |
| Attackers would use AI at scale | AI tools are being used in real intrusions, but the reported tactics are familiar ones |
| Cyber insurers would exclude AI-related losses | Not yet, for most. Exclusions spread in [*general liability* policies](https://labs.cloudsecurityalliance.org/research/csa-research-note-ai-insurance-exclusion-wave-20260830-csa-s/) instead |
| Small businesses had no route to vetted cyber access | Changed. [Defense Access](https://support.claude.com/articles/14604842) is open to individuals and small teams. Most small businesses do not need it |

---

## Where Sources Disagree

Anthropic reports large numbers and low false-positive rates. [VulnCheck's November count](https://www.vulncheck.com/blog/anthropic-glasswing-november-update) is more skeptical: 442 CVEs credited to Anthropic or Glasswing, about 0.5% of the year's total, with two known to be exploited. Of 34 reports sent to the curl project, 19 were not vulnerabilities. Both can be true, because they count different things.

---

## Still Unknown

- When Microsoft will release a permanent fix for Exchange CVE-2026-145693
- The final outcome of the April investigation into [unauthorized access to Mythos Preview](https://www.cbsnews.com/news/anthropic-investigates-mythos-ai-breach/)
- What has happened to small-business cyber insurance premiums. We found no published data
- Whether CISA will publish Mythos guidance written for small businesses. We found none

---

## Advice We Got Wrong

If you followed this repo before December 29, 2026, read the "Corrected" and "Fixed" lists in the [changelog](../CHANGELOG.md). Three items need action:

1. **Bait accounts:** if you made a decoy account with Domain Admin rights, remove those rights now. See [doc 18](18-honeytokens-deception.md).
2. **Audit scripts:** run them again. Earlier versions could stop early or show a false PASS.
3. **Docker Content Trust:** if you turned on `DOCKER_CONTENT_TRUST=1`, turn it off. See the [Docker guide](../stacks/docker-containers.md).

---

**Full sources:** [doc 07](07-sources-and-references.md). **Background:** [intelligence brief](00-intelligence-brief.md).
