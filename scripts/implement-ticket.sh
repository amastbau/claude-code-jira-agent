#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────
# implement-ticket.sh — Launch Claude Code with a named session
#                        to implement a Jira ticket
#
# Usage:
#   ./scripts/implement-ticket.sh PROJ-1234
#   ./scripts/implement-ticket.sh PROJ-1234 "short description"
#   ./scripts/implement-ticket.sh PROJ-1234 --fetch
# ─────────────────────────────────────────────────────────────
set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

usage() {
    echo -e "${BOLD}Usage:${NC}"
    echo "  $(basename "$0") <TICKET_ID> [description|--fetch]"
    echo ""
    echo -e "${BOLD}Examples:${NC}"
    echo "  $(basename "$0") AIPCC-1234                          # Agent names it after reading ticket"
    echo "  $(basename "$0") AIPCC-1234 \"implement global peace\"  # You provide the slug"
    echo "  $(basename "$0") AIPCC-1234 --fetch                  # Auto-fetch summary from Jira"
    exit 1
}

slugify() {
    echo "$1" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/-/g' | sed 's/--*/-/g' | sed 's/^-//;s/-$//' | cut -c1-60
}

fetch_jira_summary() {
    local ticket_id="$1"

    # Try jira CLI first
    if command -v jira &>/dev/null; then
        local summary
        summary=$(jira issue view "$ticket_id" --plain 2>/dev/null | head -1 | sed "s/^$ticket_id[[:space:]]*//" || true)
        if [[ -n "$summary" ]]; then
            echo "$summary"
            return 0
        fi
    fi

    # Fall back to REST API
    if [[ -n "${JIRA_BASE_URL:-}" && -n "${JIRA_API_TOKEN:-}" && -n "${JIRA_EMAIL:-}" ]]; then
        local summary
        summary=$(curl -s \
            -u "${JIRA_EMAIL}:${JIRA_API_TOKEN}" \
            "${JIRA_BASE_URL}/rest/api/2/issue/${ticket_id}?fields=summary" \
            2>/dev/null | python3 -c "import sys,json; print(json.load(sys.stdin)['fields']['summary'])" 2>/dev/null || true)
        if [[ -n "$summary" ]]; then
            echo "$summary"
            return 0
        fi
    fi

    return 1
}

# ── Argument parsing ──────────────────────────────────────────

[[ $# -lt 1 ]] && usage

TICKET_ID="$1"
DESCRIPTION="${2:-}"
SESSION_NAME=""

if [[ "$DESCRIPTION" == "--fetch" ]]; then
    echo -e "${CYAN}Fetching ticket summary from Jira...${NC}"
    if SUMMARY=$(fetch_jira_summary "$TICKET_ID"); then
        SLUG=$(slugify "$SUMMARY")
        SESSION_NAME="${TICKET_ID}-${SLUG}"
        echo -e "${GREEN}✓ Found: ${SUMMARY}${NC}"
    else
        echo -e "${RED}✗ Could not fetch from Jira. Using ticket ID only.${NC}"
        echo "  Hint: install jira CLI or set JIRA_BASE_URL, JIRA_API_TOKEN, JIRA_EMAIL"
        SESSION_NAME="$TICKET_ID"
    fi
elif [[ -n "$DESCRIPTION" ]]; then
    SLUG=$(slugify "$DESCRIPTION")
    SESSION_NAME="${TICKET_ID}-${SLUG}"
else
    SESSION_NAME="$TICKET_ID"
fi

# ── Launch Claude Code ────────────────────────────────────────

echo -e ""
echo -e "${BOLD}━━━ Launching: ${GREEN}${SESSION_NAME}${NC}${BOLD} ━━━${NC}"
echo -e ""

# Check if session already exists (resume it)
if claude sessions list 2>/dev/null | grep -q "$SESSION_NAME"; then
    echo -e "${CYAN}Resuming existing session...${NC}"
    exec claude --resume "$SESSION_NAME"
else
    echo -e "${CYAN}Starting new session...${NC}"
    exec claude --name "$SESSION_NAME" -p "/implement-ticket $TICKET_ID"
fi
