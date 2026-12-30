# Phase 5: Continuous Defense

*Educational only, provided "as is." Not professional advice. See the [full disclaimer](../README.md).*

**Last Updated:** December 2026

**Timeline: Permanent. This is the new normal.**

Periodic vulnerability management is dead. In the AI vulnerability era, defense must be continuous.

---

## 5.1 The New Security Posture

Old model: Scan quarterly, patch monthly, pen-test annually.

New model: Scan continuously, patch what attackers are using within 3 days (sooner if it faces the internet), and add AI-assisted review to code changes.

### Core Principles

1. **Assume your defenses will be ground through.** AI doesn't get tired. Friction-based security (obscurity, complexity, tedium) no longer works as a primary defense.

2. **Patch windows must shrink to near-zero.** When AI can help turn a published CVE into a working exploit in hours, a 70-day patch window is 70 days of exposure.

3. **Defense in depth still matters - but differently.** Layer defenses so that breaching one layer doesn't give access to everything. But make each layer genuinely hard, not just tedious.

4. **Detection must be AI-powered too.** Static rule-based detection won't catch novel exploit chains. Your monitoring needs behavioral analysis.

---

## 5.2 CI/CD Security Integration

Add security scanning to every pull request:

```yaml
# .github/workflows/security-scan.yml
name: Security Scan
on: [pull_request]

# The scan only needs to read the code
permissions:
  contents: read

jobs:
  security:
    runs-on: ubuntu-latest
    steps:
      # Actions are pinned to a full commit SHA because tags can be moved
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          fetch-depth: 0 # full history, for the secrets scan
          persist-credentials: false

      - name: Run npm audit
        run: npm audit --omit=dev --audit-level=high

      - name: Run Semgrep
        run: |
          pipx install semgrep==1.190.0
          semgrep scan --error --metrics=off \
            --config p/security-audit \
            --config p/javascript \
            --config p/typescript

      - name: Check for secrets
        uses: trufflesecurity/trufflehog@3dc82c45120c916f3c5bbc5d56f4a75bbb70cb47 # v3.101.0
        with:
          version: 3.101.0
          extra_args: --results=verified,unknown
```

Versions are current as of December 29, 2026. Pinned versions do not update themselves; the [Dependabot settings in doc 13](13-patch-wave-monitoring.md#23-automated-monitoring-setup) will propose updates for the two actions, but you must update the Semgrep version by hand. The old `returntocorp/semgrep-action` is deprecated, so this sample runs Semgrep directly.

### AI-Assisted PR Review

Current models can do this now. The outline below is a placeholder, not working code. Two cautions: text inside a pull request can try to give the AI instructions (prompt injection), so give the job read-only access and no deployment secrets; and do not let the AI approve or merge on its own.

```yaml
      - name: AI Security Review
        run: |
          # Send changed files to a current model for security review
          # Block PR if Critical or High findings
          # Auto-comment findings on the PR
```

---

## 5.3 Runtime Monitoring

### What to Monitor

- Failed authentication attempts (volume and pattern)
- Unusual API call patterns (scanning behavior)
- Database query anomalies (new query patterns, bulk data access)
- Error rate spikes (may indicate fuzzing or exploit attempts)
- Outbound network connections from servers (data exfiltration)
- File system changes in production (webshell deployment)

### Tools to Consider

- **Cloudflare WAF + Bot Management** - front-line defense
- **Supabase Logs** - database access patterns
- **Vercel Logs** - serverless function behavior
- **PostHog** or similar product analytics - user behavior anomalies
- **CrowdStrike / SentinelOne** - endpoint detection
- **Wiz** - cloud security posture management

---

## 5.4 Regular Scan Schedule

| Frequency | Scope | Model |
|-----------|-------|-------|
| Every PR | Changed files only | Best available (for example, Claude Opus 5.6) |
| Weekly | Full application scan | Best available |
| Monthly | Infrastructure + dependencies | Best available |
| Quarterly | Full red-team exercise | Mythos-class if you are approved for it; otherwise a qualified tester |
| On any CVE affecting your stack | Targeted scan of affected components | Immediately |

---

## 5.5 Team Security Culture

- Every developer should understand the OWASP Top 10
- Security findings should be celebrated, not hidden
- Post-mortems should be blameless and focused on systemic fixes
- Keep a running log of every vulnerability found and fixed
- Share relevant findings with the community (after fixing)

---

## 5.6 Staying Informed

The landscape is changing weekly. Stay current:

- Follow your main vendors' security advisories
- Monitor CISA's Known Exploited Vulnerabilities catalog
- Join relevant ISACs (Information Sharing and Analysis Centers) for your industry
- Attend security conferences or follow their proceedings (RSA, DEF CON, Black Hat)
- Follow security researchers on social media for early warnings

---

This is not a checklist you complete once. This is how you operate from now on.
