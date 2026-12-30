#!/bin/bash
# Mythos Readiness: Dependency and Supply Chain Audit
# Usage: bash audit-dependencies.sh [path-to-project]
# Checks npm, pip, system packages, and Docker images
# Does not change the project. npm audit and pip-audit send package names and
# versions to their advisory services.

# No "set -e": a failed check must not stop the remaining checks.
set -u

PROJECT_DIR="${1:-.}"
if ! PROJECT_DIR=$(cd "$PROJECT_DIR" 2>/dev/null && pwd); then
    echo "Not a folder: ${1:-.}" >&2
    exit 1
fi

PASS=0; FAIL=0; WARN=0

GREEN='\033[0;32m'; RED='\033[0;31m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; WHITE='\033[1;37m'; GRAY='\033[0;37m'; NC='\033[0m'

report() {
    case $1 in
        PASS) echo -e "  ${GREEN}[PASS]${NC} $2"; PASS=$((PASS + 1)) ;;
        FAIL) echo -e "  ${RED}[FAIL]${NC} $2"; FAIL=$((FAIL + 1)) ;;
        WARN) echo -e "  ${YELLOW}[WARN]${NC} $2"; WARN=$((WARN + 1)) ;;
        INFO) echo -e "  ${GRAY}[INFO]${NC} $2" ;;
    esac
}

echo -e "\n${CYAN}========================================"
echo " MYTHOS READINESS: DEPENDENCY AUDIT"
echo " $(date '+%Y-%m-%d %H:%M:%S')"
echo " Project: $PROJECT_DIR"
echo -e "========================================${NC}\n"

# ── 1. NODE.JS / NPM ─────────────────────────────────────
if [ -f "$PROJECT_DIR/package.json" ]; then
    echo -e "${WHITE}1. NODE.JS DEPENDENCIES${NC}"
    report INFO "package.json found"

    if command -v npm &>/dev/null; then
        # npm audit
        AUDIT_JSON=$(cd "$PROJECT_DIR" && npm audit --omit=dev --json 2>/dev/null)
        COUNTS=$(echo "$AUDIT_JSON" | python3 -c "
import sys, json
v = json.load(sys.stdin)['metadata']['vulnerabilities']
print(v['critical'], v['high'], v['total'])" 2>/dev/null)
        if [ -z "$COUNTS" ]; then
            report WARN "npm audit did not complete (it needs npm's package-lock.json and network access) — NOT audited"
        else
            read -r CRITICAL HIGH TOTAL_VULNS <<< "$COUNTS"
            if [ "$TOTAL_VULNS" -eq 0 ]; then
                report PASS "npm audit: no known vulnerabilities in production dependencies"
            else
                if [ "$CRITICAL" -gt 0 ]; then
                    report FAIL "npm audit: $CRITICAL CRITICAL vulnerabilities found"
                fi
                if [ "$HIGH" -gt 0 ]; then
                    report FAIL "npm audit: $HIGH HIGH vulnerabilities found"
                fi
                if [ "$CRITICAL" -eq 0 ] && [ "$HIGH" -eq 0 ]; then
                    report WARN "npm audit: $TOTAL_VULNS lower-severity vulnerabilities found"
                fi
                report INFO "Run 'npm audit' for details"
            fi
        fi

        # Outdated packages
        OUTDATED=$(cd "$PROJECT_DIR" && npm outdated --json 2>/dev/null)
        OUTDATED_COUNT=$(echo "${OUTDATED:-{\}}" | python3 -c "
import sys, json
d = json.load(sys.stdin)
print('error' if 'error' in d and 'code' in d.get('error', {}) else len(d))" 2>/dev/null || echo "error")
        if [ "$OUTDATED_COUNT" = "error" ]; then
            report WARN "npm outdated did not complete"
        elif [ "$OUTDATED_COUNT" -eq 0 ]; then
            report PASS "All npm packages up to date"
        else
            report WARN "$OUTDATED_COUNT npm packages have newer versions"
        fi

        # Check for lockfile
        if [ -f "$PROJECT_DIR/package-lock.json" ] || [ -f "$PROJECT_DIR/yarn.lock" ] || [ -f "$PROJECT_DIR/pnpm-lock.yaml" ]; then
            report PASS "Lockfile present (dependency versions pinned)"
        else
            report FAIL "No lockfile found — dependency versions not pinned (supply chain risk)"
        fi
    else
        report WARN "npm not installed — cannot audit Node.js dependencies"
    fi
else
    echo -e "${WHITE}1. NODE.JS${NC}"
    report INFO "No package.json found — skipping npm audit"
fi

# ── 2. PYTHON / PIP ──────────────────────────────────────
echo ""
if [ -f "$PROJECT_DIR/requirements.txt" ] || [ -f "$PROJECT_DIR/pyproject.toml" ] || [ -f "$PROJECT_DIR/Pipfile" ]; then
    echo -e "${WHITE}2. PYTHON DEPENDENCIES${NC}"

    if command -v pip-audit &>/dev/null; then
        # Point pip-audit at the project; with no argument it audits this machine's
        # own Python environment instead.
        if [ -f "$PROJECT_DIR/requirements.txt" ]; then
            PIP_JSON=$(cd "$PROJECT_DIR" && pip-audit -r requirements.txt --format json 2>/dev/null)
        elif [ -f "$PROJECT_DIR/pyproject.toml" ]; then
            PIP_JSON=$(cd "$PROJECT_DIR" && pip-audit --format json . 2>/dev/null)
        else
            PIP_JSON=""
        fi
        VULN_COUNT=$(echo "$PIP_JSON" | python3 -c "
import sys, json
print(sum(len(d.get('vulns', [])) for d in json.load(sys.stdin)['dependencies']))" 2>/dev/null)
        if [ -z "$VULN_COUNT" ]; then
            report WARN "pip-audit did not complete (Pipfile-only projects must be exported to requirements.txt) — NOT audited"
        elif [ "$VULN_COUNT" -eq 0 ]; then
            report PASS "pip-audit: no known vulnerabilities found"
        else
            report FAIL "pip-audit: $VULN_COUNT vulnerabilities found"
            report INFO "Run 'pip-audit -r requirements.txt' in the project for details"
        fi
    else
        report WARN "pip-audit not installed — install with: pip install pip-audit"
    fi
else
    echo -e "${WHITE}2. PYTHON${NC}"
    report INFO "No Python project files found — skipping pip audit"
fi

# ── 3. DOCKER IMAGES ─────────────────────────────────────
echo ""
if [ -f "$PROJECT_DIR/Dockerfile" ] || [ -f "$PROJECT_DIR/docker-compose.yml" ] || [ -f "$PROJECT_DIR/docker-compose.yaml" ]; then
    echo -e "${WHITE}3. DOCKER IMAGES${NC}"
    report INFO "Docker configuration found"

    if command -v trivy &>/dev/null; then
        report INFO "Scanning with Trivy..."
        # Scan the Dockerfile for misconfigurations
        if [ -f "$PROJECT_DIR/Dockerfile" ]; then
            MISCONFIG=$(trivy config --severity HIGH,CRITICAL --format json "$PROJECT_DIR/Dockerfile" 2>/dev/null | python3 -c "
import sys, json
r = json.load(sys.stdin).get('Results') or []
print(sum(len(x.get('Misconfigurations') or []) for x in r))" 2>/dev/null)
            if [ -z "$MISCONFIG" ]; then
                report WARN "Trivy did not complete — Dockerfile NOT scanned"
            elif [ "$MISCONFIG" -eq 0 ]; then
                report PASS "Dockerfile: no critical/high misconfigurations"
            else
                report WARN "Dockerfile: $MISCONFIG critical/high misconfigurations found"
            fi
        fi
    elif command -v docker &>/dev/null && docker scout version &>/dev/null; then
        report INFO "Trivy not installed, Docker Scout available — run 'docker scout cves' on your images"
    else
        report WARN "Neither Trivy nor Docker Scout available — see https://trivy.dev for install steps (avoid v0.69.4, a compromised release)"
    fi

    # Check for root user in Dockerfile
    if [ -f "$PROJECT_DIR/Dockerfile" ]; then
        LAST_USER=$(grep -iE "^[[:space:]]*USER[[:space:]]" "$PROJECT_DIR/Dockerfile" | tail -1 | awk '{print $2}')
        if [ -n "$LAST_USER" ] && [[ ! "$LAST_USER" =~ ^(root|0)(:|$) ]]; then
            report PASS "Dockerfile sets a non-root USER"
        else
            report WARN "Dockerfile does not end with a non-root USER — container may run as root"
        fi
    fi
else
    echo -e "${WHITE}3. DOCKER${NC}"
    report INFO "No Docker files found — skipping container audit"
fi

# ── 4. SECRETS SCAN ───────────────────────────────────────
echo ""
echo -e "${WHITE}4. SECRETS IN CODE${NC}"
if command -v trufflehog &>/dev/null; then
    report INFO "Scanning for secrets with TruffleHog..."
    # --only-verified tests each candidate against the issuing service to see if it is live.
    if ! SECRETS=$(trufflehog filesystem "$PROJECT_DIR" --only-verified --json --no-update 2>/dev/null); then
        SECRET_COUNT="error"
    else
        SECRET_COUNT=$(echo "$SECRETS" | grep -c '"SourceMetadata"' || true)
    fi
    if [ "$SECRET_COUNT" = "error" ]; then
        report WARN "TruffleHog did not complete — secrets NOT scanned"
    elif [ "$SECRET_COUNT" -eq 0 ]; then
        report PASS "No live (verified) secrets found; expired or untestable ones are not counted"
    else
        report FAIL "$SECRET_COUNT verified secrets found in codebase — rotate immediately"
        report INFO "Run 'trufflehog filesystem $PROJECT_DIR --only-verified' for details"
    fi
else
    # Fallback: basic grep for common patterns
    report INFO "TruffleHog not installed — running basic pattern check"
    PATTERNS="sk_live_|sk_test_|sb_secret_|AKIA[A-Z0-9]{16}|password[[:space:]]*=[[:space:]]*['\"][^'\"]+['\"]|-----BEGIN.*PRIVATE KEY"
    FOUND=$(grep -rlE -e "$PATTERNS" "$PROJECT_DIR" --exclude-dir=node_modules --exclude-dir=.git --include="*.ts" --include="*.tsx" --include="*.js" --include="*.py" --include="*.php" --include=".env*" --include="*.env" --include="*.json" --include="*.yml" --include="*.yaml" --include="*.pem" --include="*.key" 2>/dev/null | head -20)
    if [ -n "$FOUND" ]; then
        report WARN "Possible secrets found in files (install TruffleHog for verified results):"
        echo "$FOUND" | while IFS= read -r file; do
            report INFO "  $file"
        done
    else
        report PASS "No obvious secret patterns found (basic scan only)"
    fi
fi

# ── 5. .GITIGNORE CHECK ──────────────────────────────────
echo ""
echo -e "${WHITE}5. GITIGNORE SAFETY${NC}"
if git -C "$PROJECT_DIR" rev-parse --is-inside-work-tree &>/dev/null; then
    # Ask git itself, so patterns such as ".env*" and parent .gitignore files count.
    for name in ".env" ".env.local" ".env.production" "example.pem" "example.key"; do
        if git -C "$PROJECT_DIR" check-ignore -q --no-index "$name"; then
            report PASS "git ignores $name"
        else
            report WARN "git does NOT ignore $name"
        fi
    done
elif [ -f "$PROJECT_DIR/.gitignore" ]; then
    for pattern in ".env" ".env.local" ".env.production" "*.pem" "*.key"; do
        if grep -qF -- "$pattern" "$PROJECT_DIR/.gitignore" 2>/dev/null; then
            report PASS ".gitignore includes $pattern"
        else
            report WARN ".gitignore does NOT include $pattern"
        fi
    done
else
    report FAIL "No .gitignore found — secrets may be committed to git"
fi

# ── 6. SYSTEM PACKAGES ───────────────────────────────────
echo ""
echo -e "${WHITE}6. SYSTEM PACKAGES${NC}"
if command -v apt &>/dev/null; then
    SECURITY_UPDATES=$(apt list --upgradable 2>/dev/null | grep -ci "security" || true)
    TOTAL_UPDATES=$(apt list --upgradable 2>/dev/null | grep -c "upgradable" || true)
    if [ "$SECURITY_UPDATES" -gt 0 ]; then
        report FAIL "$SECURITY_UPDATES security updates pending"
    elif [ "$TOTAL_UPDATES" -gt 0 ]; then
        report WARN "$TOTAL_UPDATES non-security updates pending"
    else
        report PASS "System packages up to date"
    fi
elif command -v dnf &>/dev/null; then
    UPDATES=$(dnf check-update --security 2>/dev/null | grep -c "^[a-zA-Z]" || true)
    if [ "$UPDATES" -gt 0 ]; then
        report FAIL "$UPDATES security updates pending"
    else
        report PASS "System packages up to date"
    fi
fi

# ── SUMMARY ───────────────────────────────────────────────
echo -e "\n${CYAN}========================================"
echo " AUDIT SUMMARY"
echo -e "========================================${NC}"
echo -e "  ${GREEN}PASS: $PASS${NC}"
echo -e "  ${RED}FAIL: $FAIL${NC}"
echo -e "  ${YELLOW}WARN: $WARN${NC}"
echo ""

if [ "$FAIL" -eq 0 ] && [ "$WARN" -eq 0 ]; then
    echo -e "  ${GREEN}STATUS: These checks found no issues. They cover known issues only.${NC}"
elif [ "$FAIL" -eq 0 ]; then
    echo -e "  ${YELLOW}STATUS: MOSTLY CLEAN — $WARN items to review${NC}"
else
    echo -e "  ${RED}STATUS: ACTION NEEDED — $FAIL issues to fix${NC}"
fi

echo -e "\n  ${GRAY}Full guide: https://github.com/CJCPAs/mythos-launch-response${NC}\n"
