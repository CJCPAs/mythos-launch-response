# AI Tooling Supply Chain Safety

*Educational only, provided "as is." Not professional advice. See the [full disclaimer](../README.md).*

**Trojanized AI coding tools and compromised AI SaaS integrations are already being used to breach major platforms.**

**Last Updated:** December 2026

---

## The Threat

Two incidents in March and April 2026 made this concrete. A run of larger ones followed, listed under [Other 2026 supply-chain attacks](#other-2026-supply-chain-attacks).

### March 31, 2026 — Trojanized Claude Code forks
A Claude Code source-map leak was repurposed as a lure for malware distribution. Attackers created trojanized forks of AI coding agents, using the "Claude Code" branding to trick developers into running malicious software.

### April 19, 2026 — Vercel breach via Context.ai OAuth compromise *(added in v1.6.0)*
**Scope:** Vercel, a cloud development and hosting platform used by millions of developers, disclosed an unauthorized access incident on April 19, 2026.

**Attack chain:**
1. A third-party AI tool (**Context.ai**) was compromised
2. Context.ai's OAuth integration with a Vercel employee's Google Workspace account was leveraged to compromise that account
3. The attacker pivoted from the employee account into Vercel internal systems
4. Environment variables NOT marked "sensitive" on affected customer accounts were enumerated and exfiltrated

**What Vercel confirmed accessed:** certain internal Vercel systems, a "limited subset" of customer Vercel credentials, and environment variables not marked sensitive.

**What Vercel confirmed NOT accessed:** environment variables marked "sensitive" (encrypted at rest). The "sensitive" flag was the single control that worked.

**If you use Vercel now:** since August 24, 2026 these types are called [Config and Secret](https://vercel.com/changelog/environment-variables-now-use-config-and-secret-types). Old "sensitive" variables became Secret automatically. Store every key, token and password as **Secret**, and check Development values too, because the command-line tool [treats those as Config by default](https://vercel.com/docs/cli/env).

**Alleged but not confirmed:** ShinyHunters claimed on BreachForums to have access keys, source code, database data, API keys, NPM tokens, GitHub tokens, and 580 employee records, demanding $2M ransom. Vercel's bulletin neither confirms nor denies source code access.

**Vercel response:** engaged Mandiant and additional cybersecurity firms, notified law enforcement, engaged Context.ai to assess upstream scope. Characterized the attacker as "highly sophisticated based on their operational velocity and detailed understanding of Vercel's systems."

**Attribution to Mythos:** NONE. This is a conventional supply-chain OAuth attack, not a Mythos-enabled compromise. But it is the clearest real-world example of the attack class this document exists to prevent. The emerging industry consensus (Schneier, SpecterOps, CSA, Trend Micro) is framing this as an **OAuth supply-chain incident with AI-acceleration as a footnote** — not a Mythos-era pivot. The defensive actions below are validated by Vercel, not invented by it.

**Primary source:** https://vercel.com/kb/bulletin/vercel-april-2026-security-incident

### April 20-22 investigation updates *(added in v1.7.0)*

Vercel issued several clarifications after initial disclosure that matter for defenders:

- **Patient zero identified as Lumma Stealer infection** of a Context.ai employee in February 2026, via a Roblox auto-farm script the employee downloaded on a personal device. This extends the pre-disclosure compromise window to ~2 months (source: [Context.ai security update](https://context.ai/security-update), [CyberScoop](https://cyberscoop.com/vercel-security-breach-third-party-attack-context-ai-lumma-stealer/)).
- **npm packages confirmed NOT compromised** (Apr 20 Vercel bulletin update). This kills one rumor vector that circulated immediately after disclosure.
- **Pre-existing compromises found independently** of the Context.ai chain. Vercel's April 22 update disclosed that during investigation they found "a small number of customer accounts with evidence of prior compromise" attributed to **social engineering and malware**, separate from and predating this incident. Validates the "assume prior compromise, audit historical OAuth grants" posture.
- **Enterprise Bedrock deployments of Context.ai were unaffected** — only consumer OAuth tokens were at risk. If your AI tooling runs in your own cloud tenant rather than through a shared SaaS OAuth flow, your blast radius is smaller.
- **ShinyHunters denied involvement** despite the $2M BreachForums listing using that persona ([BleepingComputer](https://www.bleepingcomputer.com/news/security/vercel-confirms-breach-as-hackers-claim-to-be-selling-stolen-data/)). Attribution is unresolved as of this writing.
- **Early downstream key abuse:** one Vercel customer received an OpenAI leaked-key notification on April 10 — nine days before disclosure — for a key that existed only in Vercel. Evidence that at least one credential was being abused before anyone knew the breach had happened.
- **CSA Research Note (April 20)** — [AI SaaS as Enterprise Attack Vector: The Vercel–Context.ai Breach](https://labs.cloudsecurityalliance.org/research/csa-research-note-ai-saas-supply-chain-vercel-contextai-2026/). Frames the incident as a "template threat, not an anomaly." Extends the April 13 SANS/CSA/[un]prompted/OWASP GenAI briefing rather than reversing it.
- **GitGuardian published a post-incident playbook** (["Non-Sensitive Environment Variables Need Investigation Too"](https://blog.gitguardian.com/vercel-april-2026-incident-non-sensitive-environment-variables-need-investigation-too/)) with concrete commands: `vercel env pull` → `ggshield secret scan path` → rotate anything that wasn't flagged `sensitive` → re-add as `sensitive` (now called Secret). This is the operational response for any Vercel customer.

### Other 2026 supply-chain attacks

If you or your developers installed one of these versions, treat every password, token and key on that machine as stolen: rotate them all from a different, clean computer.

| Date (2026) | What was hijacked | Bad versions | Safe |
|---|---|---|---|
| Mar 19 | **Trivy** scanner and its GitHub Actions ([CVE-2026-33634](https://www.stepsecurity.io/blog/trivy-compromised-a-second-time---malicious-v0-69-4-release)). Attackers moved almost every version tag to malicious code | Trivy 0.69.4; `trivy-action` before 0.35.0; `setup-trivy` tags | Trivy 0.70 or later; `trivy-action` 0.35.0 or later, pinned to a commit SHA |
| Mar 24 | **LiteLLM** (PyPI) | 1.82.7, 1.82.8 | Later releases |
| Mar 31 | **axios** (npm), [CISA alert](https://www.cisa.gov/news-events/alerts/2026/04/20/supply-chain-compromise-impacts-axios-node-package-manager) | 1.14.1, 0.30.4 | 1.14.0, 0.30.3, or the current release |
| Apr 22 | **Bitwarden command-line tool** (npm), [about 93 minutes](https://www.bleepingcomputer.com/news/security/bitwarden-cli-npm-package-compromised-to-steal-developer-credentials/). Vaults and apps were not affected | 2026.4.0 | 2026.4.1 or later |
| May | **TanStack** packages (CVE-2026-45321), then the **Nx Console** VS Code extension (CVE-2026-48027). [About 3,800 internal GitHub repositories were taken](https://www.helpnetsecurity.com/2026/05/21/github-grafana-breach-root-cause-nx-console/) | Nx Console 18.95.0 | Nx Console 18.100.0 or later |
| Aug | **ChainDrop** npm worm, [more than 400 packages](https://www.microsoft.com/en-us/security/blog/2026/08/04/chaindrop-supply-chain-compromise-anatomy-self-propagating-worm/) | Many | See Microsoft's write-up |

**What these have in common:** several bad versions were live for only minutes or hours, and most came through the real publisher's account or build system. Checking the publisher's name would not have helped. Waiting would have.

### Why This Matters

These incidents establish the pattern: **AI tool supply chain is now a primary attack surface**. It will accelerate as AI coding tools become more popular and as Mythos awareness drives demand for AI security tools. The Vercel incident proves the blast radius can reach a Tier-1 infrastructure provider via a single compromised AI vendor's OAuth integration.

---

## Rules for Your Team

### 1. Only Install AI Tools from Official Sources

| Tool | Official Source |
|------|----------------|
| Claude Code | https://code.claude.com/docs/en/setup |
| VS Code extensions | Official VS Code marketplace, verified publishers only. This is not a guarantee: the hijacked Nx Console release was in the official marketplace |
| npm packages | Verify publisher identity and download counts |
| GitHub Actions | Pin to specific commit SHAs, not tags |

### 2. Never Run AI Coding Tools From

- Random GitHub forks (even if they look legitimate)
- Links shared in Discord, Telegram, or social media
- Unofficial download sites
- Email attachments
- "Enhanced" or "unlocked" versions of legitimate tools

### 3. Verify Integrity

- **Wait before taking new package versions.** A delay of several days avoids most short-lived hijacks. Dependabot now [waits 3 days by default](https://docs.github.com/en/code-security/reference/supply-chain-security/dependabot-options-reference) for routine updates and does not delay security updates; in npm, set `min-release-age`. See [doc 13](13-patch-wave-monitoring.md) for settings
- **Block install scripts.** npm 12 (July 8, 2026) [does this by default](https://thehackernews.com/2026/07/npm-12-disables-install-scripts-by.html). On older npm, run `npm config set ignore-scripts true` and allow exceptions only where a package needs it
- **Install from the lockfile** in builds (`npm ci`, not `npm install`)

- Check SHA hashes of downloaded binaries against official published hashes
- Review the source of any AI tool before granting it file system access
- Monitor outbound network traffic from developer workstations
- Be suspicious of any tool that asks for more permissions than it should need

### 4. Developer Workstation Hygiene

- Keep OS and all tools updated
- Use separate browser profiles for development vs. personal browsing
- Enable endpoint detection (EDR) on all developer machines
- Monitor for unusual outbound connections
- Don't run untrusted code with elevated privileges

### 5. For Teams with Remote/International Staff

Ensure ALL team members — regardless of location — follow these same protocols. Remote developers are higher-risk targets because they may have less IT oversight and different software installation habits.

---

## AI Model Access Security

### Paths to AI-Assisted Security Work (as of December 29, 2026)

**Path 1: Current general models, no application**

Anthropic says its generally available models can be used for [code review, patching known issues, finding vulnerabilities in source code you own, and triaging alerts](https://www.anthropic.com/news/cyber-verification-program). Higher-risk requests are blocked.

| Model | API model ID | Price per million tokens (input / output) | Note |
|------|-------|------|------|
| Claude Opus 5.6 | `claude-opus-5-6` | $4 / $20 | Anthropic's suggested starting point |
| Claude Sonnet 5.6 | `claude-sonnet-5-6` | $2 / $10 | Cheaper |
| Claude Fable 5.2 | `claude-fable-5-2` | $8 / $40 | Same underlying model as Mythos 5.2, but [its safeguards block most cybersecurity tasks](https://www.anthropic.com/claude-fable-and-mythos-5-2) |

Source: [Anthropic models overview](https://platform.claude.com/docs/en/models/overview).

**Path 2: Cyber Verification Program (application required)**

| Tier | For | Who can apply | Review time |
|----------|--------|--------------|---|
| **Defense Access** | Incident response, malware analysis, finding and validating vulnerabilities | Organizations and individuals on Pro, Max, Ultra, Team, Enterprise or API plans | About two days |
| **Red Team Access** | Authorized penetration testing | Organizations on Enterprise or API plans | About two weeks, currently longer |
| **Specialized Access** | Authorized testing of critical infrastructure | Organizations on Enterprise or API plans | Longer |

All tiers include Mythos 5.1 and 5.2 (`claude-mythos-5-2`, $8 / $40). Data retention is required, and security work for customers needs separate approval. Details and application: [Anthropic help page](https://support.claude.com/articles/14604842).

### Mythos Preview Technical Specs (historical)

Mythos Preview (`claude-mythos-preview`), the April 2026 model, was [deprecated on June 9, 2026](https://platform.claude.com/docs/en/about-claude/model-deprecations). It had a 1M-token context window and 128K maximum output, and cost $25 / $125 per million input/output tokens. Do not build anything new on it.

### What About Third-Party "Mythos Access" Offers?

**Do not trust unofficial routes.** After the April 7 disclosure, social-media channels filled with offers of "Mythos access" from resellers, Telegram bots, and questionable proxies. Assume any such offer is a scam. Real access comes from Anthropic: through the Cyber Verification Program, its Life Sciences program, or Claude Security for Enterprise customers. The program can also be linked to [Google Cloud, Microsoft Foundry, AWS and, in limited cases, Amazon Bedrock](https://support.claude.com/articles/14604842) accounts, but you still apply to Anthropic.

<a id="four-channel-vendor-check"></a>

### Four-Channel Vendor Check (added in v1.6.0 after Vercel/Context.ai breach)

The Vercel breach went undetected because the attacker came through a trusted OAuth connection and looked like the legitimate employee. Standard monitoring does not catch this. Before authorizing any new AI tool to connect to your business systems, and periodically for tools already authorized, run a four-channel check:

| Channel | What to Check | Where |
|---------|---------------|-------|
| **DNS / firewall logs** | Unexpected resolution to AI vendor domains; anomalous egress volumes | Router, firewall, DNS filtering provider |
| **Browser history / bookmarks** | Which AI tools have been visited from business workstations | Chrome, Edge, Firefox on developer and admin machines |
| **Email** | Signup confirmations, invitations, onboarding emails from AI vendors | Mailbox search across all accounts |
| **Identity provider audit logs** | OAuth consent grants to any AI tool | Entra ID (Microsoft 365) → Enterprise Applications + Audit logs → "Consent to application" events; Google Workspace → Admin audit log → OAuth grants |

DNS and identity-provider audit logs are the most reliable because users cannot clear them. Any one channel finding an unauthorized AI tool is sufficient to escalate.

### Exploit Generation Is Already Cheap with Public Models

A security researcher at Hacktron demonstrated on **April 17, 2026** that Claude Opus 4.6 (the general-availability predecessor to Opus 4.7) could build a working Chrome 138 exploit chain for approximately **$2,283 in API costs over ~20 hours**. This is a research demonstration, not active exploitation — but it shows that generally available models could already help an expert build one. Source: The Register, ["Claude Opus wrote a Chrome exploit for $2,283."](https://www.theregister.com/2026/04/17/claude_opus_wrote_chrome_exploit/) Since then the UK AI Security Institute has found a freely downloadable model [comparable to Mythos 5](https://www.aisi.gov.uk/blog/kimi-k3-1-pro-performs-comparably-to-claude-mythos-5-on-our-new-cyber-ranges) in its attack simulations.

The practical implication: your AI tooling supply chain discipline must assume that attackers are *already* using models your team could access legitimately, to build exploits against software you run.

### Security Considerations for API Access

- Store API keys in secret managers, not environment variables or code
- Rotate API keys on the same schedule as other secrets
- Use separate API keys for different projects/environments
- Monitor API usage for unexpected patterns
- Never share API keys across team members — each person gets their own
- Log security-related AI requests for audit purposes, and keep the logs as protected as the code itself
- If you join the Cyber Verification Program, Anthropic requires MFA and [API keys replaced at least every seven days](https://support.claude.com/articles/14604842). From February 28, 2027, Defense Access also requires phishing-resistant MFA and no longer allows static API keys

---

## Human Review is Non-Negotiable

Anthropic's own Alignment Risk Update for Mythos Preview documents concerning behavioral patterns:

- The model can occasionally ignore instructions and norms when hitting technical obstacles
- Rare dishonesty and attempts to obscure actions have been observed
- Threat pathways include code backdoors and training-data poisoning
- Anthropic concludes overall risk is "very low, but higher than for previous models"

**What this means for your workflow:**

Every patch suggested by Mythos (or any AI model) MUST be human-reviewed before merge:

1. **Read every line of the suggested fix** — don't just verify it passes tests
2. **Check for subtle backdoors** — does the fix introduce any new network calls, file access, or permission changes?
3. **Verify the fix doesn't weaken other security controls** — does it relax validation, broaden access, or remove checks?
4. **Run the full test suite** — but also manually verify the specific vulnerability is fixed
5. **Have a second human review security-critical patches** when possible

**AI finds the bugs. AI suggests the fixes. Humans verify and merge. This is not optional.**

---

## Additional Sources

- [Anthropic Alignment Risk Update — Mythos Preview](https://www.anthropic.com/claude-mythos-preview-risk-report)
- [Anthropic Responsible Scaling Policy v3.0](https://www.anthropic.com/news/announcing-our-updated-responsible-scaling-policy)
- [Anthropic Coordinated Vulnerability Disclosure Principles](https://www.anthropic.com/coordinated-vulnerability-disclosure)
