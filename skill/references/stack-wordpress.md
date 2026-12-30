# WordPress Hardening Reference

## Critical Checks

**Core and PHP were exploited in 2026 (all in KEV):** wp2shell CVE-2026-63030/-60137 (default installs; fixed 7.0.2, 6.9.5), CVE-2026-87902 (7.1.2), CVE-2026-119977 (7.1.4), PHP2Shell CVE-2026-109618/-109619 (PHP 8.5.12, 8.4.27, 8.3.36, 8.2.35). Current WordPress is 7.2 (Dec 8, 2026). A site unpatched at any time from July to November 2026 needs a compromise check, not just an update.

```bash
wp core version            # Is core current?
wp core verify-checksums   # Do core files match the official release?
wp user list --role=administrator   # Any admin you do not recognize?
php -v                     # Patched build? (ask the host; distributions may patch without a new number)
wp plugin list --fields=name,version,update_version,status  # Any outdated?
wp theme list --fields=name,version,update_version,status   # Any outdated?
```

## Hardening Actions

1. Back up, then update everything: `wp core update && wp plugin update --all && wp theme update --all`
2. Enable auto-updates for core, plugins, and themes
3. Delete ALL inactive plugins and unused themes
4. Run WPScan: `wpscan --url https://yoursite.com --enumerate vp`
5. wp-config.php: Add `define('DISALLOW_FILE_EDIT', true);` and `define('FORCE_SSL_ADMIN', true);`
6. Disable XML-RPC (unless needed for Jetpack/mobile app)
7. Install ONE security plugin (Wordfence recommended)
8. Set file permissions: directories 755, files 644, wp-config.php 600 (640 with the web server's group if the site breaks)
9. .htaccess: Add security headers, block wp-includes, disable directory browsing
10. Database: Strong unique credentials, localhost only, non-default table prefix for new installs

## Mythos Context
Plugins remain the largest attack surface. Average site runs 20-30 plugins, each with its own codebase. Mythos-class scanning of popular plugins will find vulnerabilities that years of review missed. Auto-update everything, remove what you don't need, WAF in front.
