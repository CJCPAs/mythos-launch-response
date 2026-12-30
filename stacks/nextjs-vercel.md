# Next.js + Vercel Security Hardening Guide

*Educational only, provided "as is." Not professional advice. See the [full disclaimer](../README.md).*

**For teams deploying Next.js applications on Vercel in the post-Mythos era.**

> **Check your version first (as of 29 December 2026)**
>
> | Issue | Status | Fix |
> |-------|--------|-----|
> | **December 15, 2026 security release** (eight advisories) | Current | **16.5.2 or 15.5.31** or later; npm's latest is 16.5.3. **13.x and 14.x get no patches**, so upgrade ([Next.js](https://nextjs.org/blog/december-2026-security-release)) |
> | **CVE-2025-29927**, middleware authorization bypass | Exploited; in the [CISA KEV catalog](https://www.cisa.gov/known-exploited-vulnerabilities-catalog) since December 16, 2026 | 12.3.5, 13.5.9, 14.2.25, 15.2.3 or later. Self-hosted `next start` is affected; Vercel-hosted apps were protected. Stopgap: strip the `x-middleware-subrequest` header at your proxy |
> | **React2Shell**, CVE-2025-55182, remote code execution in React Server Components | Exploited, including by ransomware groups; in KEV since December 5, 2025 | Upgrade Next.js and React to a supported release. If you ran a vulnerable version on the internet, check for compromise and rotate secrets |
>
> **Next.js no longer treats middleware (Proxy) bypasses as vulnerabilities.** Never rely on middleware for authorization. Check permissions in the route, server action or data layer.

---

## 1. API Routes

Every API route is a potential attack surface.

### Audit Every Route

```bash
# List all API routes
find ./src/app/api -name "route.ts" -o -name "route.js" | sort
```

For each route, verify:
- [ ] Authentication check at the top (don't rely on middleware alone)
- [ ] Input validation on all parameters (use Zod or similar)
- [ ] Appropriate HTTP methods restricted (don't allow GET on mutation endpoints)
- [ ] Rate limiting applied
- [ ] Error responses don't leak internal details

```typescript
// GOOD: Defensive API route pattern
import { NextRequest, NextResponse } from 'next/server'
import { z } from 'zod'
import { getServerSession } from 'next-auth'   // next-auth v4; in v5 call auth()
import { authOptions } from '@/lib/auth'      // your NextAuth config

const RequestSchema = z.object({
  id: z.string().uuid(),
  action: z.enum(['approve', 'reject']),
})

export async function POST(req: NextRequest) {
  // 1. Auth check
  // Without authOptions your callbacks do not run, so session.user.id is missing
  const session = await getServerSession(authOptions)
  if (!session?.user?.id) {
    return NextResponse.json({ error: 'Unauthorized' }, { status: 401 })
  }

  // 2. Input validation
  const body = await req.json().catch(() => null)
  const parsed = RequestSchema.safeParse(body)
  if (!parsed.success) {
    return NextResponse.json({ error: 'Invalid request' }, { status: 400 })
  }

  // 3. Authorization check (not just authentication)
  const hasPermission = await checkUserPermission(session.user.id, parsed.data.id)
  if (!hasPermission) {
    return NextResponse.json({ error: 'Forbidden' }, { status: 403 })
  }

  // 4. Execute with validated, authorized data only
  try {
    const result = await processAction(parsed.data)
    return NextResponse.json(result)
  } catch (error) {
    // 5. Don't leak error details
    console.error('Action failed:', error)
    return NextResponse.json({ error: 'Internal error' }, { status: 500 })
  }
}
```

---

## 2. Middleware Security

Use this file for headers and redirects, **not** as your permission check. In Next.js 16 it is named `proxy.ts` and exports a function called `proxy`.

```typescript
// middleware.ts (Next.js 15) or proxy.ts (Next.js 16) - headers with a per-request CSP nonce
import { NextResponse } from 'next/server'
import type { NextRequest } from 'next/server'

export function middleware(request: NextRequest) {
  const nonce = Buffer.from(crypto.randomUUID()).toString('base64')
  const isDev = process.env.NODE_ENV === 'development'
  // 'unsafe-inline' or 'unsafe-eval' in script-src would cancel most of the protection,
  // so scripts need the nonce. React needs 'unsafe-eval' in development only.
  const csp = [
    "default-src 'self'",
    `script-src 'self' 'nonce-${nonce}' 'strict-dynamic'${isDev ? " 'unsafe-eval'" : ''}`,
    "style-src 'self' 'unsafe-inline'",
    "img-src 'self' blob: data:",
    "object-src 'none'",
    "base-uri 'self'",
    "form-action 'self'",
    "frame-ancestors 'none'",
  ].join('; ')

  // Next.js reads the nonce from the request's CSP header
  const requestHeaders = new Headers(request.headers)
  requestHeaders.set('x-nonce', nonce)
  requestHeaders.set('Content-Security-Policy', csp)
  const response = NextResponse.next({ request: { headers: requestHeaders } })

  // Security headers
  response.headers.set('X-Frame-Options', 'DENY')
  response.headers.set('X-Content-Type-Options', 'nosniff')
  response.headers.set('Referrer-Policy', 'strict-origin-when-cross-origin')
  response.headers.set('Permissions-Policy', 'camera=(), microphone=(), geolocation=()')
  // Send this as Content-Security-Policy-Report-Only first and fix what it reports
  response.headers.set('Content-Security-Policy', csp)
  // Add includeSubDomains or preload only when every subdomain works over HTTPS; preload is slow to undo
  response.headers.set('Strict-Transport-Security', 'max-age=31536000')

  return response
}
```

A nonce requires the page to be rendered per request, so statically generated pages need a different approach (see the CSP page in the Next.js docs). Add your analytics, payment and API domains to `script-src`, `connect-src` and `frame-src`.

---

## 3. Environment Variables

```bash
# Check what's exposed to the client
grep -rn "NEXT_PUBLIC_" .env* ./src/

# Verify no server-side secrets have NEXT_PUBLIC_ prefix
# These are EXPOSED to the browser:
# NEXT_PUBLIC_SUPABASE_URL - OK (public by design)
# NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY (sb_publishable_...) or older ANON_KEY - OK only if RLS is on
# Anything holding sb_secret_... or a service_role key - CRITICAL VULNERABILITY
# NEXT_PUBLIC_STRIPE_SECRET_KEY - CRITICAL VULNERABILITY
```

### Rules
- NEVER prefix server-side secrets with `NEXT_PUBLIC_`
- Use `server-only` package to prevent accidental client imports
- Verify build logs don't contain secrets
- Use Vercel's environment variables — **and store every real secret as type Secret** (see below)

### `sensitive` vs `encrypted` on Vercel (lesson from the April 2026 Vercel/Context.ai breach)

On August 24, 2026 Vercel replaced the older variable types with two ([changelog](https://vercel.com/changelog/environment-variables-now-use-config-and-secret-types)):

| Type | Can the value be read back later? | Use for |
|------|:-:|---------|
| **Config** | Yes, by anyone with access to the project | Feature flags, public URLs, non-secret settings |
| **Secret** (formerly `sensitive`; converted automatically) | No | API keys, database URLs, webhook secrets, signing keys |

In the April 2026 breach, customer variables that were **not** marked sensitive were exposed. Vercel reported no evidence that sensitive ones were ([bulletin](https://vercel.com/kb/bulletin/vercel-april-2026-security-incident), last updated October 16, 2026). "Encrypted at rest" did not help: values that the dashboard or API can show you can also be shown to an attacker with that access.

**Rule:** every real secret should be type Secret in every environment. The CLI creates Secret by default for Production and Preview but **Config for Development**.

### Audit your own Vercel env vars today

Use the [GitGuardian post-Vercel-incident guidance](https://blog.gitguardian.com/vercel-april-2026-incident-non-sensitive-environment-variables-need-investigation-too/) as a starting playbook:

```bash
# 1. List the variables in every environment (the dashboard shows which are Config and which are Secret)
vercel env ls

# 2. Pull readable values into a private folder OUTSIDE your repo (this writes them to disk in plain text)
umask 077; mkdir -p ~/env-audit
for e in production preview development; do vercel env pull ~/env-audit/$e.env --environment=$e; done

# 3. Scan them. Any real secret found here is readable, so it is not type Secret
ggshield secret scan path ~/env-audit/*.env

# 4. For each one: create a new key at the provider, store it as a Secret, redeploy, then revoke the old key
vercel env rm STRIPE_SECRET_KEY production
vercel env add STRIPE_SECRET_KEY production --type secret

# 5. Delete the local copies
rm -r ~/env-audit
```

`vercel env add` also accepts `--sensitive` and `--no-sensitive` ([CLI docs](https://vercel.com/docs/cli/env)). Older versions of this guide said the CLI could not do this; it can now.

### The `sk_live_*` in preview/dev footgun

A common Next.js/Vercel pattern is having the same environment variable value across `production`, `preview`, and `development` scopes "to keep things simple." This is how live Stripe keys end up reachable from preview deployments — which means a preview URL (discoverable through pull request comments and shared links) can charge real cards.

Audit rule: `STRIPE_SECRET_KEY` on preview/dev should be `sk_test_*`, not `sk_live_*`. Same principle for any production-vs-test vendor key pair (Resend, Postmark, Twilio, etc.).

---

## 4. Server Components vs Client Components

```typescript
// Server components can safely access secrets
// app/dashboard/page.tsx (Server Component)
import { headers } from 'next/headers'
import 'server-only' // Prevents importing into client components

async function DashboardPage() {
  // This is safe - runs only on the server
  const data = await fetch(process.env.INTERNAL_API_URL, {
    headers: { Authorization: `Bearer ${process.env.API_SECRET}` }
  })
  // ...
}
```

---

## 5. Vercel-Specific Configuration

### vercel.json Security

```json
{
  "headers": [
    {
      "source": "/api/(.*)",
      "headers": [
        { "key": "X-Content-Type-Options", "value": "nosniff" },
        { "key": "X-Frame-Options", "value": "DENY" }
      ]
    }
  ],
  "rewrites": [],
  "redirects": []
}
```

### Deployment Protection
- Enable Vercel Authentication for preview deployments
- Set Deployment Protection to **"Standard" at minimum** on every project
- Rotate any Deployment Protection tokens after an account security event
- Use Vercel Firewall if available on your plan

### OAuth and third-party integration hygiene (post-Context.ai/Vercel breach)

The April 2026 Vercel breach originated with a compromised third-party AI tool (Context.ai) that had OAuth access to a Vercel employee's Google Workspace — not a direct attack on Vercel. Same pattern applies to your Vercel account.

**Audit your Vercel integrations:**
- https://vercel.com/account/integrations — review every third-party OAuth integration. Remove anything you don't actively use.
- https://vercel.com/account/tokens — review all personal and team API tokens. Rotate anything older than 90 days or held by a service you no longer use.
- **Teams settings → Members** — confirm only active humans have access. Remove former contractors and stale service accounts.
- **Connected Git integrations** — GitHub/GitLab/Bitbucket. Verify scope is repo-level, not org-wide admin.

**Before authorizing any new AI tool to connect to your Vercel account**, run the four-channel check in [docs/12-supply-chain-safety.md](../docs/12-supply-chain-safety.md#four-channel-vendor-check-added-in-v160-after-vercelcontextai-breach): DNS/firewall logs, browser history, email invitations, and identity-provider audit logs.

### Long-term: move secrets out of Vercel

Vercel-direct env vars are convenient but concentrate risk. After a breach you are stuck rotating everything manually. Consider migrating to a dedicated secret manager that syncs to Vercel:

- **[Doppler](https://www.doppler.com/)** — native Vercel integration, auto-sync, audit logs, rotation is a single command
- **[Infisical](https://infisical.com/)** — open-source option, self-hostable
- **[1Password Secrets Automation](https://1password.com/developers/secrets-automation)** — if already on 1Password
- **[HashiCorp Vault](https://www.hashicorp.com/en/products/vault)** — heavyweight, appropriate for regulated workloads

With a secret manager in front of Vercel, a compromised Vercel account is a smaller blast radius — secrets live in the manager and rotation is one step instead of thirty. Vercel still holds the synced copies, so store those as type Secret and rotate them after any Vercel incident.

---

## 6. Common Next.js Vulnerabilities to Scan For

1. **Server Actions without auth** - Next.js Server Actions can be called directly
2. **Unvalidated redirects** - `redirect()` with user-controlled URLs
3. **SSRF via fetch** - server-side fetch with user-controlled URLs
4. **Cache poisoning** - manipulating cached responses
5. **Path traversal** - dynamic routes that access the filesystem
6. **Prototype pollution** - deep merging user input into objects
