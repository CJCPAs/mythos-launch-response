# Supabase Hardening Reference

## Critical Checks

```sql
-- Tables without RLS (add any other schema exposed through the API)
SELECT n.nspname, c.relname FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE c.relkind IN ('r','p') AND n.nspname IN ('public') AND NOT c.relrowsecurity;

-- Security Definer functions (bypass RLS)
SELECT proname, prosecdef FROM pg_proc JOIN pg_namespace ON pg_proc.pronamespace = pg_namespace.oid
WHERE nspname = 'public' AND prosecdef = true;

-- Overly permissive grants
SELECT grantee, privilege_type, table_name FROM information_schema.table_privileges WHERE table_schema = 'public';
```

## Hardening Actions

1. Enable RLS on ALL tables with user data — no exceptions. RLS with no policy blocks all browser access, so test policies on staging first
2. Audit RLS policies for USING(true) (overly permissive)
3. Convert Security Definer functions to Security Invoker; where one is needed, set `search_path = ''` and revoke EXECUTE from anon
4. Convert Security Definer views: `ALTER VIEW my_view SET (security_invoker = on)`
5. Validate JWT in every edge function before processing
6. Restrict CORS (not `*`)
7. Limit grants for anon/authenticated to the tables the app uses, plus RLS. **Revoking everything breaks a live app until grants are restored**: do it on staging, in one transaction. New `public` tables need explicit grants since October 30, 2026; older tables keep their old grants
8. Review built-in Auth rate limits (Authentication → Rate Limits); add your own limits for sensitive operations. A limit on the website does not cover the `*.supabase.co` API
9. Enable email confirmation, enforce password complexity
10. Enable refresh token rotation
11. Audit storage bucket policies and file type restrictions
12. Move from `anon`/`service_role` keys to `sb_publishable_...` / `sb_secret_...` (old keys due to be deprecated in early 2027). Secret keys never go in a browser

## Mythos Context
Supabase exposes PostgREST directly. RLS is the primary defense. SECURITY DEFINER functions and views are common bypasses. Review all RLS policies with a current generally available model; Mythos access is not needed.
