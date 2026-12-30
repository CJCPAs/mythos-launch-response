# Tools and Skills Reference

*Educational only, provided "as is." Not professional advice. See the [full disclaimer](../README.md).*

**The main tools referenced in this repo, organized by when to use them.**

**Last Updated:** December 2026

---

## Audit Scripts (Included in This Repo)

Run these first. They're in the `scripts/` directory.

| Script | Platform | What It Checks |
|--------|----------|---------------|
| `audit-windows.ps1` | Windows | Updates, BitLocker, Defender, firewall, SMBv1, Secure Boot, accounts, PowerShell logging |
| `audit-linux.sh` | Linux | Kernel, updates, ports, SSH config, firewall, SUID binaries, users, cron, fail2ban |
| `audit-network.sh` | Any (external) | Port exposure, email security (SPF/DKIM/DMARC), TLS certificate, HTTP security headers |
| `audit-dependencies.sh` | Any (project) | npm audit, pip audit, Docker scan, secrets scan, .gitignore safety, system packages |
| `check-cisa-kev.sh` | Any | Latest CISA Known Exploited Vulnerabilities, vendor filtering, due date monitoring |

```bash
# Run Linux audit
sudo bash scripts/audit-linux.sh

# Run network audit (provide your public IP and domain)
bash scripts/audit-network.sh 203.0.113.50 yourdomain.com

# Run dependency audit on a project
bash scripts/audit-dependencies.sh /path/to/your/project

# Check CISA KEV catalog (optionally filter by vendor)
bash scripts/check-cisa-kev.sh microsoft
```

```powershell
# Run Windows audit (as Administrator)
powershell -ExecutionPolicy Bypass -File scripts\audit-windows.ps1
```

---

## Trail of Bits Security Skills (for Claude Code Users)

If you use Claude Code, these skills provide deep security analysis. They come from two publishers. Names below were checked against both GitHub repositories in December 2026.

```
/plugin marketplace add trailofbits/skills
/plugin install <plugin-name>@trailofbits

/plugin marketplace add getsentry/skills
/plugin install sentry-skills@sentry-skills
```

Run `/plugin` to browse. Once installed, a skill starts when it fits your request, or type `/` to pick it from the list. A skill can run commands with your permissions, so read it before you install it.

### Phase 0: Baseline Verification

| Skill | Publisher (plugin) | What It Does |
|-------|--------------------|-------------|
| `insecure-defaults` | [Trail of Bits](https://github.com/trailofbits/skills) (`insecure-defaults`) | Detects fail-open defaults, hardcoded secrets, weak auth, permissive configs |
| `supply-chain-risk-auditor` | Trail of Bits (`supply-chain-risk-auditor`) | Checks npm, PyPI and Go dependencies for known advisories, abandoned projects and install scripts |
| `audit-prep-assistant`, `code-maturity-assessor` | Trail of Bits (`building-secure-contracts`) | Audit preparation and maturity scoring. Written for blockchain smart contracts, so of limited use elsewhere |
| `gha-security-review` | [Sentry](https://github.com/getsentry/skills) (`sentry-skills`) | Reviews GitHub Actions workflows for security vulnerabilities |
| `claude-settings-audit` | Sentry (`sentry-skills`) | Recommends Claude Code permission settings for the repo |

### Phase 1-5: Active Scanning

| Skill | Publisher (plugin) | What It Does |
|-------|--------------------|-------------|
| `find-bugs` | Sentry (`sentry-skills`) | Finds bugs, vulnerabilities, and code quality issues in local changes |
| `security-review` | Sentry (`sentry-skills`); Claude Code also has a built-in `/security-review` | Security code review of changes |
| `sharp-edges` | Trail of Bits (`sharp-edges`) | Identifies error-prone APIs and dangerous design patterns |
| `codeql`, `semgrep`, `sarif-parsing` | Trail of Bits (`static-analysis`) | Data-flow analysis, parallel static analysis, and reading the results |
| `audit-context-building` | Trail of Bits (`audit-context-building`) | Line-by-line analysis for architectural context |
| `entry-point-analyzer` | Trail of Bits (`entry-point-analyzer`) | Identifies state-changing entry points. Written for smart contracts |

### Phase 6: Validation

| Skill | Publisher (plugin) | What It Does |
|-------|--------------------|-------------|
| `fp-check` | Trail of Bits (`fp-check`) | Checks suspected bugs to weed out false positives |
| `variant-analysis` | Trail of Bits (`variant-analysis`) | After finding one bug, hunts for similar patterns across the codebase |
| `differential-review` | Trail of Bits (`differential-review`) | Security-focused review of code changes. Use it when reviewing AI-suggested patches |

### Specialized

| Skill (all Trail of Bits) | When to Use |
|-------|------------|
| `constant-time-analysis` | If your code handles cryptographic operations |
| `property-based-testing` | For thorough testing of complex business logic |
| `mutation-testing` | To assess how well your test suite catches bugs |
| `semgrep-rule-creator` | To write custom detection rules for your codebase |

---

## Snyk MCP Tools (for Claude Code Users)

If your Claude Code environment has [Snyk's MCP server](https://github.com/snyk/studio-mcp) configured, these tools are available:

| Tool | Purpose | Command |
|------|---------|---------|
| `snyk_code_scan` | SAST — finds vulnerabilities in first-party code | Invoked via Claude Code MCP |
| `snyk_sca_scan` | Dependency scanning — finds vulnerable packages | Invoked via Claude Code MCP |
| `snyk_iac_scan` | IaC scanning — Terraform, CloudFormation, Dockerfiles, K8s | Invoked via Claude Code MCP |
| `snyk_container_scan` | Container image vulnerability scanning | Invoked via Claude Code MCP |
| `snyk_sbom_scan` | Checks an existing Software Bill of Materials (SBOM) for vulnerable components | Invoked via Claude Code MCP |
| `snyk_secret_scan` | Finds hardcoded passwords, keys and tokens | Invoked via Claude Code MCP |

**Best practice:** Run Snyk scans on all code before deep AI scanning. Fix what Snyk finds first — don't spend credits on issues current tools can catch.

---

## Open Source Scanning Tools

Install and run these independently:

**Before installing or updating any of these:** check the current version on the project's own page and pin it. Trivy, a security scanner, was itself hijacked in March 2026: version 0.69.4 is malicious; use 0.70 or later. See [supply chain safety](12-supply-chain-safety.md#other-2026-supply-chain-attacks).

### Code Analysis

| Tool | What | Install | Use For |
|------|------|---------|---------|
| **Semgrep** | Pattern-based static analysis | `pip install semgrep` | Multi-language code scanning |
| **TruffleHog** | Secrets detection in code + git history | `brew install trufflehog` | Finding leaked credentials |
| **Bandit** | Python security linter | `pip install bandit` | Python projects |
| **ESLint Security** | JS/TS security rules | `npm i eslint-plugin-security` | JavaScript/TypeScript |
| **Brakeman** | Ruby/Rails security scanner | `gem install brakeman` | Ruby projects |

### Privilege Escalation and Post-Compromise Assessment (Advanced)

These tools go beyond baseline configuration checks. They identify how an attacker who already has a foothold could escalate privileges and move laterally. Use in test environments or with EDR exceptions — most endpoint protection will block these tools.

| Tool | What | Install | Use For |
|------|------|---------|---------|
| **PEASS-ng** (LinPEAS / WinPEAS) | Privilege escalation path scanner for Linux, Windows, and macOS | [github.com/peass-ng/PEASS-ng](https://github.com/peass-ng/PEASS-ng) | Finding misconfigurations an attacker could use to go from regular user to admin/root. Checks hundreds of escalation vectors: writable services, weak permissions, stored credentials, kernel exploits, scheduled task abuse, and more. |
| **BloodHound** | Active Directory attack path mapper | [github.com/SpecterOps/BloodHound](https://github.com/SpecterOps/BloodHound) | Visualizing AD privilege escalation paths. Not relevant unless you have on-prem Active Directory. |

**Important:** These are offensive security tools used defensively. They will trigger EDR alerts. Run them in isolated test environments, not on production machines, unless you've coordinated with your security team. Use them only on systems you own or have written permission to test, and remove any EDR exception when you finish.

### Infrastructure and Network

| Tool | What | Install | Use For |
|------|------|---------|---------|
| **nmap** | Port scanning | `apt install nmap` | Finding exposed services |
| **Trivy** | Vuln scanner (containers, filesystems, repos) | `brew install trivy` | Container + dependency scanning |
| **Grype** | Container image vulnerability scanner | `brew install grype` | Fast container scanning |
| **OpenVAS/Greenbone** | Network vulnerability scanner | Docker image | Network-wide scanning |
| **ZAP** (formerly OWASP ZAP) | Web app dynamic scanner | Docker image `ghcr.io/zaproxy/zaproxy:stable` | Testing running web apps |
| **WPScan** | WordPress vulnerability scanner | `gem install wpscan` | WordPress sites |
| **testssl.sh** | TLS configuration testing | `git clone --depth 1 https://github.com/testssl/testssl.sh` | Verifying TLS setup |

### Dependency Auditing

| Tool | What | Install | Use For |
|------|------|---------|---------|
| **npm audit** | Node.js dependency audit | Built into npm | Node.js projects |
| **pip-audit** | Python dependency audit | `pip install pip-audit` | Python projects |
| **cargo audit** | Rust dependency audit | `cargo install cargo-audit` | Rust projects |
| **bundler-audit** | Ruby dependency audit | `gem install bundler-audit` | Ruby projects |

---

## Free External Verification Services

No installation required — use via web browser. Results from some of these services may be public, and files uploaded to VirusTotal are shared with others: never upload client or confidential files.

| Service | URL | What It Checks |
|---------|-----|---------------|
| **Qualys SSL Labs** | ssllabs.com/ssltest | TLS config, ciphers, certificate chain, protocol support |
| **SecurityHeaders.com** | securityheaders.com | HTTP security headers (CSP, HSTS, X-Frame-Options) |
| **MXToolbox** | mxtoolbox.com | SPF, DKIM, DMARC, mail server config, DNS health |
| **Have I Been Pwned** | haveibeenpwned.com | Email addresses in known data breaches |
| **Shodan** | shodan.io | What's publicly visible about your IP address |
| **Censys** | censys.com | Internet-wide scanning data for your assets |
| **VirusTotal** | virustotal.com | File, URL, and domain reputation |
| **DNSViz** | dnsviz.net | DNSSEC validation chain visualization |

---

## Recommended Scanning Sequence

### Before Deep AI Scanning (Do Now)

1. Run repo audit scripts (Windows, Linux, network, dependencies)
2. Run Snyk scans (code, SCA, IaC, container)
3. Run Trail of Bits baseline skills (insecure-defaults, supply-chain-risk-auditor)
4. Run external verification services (SSL Labs, SecurityHeaders, MXToolbox, HIBP)
5. Fix everything found
6. Rescan to verify fixes

### AI Scan Day 1

This works with a current general model or, if approved, a Mythos-class one. See the [Day Zero Playbook](06-day-zero-playbook.md) for access.

1. Run Phase 0 prompts (baseline re-verification)
2. Run Phase 1-5 prompts (deep scanning)
3. Validate findings with Trail of Bits fp-check
4. Hunt variants with Trail of Bits variant-analysis
5. Review patches with Trail of Bits differential-review
6. Rescan after fixes with Snyk and the same model

---

*This reference is updated as new tools become available. Contributions welcome.*
