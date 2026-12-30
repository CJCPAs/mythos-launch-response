# WordPress Security Hardening Guide

*Educational only, provided "as is." Not professional advice. See the [full disclaimer](../README.md).*

**For organizations running WordPress sites in the post-Mythos era.**

WordPress powers roughly 40% of the web. It's also one of the most targeted platforms — plugins, themes, and core all present attack surface. In the second half of 2026 WordPress **core** and **PHP** were both exploited, so updating plugins alone is not enough.

> **Check these today (as of 29 December 2026).** All are in the [CISA KEV catalog](https://www.cisa.gov/known-exploited-vulnerabilities-catalog).
>
> | Issue | Added to KEV | Fixed in |
> |-------|--------------|----------|
> | **wp2shell**, CVE-2026-63030 with CVE-2026-60137: takeover of a **default install** without a login | Jul 21, 2026 | 7.0.2, 6.9.5 (6.8.6 for the SQL injection part) |
> | CVE-2026-87902: template file inclusion leading to code execution | Sep 25, 2026 | 7.1.2 |
> | CVE-2026-119977: code execution during the upgrade window, versions 4.7.0 to 7.1.3 | Nov 3, 2026 | 7.1.4 |
> | **PHP2Shell**, CVE-2026-109618 / -109619: takeover through PHP itself, without a login | Oct 26, 2026 | PHP 8.5.12, 8.4.27, 8.3.36, 8.2.35 ([Help Net Security](https://www.helpnetsecurity.com/2026/10/21/php2shell-php-vulnerabilities-patched-cve-2026-109618-cve-2026-109619/)) |
> | cPanel/WHM CVE-2026-41940 (used in ransomware attacks) | Apr 30, 2026 | Ask your host whether and when they patched |
>
> **Current release: WordPress 7.2** (December 8, 2026). The newest 7.1 release is 7.1.5. Fix versions come from secondary sources; confirm them in the [WordPress release news](https://wordpress.org/news/category/releases/).
>
> **If your site ran an unpatched version between July and November 2026, updating is not enough.** Look for unknown admin users, unfamiliar plugins, changed core files (`wp core verify-checksums`) and unknown scheduled tasks. Then change all passwords, database credentials and salts. If you find anything, restore a clean backup or get professional help.

---

## 1. Core WordPress

### Update Everything

```bash
# Back up the files and database first

# WP-CLI: Update core, all plugins, and all themes
wp core update
wp core update-db
wp plugin update --all
wp theme update --all

# Confirm core files match the official release
wp core verify-checksums

# Check current versions
wp core version
wp plugin list --fields=name,version,update_version,status
wp theme list --fields=name,version,update_version,status
```

- [ ] **Auto-updates enabled for core** — Dashboard → Updates → "Enable automatic updates for all new versions of WordPress"
- [ ] **Auto-updates enabled for all plugins** — Plugins → Enable auto-updates for each
- [ ] **Auto-updates enabled for all themes** — Themes → Enable auto-updates
- [ ] **PHP is a patched, supported build** — 8.4 or later preferred. Minimum safe builds after PHP2Shell: 8.5.12, 8.4.27, 8.3.36, 8.2.35. PHP 8.1 and older get no fixes. Hosts and Linux distributions may patch without changing the version number, so ask
- [ ] **MySQL/MariaDB version is current**

### Plugin Audit

Plugins remain the largest attack surface on most WordPress sites.

- [ ] **Remove all inactive plugins** — inactive doesn't mean safe. The code is still on the server.
- [ ] **Remove all unused themes** — keep only your active theme and one default fallback
- [ ] **Audit each active plugin:**
  - When was it last updated? (>12 months = risk)
  - How many active installations? (<1,000 = higher risk)
  - Does it have a security track record? (check WPScan Vulnerability Database)
  - Does it need the permissions it has? (a contact form plugin shouldn't need file system access)
- [ ] **Never install plugins from** unofficial sources, nulled/pirated plugins, or random zip files
- [ ] **Check for known vulnerable plugins:**
  ```bash
  # WPScan (free API key available)
  wpscan --url https://yoursite.com --enumerate vp --api-token YOUR_TOKEN
  ```

---

## 2. Authentication and Access

### Admin Security

- [ ] **Change the default admin username** — if your admin is "admin", attackers already know half the credential
- [ ] **Use strong unique passwords** (16+ characters, password manager)
- [ ] **Enable two-factor authentication** — plugins: WP 2FA, Two Factor Authentication, or Wordfence
- [ ] **Limit login attempts** — plugins: Limit Login Attempts Reloaded, or handled by Wordfence
- [ ] **Hide the login page** (optional but reduces automated attacks):
  ```
  # Change wp-login.php URL via plugin (WPS Hide Login)
  # Or via server config — NOT security through obscurity alone, but reduces noise
  ```

### User Audit

- [ ] Review all user accounts: Users → All Users
- [ ] Remove any unknown or inactive accounts
- [ ] Verify each account has the minimum necessary role (don't make everyone an admin)
- [ ] Disable user registration if not needed: Settings → General → Uncheck "Anyone can register"

### XML-RPC

- [ ] **Disable XML-RPC** unless you specifically need it (Jetpack, WordPress mobile app)
  ```apache
  # .htaccess
  <Files xmlrpc.php>
    Require all denied
  </Files>
  ```
  Or use a security plugin to disable it.

---

## 3. Server-Level Hardening

### File Permissions

```bash
# Set correct file permissions
find /var/www/html -type d -exec chmod 755 {} \;
find /var/www/html -type f -exec chmod 644 {} \;

# Protect wp-config.php
chmod 600 wp-config.php   # if the site goes down, the web server runs as another user: use 640 with its group

# Protect .htaccess
chmod 644 .htaccess
```

### wp-config.php Security

```php
// Add to wp-config.php:

// Disable file editing from admin panel (prevents attackers from editing theme/plugin files)
define('DISALLOW_FILE_EDIT', true);

// Force SSL for admin
define('FORCE_SSL_ADMIN', true);

// Limit post revisions (reduces database bloat)
define('WP_POST_REVISIONS', 5);

// Unique security keys (regenerate at https://api.wordpress.org/secret-key/1.1/salt/)
// Replace the default keys in wp-config.php with fresh ones
```

### .htaccess Hardening

Apache 2.4 only (nginx ignores `.htaccess`). Put these **outside** the `# BEGIN WordPress` / `# END WordPress` lines, keep a copy of the old file, and test the site straight away.

```apache
# Protect wp-includes
<IfModule mod_rewrite.c>
  RewriteEngine On
  RewriteBase /
  RewriteRule ^wp-admin/includes/ - [F,L]
  RewriteRule !^wp-includes/ - [S=3]
  RewriteRule ^wp-includes/[^/]+\.php$ - [F,L]
  RewriteRule ^wp-includes/js/tinymce/langs/.+\.php - [F,L]
  RewriteRule ^wp-includes/theme-compat/ - [F,L]
</IfModule>

# Prevent directory browsing
Options -Indexes

# Block access to sensitive files
<FilesMatch "^(wp-config\.php|readme\.html|license\.txt)$">
  Require all denied
</FilesMatch>

# Security headers
<IfModule mod_headers.c>
  Header set X-Content-Type-Options "nosniff"
  Header set X-Frame-Options "SAMEORIGIN"
  Header set Referrer-Policy "strict-origin-when-cross-origin"
  # Start with a low max-age. Add includeSubDomains only if every subdomain uses HTTPS.
  Header set Strict-Transport-Security "max-age=31536000"
</IfModule>
```

---

## 4. Security Plugins

Pick ONE comprehensive security plugin (running multiple causes conflicts):

| Plugin | Free Tier | Notes |
|--------|-----------|-------|
| **Wordfence** | Yes | Firewall, malware scan, login security, threat intelligence; the free tier gets new firewall rules later than the paid one |
| **Sucuri Security** | Yes | Audit logging, file integrity monitoring, remote malware scanning |
| **Solid Security** (formerly iThemes Security) | Yes | 30+ security hardening steps, two-factor auth, brute force protection |
| **All-In-One WP Security** | Yes | Comprehensive free option with good UI |

Whichever you choose:
- [ ] Firewall enabled and configured
- [ ] Malware scanning scheduled (daily)
- [ ] File integrity monitoring enabled
- [ ] Login protection (limit attempts, CAPTCHA, 2FA)
- [ ] Email alerts configured for security events

---

## 5. Database Security

```sql
-- Change the default table prefix (if still wp_)
-- This must be done carefully - backup first!
-- Better to set a custom prefix during initial installation

-- Check for unknown admin users
SELECT * FROM wp_users 
JOIN wp_usermeta ON wp_users.ID = wp_usermeta.user_id 
WHERE wp_usermeta.meta_key = 'wp_capabilities' 
AND wp_usermeta.meta_value LIKE '%administrator%';
```

If your table prefix is not `wp_`, change the table names **and** the `wp_capabilities` key to match. Or run `wp user list --role=administrator`.

- [ ] Database backups automated (daily minimum)
- [ ] Database credentials are strong and unique
- [ ] Database is not accessible from the internet (localhost or private network only)
- [ ] Table prefix is not the default `wp_` (for new installations)

---

## 6. Backup Strategy

- [ ] **Daily automated backups** — plugins: UpdraftPlus, BlogVault, BackWPup
- [ ] Backups stored **off-server** (cloud storage, not just /wp-content/backups/)
- [ ] At least one backup copy is **air-gapped**
- [ ] **Test restore performed** — download a backup and restore it to a test environment
- [ ] Backup includes: database, wp-content (uploads, themes, plugins), and wp-config.php

---

## 7. Monitoring

- [ ] **Uptime monitoring** — UptimeRobot (free), Pingdom, or similar
- [ ] **File change detection** — security plugin monitors for unexpected file changes
- [ ] **Login alerts** — get notified of admin logins
- [ ] **Google Search Console** — monitors for malware/spam warnings from Google
- [ ] **WPScan monitoring** — paid plans offer continuous vulnerability monitoring

---

## 8. Mythos-Specific Concerns

Consider:

- WordPress core is widely reviewed, yet it had three exploited code-execution issues between July and November 2026 (table at the top). Keep core on automatic updates
- Plugins usually get far less review than core
- The average WordPress site runs 20-30 plugins, each with its own codebase, its own maintainer, and its own update cycle
- Mythos-class scanning pointed at popular WordPress plugins will find vulnerabilities that years of human review have missed
- Attackers can build an exploit from a published fix quickly, so apply security updates the day they ship

**If you run WordPress: auto-update everything, remove what you don't need, and have a WAF in front of it.**

---

## Quick Wins (Do Today)

1. Back up, then run `wp core update` and `wp plugin update --all`; ask your host which PHP build you are on
2. Delete all inactive plugins and unused themes
3. Enable auto-updates for core, plugins, and themes
4. Install and configure one security plugin (Wordfence recommended for free tier)
5. Disable XML-RPC if you don't need it
