# Next.js / Vercel Hardening Reference

## Critical Checks

**Version first (as of Dec 29, 2026):** 16.5.2+ or 15.5.31+. 13.x and 14.x get no patches. Exploited: CVE-2025-29927 (middleware bypass, KEV Dec 16, 2026; fixed in 12.3.5, 13.5.9, 14.2.25, 15.2.3) and React2Shell CVE-2025-55182 (KEV Dec 5, 2025). An exposed vulnerable version means check for compromise and rotate secrets.

```bash
npm ls next react

# List all API routes
find ./src/app/api -name "route.ts" -o -name "route.js" | sort

# Check for NEXT_PUBLIC_ secrets
grep -rn "NEXT_PUBLIC_" .env* ./src/ | grep -i "secret\|key\|password\|token"
```

## Hardening Actions

1. Auth check in every API route, server action or data layer. Never rely on middleware (`proxy.ts` in Next.js 16): Next.js no longer treats bypasses of it as vulnerabilities
2. Input validation with Zod/similar on all endpoints
3. Restrict HTTP methods per route
4. Add security headers in middleware (CSP with a nonce, without `unsafe-inline` or `unsafe-eval` in script-src; HSTS, X-Frame-Options, X-Content-Type-Options)
5. Never prefix server secrets with NEXT_PUBLIC_
6. Use `server-only` package to prevent accidental client imports of server code
7. Store every real secret as Vercel type **Secret** (was `sensitive`), not **Config**: `vercel env add NAME production --type secret`. Development defaults to Config
8. Enable Vercel deployment protection for preview deployments
9. Review Vercel connected repos and integrations
10. Use test keys, never live keys (`sk_live_*`), in preview and development

## Key Vulnerability Patterns

1. Server Actions without auth checks
2. Unvalidated redirects with user-controlled URLs
3. SSRF via server-side fetch with user-controlled URLs
4. Cache poisoning in cached responses
5. Path traversal in dynamic routes
6. Prototype pollution from deep-merging user input
