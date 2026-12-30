# Supabase Security Hardening Guide

*Educational only, provided "as is." Not professional advice. See the [full disclaimer](../README.md).*

**For teams using Supabase in the post-Mythos era.**

Supabase is built on PostgreSQL, PostgREST, GoTrue, and Realtime. Each layer has its own attack surface. This guide covers hardening specific to Supabase deployments.

> **What changed in 2026**
>
> - **API keys:** the old `anon` and `service_role` keys are due to be deprecated in early 2027. Move to publishable keys (`sb_publishable_...`, safe in a browser when RLS is on) and secret keys (`sb_secret_...`, server only) ([migration guide](https://supabase.com/docs/guides/getting-started/migrating-to-new-api-keys)).
> - **New tables:** since October 30, 2026, new tables in `public` are not exposed to the Data API automatically; you grant access explicitly. **Tables that existed before keep their old grants**, so audit those ([changelog](https://supabase.com/changelog/45329-breaking-change-tables-not-exposed-to-data-and-graphql-api-automatically)).
> - **Why it matters:** security firm UpGuard reported in September 2026 that it found 16,326 databases publicly readable because RLS was off. That is a setup mistake, not a Supabase flaw. (Secondary coverage; we have not seen the original report.)

---

## 1. Row Level Security (RLS)

RLS is your primary data access control. If it's wrong, everything is exposed.

### Audit Checklist

```sql
-- Find all tables WITHOUT RLS enabled (add any other schema you expose through the API)
SELECT n.nspname AS schema, c.relname AS table_name
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE c.relkind IN ('r', 'p')
  AND n.nspname IN ('public')
  AND NOT c.relrowsecurity
ORDER BY 1, 2;

-- Review what the policies actually allow
SELECT schemaname, tablename, policyname, roles, cmd, qual, with_check
FROM pg_policies WHERE schemaname = 'public';
```

**Every table that stores user data must have RLS enabled.** No exceptions. Turning RLS on with no policies blocks all browser access to that table, so write and test the policies on a staging project first.

### Common RLS Mistakes

1. **Overly permissive anonymous policies**
```sql
-- BAD: Allows anyone to read everything
CREATE POLICY "public read" ON documents FOR SELECT USING (true);

-- GOOD: Only authenticated users can read their own
CREATE POLICY "user read own" ON documents FOR SELECT
  TO authenticated
  USING ((SELECT auth.uid()) = user_id);
```

2. **Missing policies on related tables**
If `documents` has RLS but `document_comments` doesn't, attackers read comments to infer document content.

3. **Security Definer functions bypassing RLS**
```sql
-- DANGEROUS: This function runs with the function owner's privileges
CREATE OR REPLACE FUNCTION get_all_data()
RETURNS SETOF documents
LANGUAGE sql
SECURITY DEFINER  -- Bypasses RLS!
AS $$
  SELECT * FROM documents;
$$;

-- SAFER: Use SECURITY INVOKER (the PostgreSQL default)
CREATE OR REPLACE FUNCTION get_user_data()
RETURNS SETOF documents
LANGUAGE sql
SECURITY INVOKER  -- Respects RLS
AS $$
  SELECT * FROM documents;
$$;
```
If a function truly needs SECURITY DEFINER, check the caller's rights inside it, add `SET search_path = ''`, keep it out of `public`, and `REVOKE EXECUTE ... FROM PUBLIC, anon`.

4. **Views with Security Definer**
```sql
-- Views run with their owner's rights (bypassing RLS) unless security_invoker is on
SELECT c.relname AS view_name, c.reloptions
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE c.relkind = 'v' AND n.nspname = 'public'
  AND NOT COALESCE(c.reloptions::text ILIKE ANY (ARRAY['%security_invoker=on%', '%security_invoker=true%']), false);

-- Convert (PostgreSQL 15 or later) to Security Invoker
ALTER VIEW my_view SET (security_invoker = on);
```

---

## 2. Edge Functions

### Security Checklist

- [ ] Every edge function validates the JWT before processing
- [ ] Input validation on all request parameters
- [ ] Error messages don't leak internal details
- [ ] Functions use a secret key (`sb_secret_...`, or the older `service_role`) only when absolutely necessary; it bypasses RLS
- [ ] CORS headers are restrictive (not `*`)

```typescript
// GOOD: Validate auth in every edge function
import { createClient } from 'npm:@supabase/supabase-js@2'

Deno.serve(async (req) => {
  const authHeader = req.headers.get('Authorization')
  if (!authHeader) {
    return new Response('Unauthorized', { status: 401 })
  }

  const supabase = createClient(
    Deno.env.get('SUPABASE_URL')!,
    Deno.env.get('SUPABASE_ANON_KEY')!, // use your publishable key once you have migrated
    { global: { headers: { Authorization: authHeader } } }
  )

  const { data: { user }, error } = await supabase.auth.getUser()
  if (error || !user) {
    return new Response('Unauthorized', { status: 401 })
  }

  // Now proceed with authenticated user context
})
```

---

## 3. API Security

Supabase exposes PostgREST directly. This is powerful but dangerous if misconfigured.

### Lock Down the API

> **This will break a live app until the right grants are back.** Run it on staging first, list every table your app uses, and do the revoke and grants in one transaction.

```sql
-- Revoke direct table access from anon and authenticated roles
-- Grants decide which tables a role can touch; RLS decides which rows. You need both.
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM anon;
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM authenticated;

-- Then grant specific permissions that RLS will filter
GRANT SELECT ON specific_table TO authenticated;
GRANT INSERT ON specific_table TO authenticated;
-- Tables created after October 30, 2026 also need an explicit GRANT before the API can see them
```

### Rate Limiting

**Supabase Auth has built-in rate limits** for sign-in, sign-up and one-time codes. Review them under Authentication → Rate Limits ([docs](https://supabase.com/docs/guides/auth/rate-limits)). The Data API and your own functions need their own limits:
- Put sensitive operations behind your own server or edge function and rate-limit there (Cloudflare or Vercel Firewall rules)
- A limit on your website does not cover the `*.supabase.co` API address, which anyone with the public key can call directly

---

## 4. Authentication (GoTrue)

- [ ] Email confirmation required for new accounts
- [ ] Password minimum length and complexity enforced
- [ ] Auth rate limits reviewed, and CAPTCHA protection enabled on sign-up and sign-in
- [ ] MFA available for sensitive operations
- [ ] JWT expiration set appropriately (not too long)
- [ ] Refresh token rotation enabled
- [ ] OAuth providers configured with minimal scopes

Review these in the dashboard under Authentication; they are not stored in a table you can query on a hosted project.

---

## 5. Storage

- [ ] Storage buckets have appropriate RLS policies
- [ ] File type restrictions enforced (not just client-side)
- [ ] File size limits set
- [ ] No sensitive files in public buckets
- [ ] Upload paths don't allow directory traversal

---

## 6. Database Hardening

```sql
-- Check for functions with SECURITY DEFINER
SELECT proname, prosecdef 
FROM pg_proc 
JOIN pg_namespace ON pg_proc.pronamespace = pg_namespace.oid
WHERE nspname = 'public' AND prosecdef = true;

-- Check for overly permissive grants
SELECT grantee, privilege_type, table_name 
FROM information_schema.table_privileges 
WHERE table_schema = 'public'
ORDER BY grantee, table_name;

-- Review all triggers (potential backdoors)
SELECT trigger_name, event_manipulation, event_object_table, action_statement
FROM information_schema.triggers
WHERE trigger_schema = 'public';
```

---

## 7. Multi-Project Considerations

If you run multiple Supabase projects (common for dev/staging/prod):

- [ ] Production credentials are NOT shared with dev/staging
- [ ] Dev/staging don't have production data (use synthetic data)
- [ ] Each project has its own secret keys
- [ ] Dashboard access is restricted per-project
- [ ] Database passwords are unique per project

---

## 8. Mythos-Specific Scan Targets

You do not need Mythos for this. A generally available model can review these on your own code today; see [Defensive AI Scanning](../docs/14-defensive-ai-scanning.md). Point it at:

1. **All RLS policies** - can it find a bypass?
2. **Edge function auth flows** - can it find a race condition?
3. **PostgREST query patterns** - can it craft a query that leaks data?
4. **Storage access patterns** - can it access files it shouldn't?
5. **Auth flow** - can it forge a session, bypass MFA, or hijack a token?
