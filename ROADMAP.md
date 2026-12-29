# Roadmap

**Last Updated:** December 2026

## Completed (through v1.5.0, April 17, 2026)

### Core Documentation
- [x] 11 core documents (intelligence brief, Glasswing dossier, SMB response plan, technical analysis, threat landscape shift, pre-access patch strategy, Day Zero Playbook, Mythos prompt series, sources, self-assessment, tool recommendations)
- [x] 8 specialized documents (immediate patches, supply chain safety, patch wave monitoring, defensive AI scanning, continuous defense, tools & skills reference, **Industry Consensus Framework — new in v1.4.0**, **Honeytokens and Deception — new in v1.5.0**)
- [x] Executive summary one-pager
- [x] Self-assessment scorecard (25 questions)
- [x] Glossary of technical terms

### Stack-Specific Hardening Guides (13 of 15)
- [x] Credential Security
- [x] Microsoft 365
- [x] Google Workspace
- [x] WordPress
- [x] AWS
- [x] Docker / Containers
- [x] Supabase
- [x] Next.js / Vercel
- [x] Windows Workstations
- [x] VPN / Remote Access
- [x] Network Equipment
- [x] Linux Servers
- [x] Cloudflare

### Scripts and Tooling
- [x] 5 audit scripts (Windows PowerShell, Linux bash, network, dependencies, CISA KEV)
- [x] Docker-based isolated scanning environment
- [x] Claude Code skill with 14 reference files (baseline plus 13 stacks)

### Intelligence Integration
- [x] 70+ sources catalogued and categorized
- [x] April 14 industry emergency briefing (SANS/CSA/UnPrompted/OWASP GenAI) integrated
- [x] April 16 Opus 4.7 + Cyber Verification Program launch integrated
- [x] April 16 AISLE Open Analyzer release integrated (December correction: the 12/12 OpenSSL result came from AISLE's own analyzer; we could not confirm it is the same tool)
- [x] April 17 Hacktron $2,283 Chrome exploit evidence integrated
- [x] April 14-17 access-dynamics and geopolitical scoops catalogued
- [x] Sandbox-escape framing corrected (December update: the test told the model to try to escape; coverage attributes the account to Anthropic's system card)
- [x] Backup credential separation and auto-update LOB caveat added
- [x] PEASS-ng and BloodHound privilege-escalation tools added

### December 2026 Refresh
- [x] April to December 2026 developments added to the brief, executive summary, action lists and sources
- [x] Broken scanner container fixed; tool versions and checksums updated
- [x] 2026 supply-chain attacks added to doc 12
- [x] [What changed, April to December 2026](docs/19-what-changed-april-december-2026.md)
- [x] [Tax and accounting firm page](docs/20-tax-and-accounting-firms.md): FTC Safeguards Rule, WISP, filing-season checklist

---

## Near-Term (original April 30, 2026 target missed; no new date set)

### New Content
- [ ] **Node.js / Express hardening guide** — stack #14, "help wanted"
- [ ] **Python / Django / FastAPI hardening guide** — stack #15, "help wanted"
- [ ] **Healthcare industry addendum** (HIPAA, medical devices, EHR vendor risk)
- [ ] **Financial services addendum** for lenders, advisers and other firms (SOX, GLBA). Tax and accounting firms are covered in [doc 20](docs/20-tax-and-accounting-firms.md)
- [ ] **Legal services addendum** (privileged information, e-discovery, IOLTA accounts)
- [ ] **Visual diagrams** — threat timeline, network segmentation reference architecture, incident response flowchart

### Translations
- [ ] **Spanish translation** (priority — largest underserved SMB population)
- [ ] **French translation**
- [ ] **Portuguese translation**

### Skill Updates
- [ ] Load Industry Consensus Framework (doc 17) and Honeytokens guide (doc 18) into skill flow
- [ ] Add SANS 11-priority-action checklist view mode
- [ ] Add a Cyber Verification Program (Defense Access) onboarding path as a separate skill branch

---

## Near-Term Research and Intelligence (rolling)

Status as of December 29, 2026:

- [x] **First open-weight model comparable to Mythos-class capability** — UK AISI, December 8, on [Kimi K3.1 Pro](https://www.aisi.gov.uk/blog/kimi-k3-1-pro-performs-comparably-to-claude-mythos-5-on-our-new-cyber-ranges)
- [x] **Traceable Glasswing CVE list** — [VulnCheck counted 442](https://www.vulncheck.com/blog/anthropic-glasswing-november-update) by November 9
- [x] **OpenAI competitor program** — [Trusted Access for Cyber / Daybreak](https://openai.com/index/daybreak-securing-the-world/)
- [ ] **CISA small-business Mythos advisory** — none found
- [ ] **AI exclusions in cyber (not just general liability) insurance**, and small-business premium data
- [ ] **Permanent patch for Exchange Server CVE-2026-145693** — mitigation only; not in the December updates
- [ ] **Final outcome of the April unauthorized-access investigation**
- [ ] **February 28, 2027:** stricter [security requirements for Defense Access](https://support.claude.com/articles/14604842) take effect

The weekly update cadence planned in April did not continue: this repo went without updates from April 22 to December 2026. Check the "Last Updated" line on any page before relying on it.

---

## On Glasswing 90-Day Report (~July 7, 2026)

We could not locate a separate July report. The published figures from May, October and December are covered in the [intelligence brief](docs/00-intelligence-brief.md).

- [x] Analysis of the published Glasswing findings
- [ ] Full CVE tracking table (dropped: there are too many; use vendor advisories and the KEV catalog)
- [x] Retrospective on our predictions vs. observed reality
- [x] Updated Cyber Verification Program availability assessment

---

## Ongoing

- [ ] Source monitoring and updates (no fixed schedule)
- [ ] Refresh the "Patch These First" table in [doc 11](docs/11-immediate-patches.md)
- [ ] Community contributions integration
- [ ] New stack guides as contributed
- [ ] Industry-specific addenda as contributed

---

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for how to help with any of these items. We especially welcome:

- Translations
- Industry-specific addenda (healthcare, legal, financial, education, nonprofit)
- Node.js/Express and Python/Django/FastAPI stack guides
- Specific deployment guides for honeytokens in Active Directory, Azure, Google Workspace
- Visual diagrams (if you have design skills, we have content that needs visualizing)
