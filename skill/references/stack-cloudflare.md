# Cloudflare Hardening Reference

## Critical Checks

1. WAF managed and OWASP rulesets enabled (Pro plan or higher) — Paranoia Level 2+
2. Rate limiting on login endpoints (5/min per IP) and API endpoints (60/min per IP)
3. Full (Strict) SSL mode enabled
4. HSTS enabled (short max-age first; preload only when every subdomain works over HTTPS, since it is slow to undo)
5. Minimum TLS 1.2
6. DNSSEC enabled
7. SPF/DKIM/DMARC configured
8. Zero Trust for admin panels
9. Bot Fight Mode enabled

## Hardening Actions

1. Increase OWASP Paranoia Level from 1 to 2 (or 3 if tolerable)
2. Lower Anomaly Score Threshold from 40+ to 25+
3. Run new rules in Log for a few days, fix false positives, then set Block. Check emergency managed rules too: some ship in Log (https://developers.cloudflare.com/changelog/product/waf/)
4. Add custom WAF rules for common exploit patterns
5. Enable Zero Trust for all admin panels
6. Set session durations appropriately
7. Enable device posture checks
8. Review DNS for stale records pointing to decommissioned infrastructure
9. Remove wildcard DNS records unless intentional
10. Challenge suspicious automated traffic, and confirm webhooks and uptime monitors still work
11. Do not pin edge certificates; use CAA records

## Mythos Context
AI-driven attacks can send well-formed requests that pass basic WAF rules. They may not trigger rate limits if distributed across IPs. A WAF buys time; patch the application behind it.
