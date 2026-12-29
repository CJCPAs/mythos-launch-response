#!/bin/bash
# Mythos Readiness: CISA Known Exploited Vulnerabilities Monitor
# Usage: bash check-cisa-kev.sh [optional: vendor or product to filter]
# Requires: curl, jq
# Offline or testing: KEV_FILE=/path/to/catalog.json bash check-cisa-kev.sh

set -euo pipefail

FILTER="${1:-}"

CYAN='\033[0;36m'; WHITE='\033[1;37m'; RED='\033[0;31m'
YELLOW='\033[1;33m'; GRAY='\033[0;37m'; NC='\033[0m'

echo -e "\n${CYAN}========================================"
echo " CISA KNOWN EXPLOITED VULNERABILITIES"
echo " $(date '+%Y-%m-%d %H:%M:%S')"
echo -e "========================================${NC}\n"

if ! command -v curl &>/dev/null || ! command -v jq &>/dev/null; then
    echo "Requires curl and jq. Install with:"
    echo "  apt install curl jq"
    echo "  brew install curl jq"
    exit 1
fi

KEV_URL="https://www.cisa.gov/sites/default/files/feeds/known_exploited_vulnerabilities.json"
# CISA's own GitHub mirror, used when cisa.gov is blocked or down.
KEV_MIRROR="https://raw.githubusercontent.com/cisagov/kev-data/develop/known_exploited_vulnerabilities.json"

KEV_TMP=$(mktemp)
trap 'rm -f "$KEV_TMP"' EXIT

valid_catalog() {
    jq -e '(.vulnerabilities | type == "array") and (.vulnerabilities | length > 0)' "$1" &>/dev/null
}

if [ -n "${KEV_FILE:-}" ]; then
    echo -e "${WHITE}Reading KEV catalog from $KEV_FILE...${NC}"
    if ! cp -- "$KEV_FILE" "$KEV_TMP" || ! valid_catalog "$KEV_TMP"; then
        echo "Not a valid KEV catalog: $KEV_FILE" >&2
        exit 1
    fi
else
    echo -e "${WHITE}Downloading KEV catalog...${NC}"
    if ! { curl -fsSL --max-time 60 -o "$KEV_TMP" "$KEV_URL" && valid_catalog "$KEV_TMP"; }; then
        echo -e "${YELLOW}cisa.gov did not return a valid catalog; trying CISA's GitHub mirror...${NC}"
        if ! { curl -fsSL --max-time 60 -o "$KEV_TMP" "$KEV_MIRROR" && valid_catalog "$KEV_TMP"; }; then
            echo "Could not download the KEV catalog. Nothing was checked." >&2
            exit 1
        fi
    fi
fi

jq -r '"Catalog version: \(.catalogVersion // "unknown") (released \(.dateReleased // "unknown"))"' "$KEV_TMP"
TOTAL=$(jq '.vulnerabilities | length' "$KEV_TMP")
echo -e "Total known exploited vulnerabilities: ${RED}$TOTAL${NC}"
echo -e "${GRAY}Flags: RANSOMWARE = used in ransomware attacks."
echo -e "       TRIAGE = CISA also asks agencies to check for compromise, not just patch.${NC}\n"

# "N days ago" for GNU date (Linux) and BSD date (macOS)
days_ago() {
    date -d "-$1 days" '+%Y-%m-%d' 2>/dev/null || date -v-"$1"d '+%Y-%m-%d'
}

# Shared jq helpers
JQ_LIB='
def flags:
    (if .knownRansomwareCampaignUse == "Known" then " | RANSOMWARE" else "" end)
    + (if .forensicTriage == "Yes" then " | TRIAGE" else "" end);
def line:
    "  \(.dateAdded) | due \(.dueDate) | \(.cveID) | \(.vendorProject) | \(.product)\(flags)";
'

# ── ADDED IN THE LAST 7 DAYS ─────────────────────────────
WEEK_AGO=$(days_ago 7)
MONTH_AGO=$(days_ago 30)

echo -e "${WHITE}Added in the last 7 days (since $WEEK_AGO):${NC}\n"
RECENT=$(jq -r --arg since "$WEEK_AGO" "$JQ_LIB"'
    [.vulnerabilities[] | select(.dateAdded >= $since)]
    | sort_by(.dateAdded) | reverse | .[] | line' "$KEV_TMP")
if [ -n "$RECENT" ]; then
    echo "$RECENT"
else
    echo -e "  ${GRAY}None. The 10 most recent entries are:${NC}"
    jq -r "$JQ_LIB"'.vulnerabilities | sort_by(.dateAdded) | reverse | .[0:10] | .[] | line' "$KEV_TMP"
fi

MONTH_COUNT=$(jq --arg since "$MONTH_AGO" '[.vulnerabilities[] | select(.dateAdded >= $since)] | length' "$KEV_TMP")
echo -e "\n  $MONTH_COUNT added in the last 30 days (since $MONTH_AGO)"

# ── FILTERED SEARCH ───────────────────────────────────────
if [ -n "$FILTER" ]; then
    echo -e "\n${WHITE}Filtering for: $FILTER${NC}\n"
    # shellcheck disable=SC2016
    JQ_MATCH='[.vulnerabilities[]
        | select((.vendorProject + " " + .product) | ascii_downcase | contains($f | ascii_downcase))]
        | sort_by(.dateAdded) | reverse'
    MATCH_COUNT=$(jq --arg f "$FILTER" "$JQ_MATCH | length" "$KEV_TMP")

    if [ "$MATCH_COUNT" -gt 0 ]; then
        jq -r --arg f "$FILTER" "$JQ_LIB$JQ_MATCH"' | .[0:20] | .[] | line' "$KEV_TMP"
        echo -e "\n  ${YELLOW}$MATCH_COUNT matches for '$FILTER' (newest 20 shown)${NC}"
    else
        echo -e "  ${GRAY}No matches for '$FILTER'. That is not proof the product is safe: check the vendor's advisories.${NC}"
    fi
fi

# ── DUE DATE CHECK ────────────────────────────────────────
# Due dates bind US federal civilian agencies. For everyone else they are a
# useful signal of urgency. Many entries now get only 3 days.
TODAY=$(date '+%Y-%m-%d')
echo -e "\n${WHITE}Federal patch deadline today or later:${NC}\n"
UPCOMING=$(jq -r --arg today "$TODAY" "$JQ_LIB"'
    [.vulnerabilities[] | select(.dueDate >= $today)]
    | sort_by(.dueDate) | .[0:30] | .[] | line' "$KEV_TMP")
if [ -n "$UPCOMING" ]; then
    echo "$UPCOMING"
else
    echo -e "  ${GRAY}No open deadlines${NC}"
fi

# ── STATS ─────────────────────────────────────────────────
echo -e "\n${WHITE}Top 10 vendors in the KEV catalog (all time):${NC}\n"
jq -r '[.vulnerabilities[].vendorProject] | group_by(.) | map([length, .[0]])
    | sort_by(-.[0]) | .[0:10] | .[] | "  \(.[0])\t\(.[1])"' "$KEV_TMP"

echo -e "\n${GRAY}Source: https://www.cisa.gov/known-exploited-vulnerabilities-catalog"
echo -e "Run at least weekly. Add a vendor or product filter: bash check-cisa-kev.sh microsoft${NC}\n"
