#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────
# install.sh — Install Claude Code Jira Agent commands
#
# Usage:
#   ./install.sh              # Install globally (~/.claude/commands)
#   ./install.sh --repo       # Install into current repo (.claude/commands)
#   ./install.sh --repo /path # Install into specific repo
#   ./install.sh --uninstall  # Remove global installation
# ─────────────────────────────────────────────────────────────
set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
COMMANDS_SRC="${SCRIPT_DIR}/.claude/commands"
SCRIPTS_SRC="${SCRIPT_DIR}/scripts"

# ── Helpers ───────────────────────────────────────────────────

print_header() {
    echo -e ""
    echo -e "${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BOLD}  Claude Code Jira Agent — Installer${NC}"
    echo -e "${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e ""
}

check_claude_code() {
    if ! command -v claude &>/dev/null; then
        echo -e "${YELLOW}⚠ Claude Code CLI not found in PATH.${NC}"
        echo -e "  Install it first: ${CYAN}npm install -g @anthropic-ai/claude-code${NC}"
        echo -e "  Continuing anyway (commands will work once claude is installed)."
        echo ""
    fi
}

install_commands() {
    local dest="$1"
    local dest_commands="${dest}/commands"

    mkdir -p "$dest_commands"

    # Copy command files
    cp "${COMMANDS_SRC}/implement-ticket.md" "$dest_commands/"
    cp "${COMMANDS_SRC}/review-ticket.md" "$dest_commands/"

    echo -e "${GREEN}✓${NC} Installed commands to ${CYAN}${dest_commands}/${NC}"
    echo -e "  ├── implement-ticket.md"
    echo -e "  └── review-ticket.md"
}

install_scripts() {
    local dest="$1"

    mkdir -p "$dest"

    cp "${SCRIPTS_SRC}/implement-ticket.sh" "$dest/"
    cp "${SCRIPTS_SRC}/review-ticket.sh" "$dest/"
    chmod +x "$dest/implement-ticket.sh"
    chmod +x "$dest/review-ticket.sh"

    echo -e "${GREEN}✓${NC} Installed launcher scripts to ${CYAN}${dest}/${NC}"
    echo -e "  ├── implement-ticket.sh"
    echo -e "  └── review-ticket.sh"
}

install_global_aliases() {
    local scripts_dest="$1"
    local shell_rc=""

    # Detect shell
    if [[ -n "${ZSH_VERSION:-}" ]] || [[ "$SHELL" == *"zsh"* ]]; then
        shell_rc="$HOME/.zshrc"
    elif [[ -n "${BASH_VERSION:-}" ]] || [[ "$SHELL" == *"bash"* ]]; then
        shell_rc="$HOME/.bashrc"
    fi

    if [[ -n "$shell_rc" ]]; then
        local marker="# claude-jira-agent"
        if ! grep -q "$marker" "$shell_rc" 2>/dev/null; then
            echo "" >> "$shell_rc"
            echo "$marker" >> "$shell_rc"
            echo "alias implement-ticket='${scripts_dest}/implement-ticket.sh'" >> "$shell_rc"
            echo "alias review-ticket='${scripts_dest}/review-ticket.sh'" >> "$shell_rc"
            echo -e "${GREEN}✓${NC} Added aliases to ${CYAN}${shell_rc}${NC}"
            echo -e "  Run ${CYAN}source ${shell_rc}${NC} or restart your shell."
        else
            echo -e "${YELLOW}→${NC} Aliases already exist in ${shell_rc}"
        fi
    fi
}

print_usage_guide() {
    echo -e ""
    echo -e "${BOLD}━━━ How to Use ━━━${NC}"
    echo -e ""
    echo -e "  ${BOLD}From terminal (launcher scripts):${NC}"
    echo -e "    ${CYAN}implement-ticket PROJ-1234 \"short description\"${NC}"
    echo -e "    ${CYAN}review-ticket PROJ-1234${NC}"
    echo -e ""
    echo -e "  ${BOLD}Inside Claude Code (slash commands):${NC}"
    echo -e "    ${CYAN}/implement-ticket PROJ-1234${NC}"
    echo -e "    ${CYAN}/review-ticket PROJ-1234${NC}"
    echo -e ""
    echo -e "  ${BOLD}Resume a session:${NC}"
    echo -e "    ${CYAN}claude --resume \"PROJ-1234-implement-global-peace\"${NC}"
    echo -e ""
}

# ── Main ──────────────────────────────────────────────────────

print_header
check_claude_code

MODE="${1:-global}"

case "$MODE" in
    --repo)
        REPO_PATH="${2:-.}"
        REPO_PATH="$(cd "$REPO_PATH" && pwd)"

        if [[ ! -d "${REPO_PATH}/.git" ]]; then
            echo -e "${RED}✗ ${REPO_PATH} is not a git repository.${NC}"
            echo -e "  Use ${CYAN}./install.sh${NC} (no args) for global install."
            exit 1
        fi

        echo -e "${BOLD}Installing to repo: ${CYAN}${REPO_PATH}${NC}"
        echo -e ""

        install_commands "${REPO_PATH}/.claude"
        install_scripts "${REPO_PATH}/scripts"

        # Add .agent-state to repo's .gitignore
        GITIGNORE="${REPO_PATH}/.gitignore"
        if [[ -f "$GITIGNORE" ]]; then
            if ! grep -q ".agent-state/" "$GITIGNORE" 2>/dev/null; then
                echo "" >> "$GITIGNORE"
                echo "# Claude Code Jira Agent session state" >> "$GITIGNORE"
                echo ".agent-state/" >> "$GITIGNORE"
                echo -e "${GREEN}✓${NC} Added .agent-state/ to .gitignore"
            fi
        else
            echo "# Claude Code Jira Agent session state" > "$GITIGNORE"
            echo ".agent-state/" >> "$GITIGNORE"
            echo -e "${GREEN}✓${NC} Created .gitignore with .agent-state/"
        fi

        print_usage_guide
        ;;

    --uninstall)
        echo -e "${BOLD}Uninstalling global installation...${NC}"
        echo -e ""

        # Remove commands
        rm -f "$HOME/.claude/commands/implement-ticket.md"
        rm -f "$HOME/.claude/commands/review-ticket.md"
        echo -e "${GREEN}✓${NC} Removed commands from ~/.claude/commands/"

        # Remove scripts
        rm -f "$HOME/.local/bin/implement-ticket.sh"
        rm -f "$HOME/.local/bin/review-ticket.sh"
        echo -e "${GREEN}✓${NC} Removed scripts from ~/.local/bin/"

        # Remove aliases
        for rc_file in "$HOME/.bashrc" "$HOME/.zshrc"; do
            if [[ -f "$rc_file" ]]; then
                if grep -q "# claude-jira-agent" "$rc_file" 2>/dev/null; then
                    sed -i '/# claude-jira-agent/d' "$rc_file"
                    sed -i "/alias implement-ticket=/d" "$rc_file"
                    sed -i "/alias review-ticket=/d" "$rc_file"
                    echo -e "${GREEN}✓${NC} Removed aliases from ${rc_file}"
                fi
            fi
        done

        echo -e ""
        echo -e "${GREEN}Done.${NC} Restart your shell to complete."
        ;;

    *|global|--global)
        echo -e "${BOLD}Installing globally...${NC}"
        echo -e ""

        # Install commands to ~/.claude/commands/
        install_commands "$HOME/.claude"

        # Install scripts to ~/.local/bin/
        install_scripts "$HOME/.local/bin"

        # Add aliases
        install_global_aliases "$HOME/.local/bin"

        print_usage_guide
        echo -e "${GREEN}Installation complete.${NC}"
        ;;
esac
