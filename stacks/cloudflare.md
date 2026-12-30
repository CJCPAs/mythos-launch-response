# Cloudflare Security Hardening Guide

*Educational only, provided "as is." Not professional advice. See the [full disclaimer](../README.md).*

**For teams using Cloudflare WAF, Zero Trust, and DNS in the post-Mythos era.**

---

## 1. WAF Configuration

> **Plan check:** Cloudflare's Managed Ruleset and OWASP ruleset need the Pro plan or higher. Emergency rules were frequent from October to December 2026 (PHP, HTTP.sys/ASP.NET, Node.js), and some ship in **Log**, not Block. Review the [WAF changelog](https://developers.cloudflare.com/changelog/product/waf/) and switch the ones that apply to you to Block. A WAF rule buys time; it does not replace the patch.

### OWASP Managed Ruleset
- **Paranoia Level:** Increase from 1 to 2 (or 3 if you can tolerate false positives)
- **Anomaly Score Threshold:** Lower from 40+ to 25+ for tighter detection
- **Action on high scores:** run in Log for a few days, fix false positives, then Block

### Custom WAF Rules

```
# Block common exploit patterns
(lower(url_decode(http.request.uri.query)) contains "union" and lower(url_decode(http.request.uri.query)) contains "select")
or (url_decode(http.request.uri.query) contains "../")
or (lower(url_decode(http.request.uri.query)) contains "etc/passwd")
or (lower(http.user_agent) contains "sqlmap")
```

These patterns also match innocent text (a search for "union select committee", for example). Deploy in Log or Managed Challenge first.

### Rate Limiting
Starting points; tune them to your traffic, since a whole office can share one IP:
- Login endpoints: 5 requests/minute per IP
- API endpoints: 60 requests/minute per IP
- Webhooks: validate signatures, not just rate limit

---

## 2. Zero Trust Access

- [ ] All admin panels behind Zero Trust
- [ ] Application policies require identity verification
- [ ] Session durations are appropriate (not "forever")
- [ ] Device posture checks enabled where possible
- [ ] Access logs reviewed regularly

---

## 3. DNS Security

- [ ] DNSSEC enabled
- [ ] No stale DNS records pointing to decommissioned infrastructure
- [ ] SPF, DKIM, and DMARC configured for email domains
- [ ] No wildcard DNS records unless intentional

---

## 4. SSL/TLS

- [ ] Minimum TLS version set to 1.2 (or 1.3)
- [ ] Full (Strict) SSL mode enabled
- [ ] HSTS enabled. Start with a short max-age. Add `includeSubDomains` and preload only when **every** subdomain works over HTTPS; preload is slow to undo and can lock visitors out
- [ ] Certificates are **not** pinned (Cloudflare rotates edge certificates, so pinning can take you offline); use CAA records to limit who can issue them

---

## 5. Bot Management

- Enable Bot Fight Mode (test payment webhooks, uptime monitors and API clients afterwards; it can block them)
- Configure Super Bot Fight Mode if on Pro or Business
- Review bot traffic analytics for patterns
- Challenge suspicious automated traffic

---

## 6. Post-Mythos Considerations

AI-driven attacks will:
- Send well-formed requests that pass basic WAF rules
- Chain multiple small requests into a larger exploit
- Adapt to your defenses in real-time
- Not trigger rate limits if distributed across IPs

Your WAF rules need to evolve from pattern-matching to behavioral analysis. The WAF is one layer: patch the application, and keep admin pages behind Zero Trust Access.
