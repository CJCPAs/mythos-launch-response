# Phase 2: Patch Wave Monitoring

*Educational only, provided "as is." Not professional advice. See the [full disclaimer](../README.md).*

**Last Updated:** December 2026

**Timeline: Ongoing, with no end date.**

Large vendors are finding and patching vulnerabilities with AI models. Every patch they ship protects you - but only if you apply it.

---

## 2.1 The Glasswing Partners and What They're Patching

These are the April 2026 launch partners other than Anthropic itself.

| Partner | What They Maintain | Your Exposure |
|---------|-------------------|---------------|
| **Microsoft** | Windows, Edge, .NET, Azure, VS Code | Dev tools, any Windows systems |
| **Apple** | macOS, Safari, iOS, WebKit | Dev machines, mobile apps |
| **Google** | Chrome, V8, Android, Linux kernel contributions | Node.js (V8 engine), Chrome, Chromium-based tools |
| **Amazon (AWS)** | Linux kernel, AWS services, Firecracker | Any AWS-hosted infrastructure, Lambda, ECS |
| **Linux Foundation** | Linux kernel, OpenSSF, critical open-source | Virtually everything server-side |
| **Cisco** | Network infrastructure, IOS | Firewalls, routers, network gear |
| **CrowdStrike** | Endpoint detection, threat intelligence | If you use their products |
| **Palo Alto Networks** | Firewalls, Prisma, Cortex | Network security appliances |
| **Broadcom** | VMware, Symantec, semiconductor firmware | Virtualization, firmware |
| **NVIDIA** | GPU drivers, CUDA, AI frameworks | GPU compute, AI inference |
| **JPMorganChase** | Internal financial systems | Industry security standards |

Plus 40+ additional organizations in April and [about 150 more from June 2](https://www.anthropic.com/news/expanding-project-glasswing). Anthropic's updates also name [Cloudflare, Mozilla and Oracle](https://www.anthropic.com/research/glasswing-initial-update) among the users. The program became part of the [Cyber Verification Program](https://www.anthropic.com/news/cyber-verification-program) in October 2026.

---

## 2.2 Security Advisory Feeds to Monitor

Subscribe to the ones that match what you run. If you only follow one, make it the CISA KEV catalog.

### Operating Systems
- [Linux kernel CVE announcements](https://lore.kernel.org/linux-cve-announce/)
- [Ubuntu Security Notices](https://ubuntu.com/security/notices)
- [Debian Security Advisories](https://www.debian.org/security/)
- [OpenBSD Errata](https://www.openbsd.org/errata.html)
- [FreeBSD Security Advisories](https://www.freebsd.org/security/advisories/)

### Browsers and Runtimes
- [Chrome Releases Blog](https://chromereleases.googleblog.com/)
- [Mozilla Security Advisories](https://www.mozilla.org/en-US/security/advisories/)
- [Node.js Security Releases](https://nodejs.org/en/blog/vulnerability)
- [Deno Security](https://github.com/denoland/deno/security/advisories)

### Cloud and Infrastructure
- [AWS Security Bulletins](https://aws.amazon.com/security/security-bulletins/)
- [Vercel Changelog](https://vercel.com/changelog)
- [Cloudflare Security Advisories](https://www.cloudflare.com/trust-hub/security-advisories/)
- [Supabase Status & Security](https://status.supabase.com/)

### Databases
- [PostgreSQL Security](https://www.postgresql.org/support/security/)
- [Redis Security](https://redis.io/docs/management/security/)

### Package Ecosystems
- [npm Security Advisories](https://github.com/advisories?query=ecosystem%3Anpm)
- [GitHub Advisory Database](https://github.com/advisories)
- [CISA Known Exploited Vulnerabilities](https://www.cisa.gov/known-exploited-vulnerabilities-catalog)

---

## 2.3 Automated Monitoring Setup

### GitHub Dependabot (if not already enabled)

Create `.github/dependabot.yml` in every repo:

```yaml
version: 2
updates:
  - package-ecosystem: "npm"
    directory: "/"
    schedule:
      interval: "daily"
    # Wait before proposing routine new versions, so hijacked releases have
    # time to be caught. Security updates are NOT delayed by this setting.
    cooldown:
      default-days: 7
    open-pull-requests-limit: 20
    labels:
      - "dependencies"
  - package-ecosystem: "github-actions"
    directory: "/"
    schedule:
      interval: "weekly"
    cooldown:
      default-days: 7
```

GitHub applies [a 3-day cooldown by default](https://docs.github.com/en/code-security/reference/supply-chain-security/dependabot-options-reference); 7 days is our more cautious suggestion. Also turn on **Dependabot security updates** in the repository's security settings. This file alone controls only routine version updates.

### Renovate Bot (alternative to Dependabot, more configurable)

```json
{
  "$schema": "https://docs.renovatebot.com/renovate-schema.json",
  "extends": ["config:recommended"],
  "minimumReleaseAge": "7 days",
  "vulnerabilityAlerts": {
    "enabled": true,
    "labels": ["security"]
  },
  "schedule": ["every weekday"]
}
```

We removed automatic merging of minor updates from this sample. Several hijacked packages in 2026 were published as ordinary small version bumps. See [supply chain safety](12-supply-chain-safety.md#other-2026-supply-chain-attacks).

### CISA KEV Feed Monitoring Script

The repo's [`check-cisa-kev.sh`](../scripts/check-cisa-kev.sh) does more. This is the short version:

```bash
#!/bin/bash
# Show Known Exploited Vulnerabilities added in the last 7 days
set -euo pipefail
main=https://www.cisa.gov/sites/default/files/feeds/known_exploited_vulnerabilities.json
mirror=https://raw.githubusercontent.com/cisagov/kev-data/develop/known_exploited_vulnerabilities.json
{ curl -fsS --max-time 60 "$main" || curl -fsS --max-time 60 "$mirror"; } \
  | jq '(now - 7*86400 | strftime("%Y-%m-%d")) as $since
        | [.vulnerabilities[] | select(.dateAdded >= $since)
           | {cveID, vendorProject, product, dateAdded, dueDate,
              ransomware: .knownRansomwareCampaignUse, forensicTriage}]
        | sort_by(.dateAdded) | reverse'
```

`forensicTriage: "Yes"` means CISA tells federal agencies to look for signs of compromise as well as patch. Do the same if you run that product.

---

## 2.4 After the July 2026 Deadline: A Continuous Patch Wave

In April this page treated an expected July 2026 Glasswing report as a hard deadline. That date has passed. Results came out in pieces instead ([May 22](https://www.anthropic.com/research/glasswing-initial-update), [October 6](https://www.anthropic.com/news/cyber-verification-program), [December 22](https://www.anthropic.com/research/oss-scanner-dec-2026)), and we could not locate a separate July report.

**There is no single date to prepare for.** Each patch, once published, shows attackers what was broken. In CISA's catalog, 202 of the 253 entries added between June 11 and December 28, 2026 with a 3-day or 14-day deadline had the 3-day one (our count from the [KEV data](https://github.com/cisagov/kev-data)). Those deadlines bind federal agencies only, but they show how fast CISA thinks the most urgent fixes should go in.

### Monthly Checklist

- [ ] All OS patches current across all servers, with no reboot pending
- [ ] Firewall, VPN and remote-support tools on the latest fixed version
- [ ] Nothing in use is past end of support
- [ ] npm/package dependencies updated, after the waiting period
- [ ] All database engines updated
- [ ] All container base images rebuilt from latest
- [ ] Cloudflare/CDN managed rulesets on auto-update. Check for new rules deployed in Log rather than Block mode
- [ ] Automated patching pipeline tested and working

---

**Next:** [Phase 3 - Defensive AI Scanning](./14-defensive-ai-scanning.md)
