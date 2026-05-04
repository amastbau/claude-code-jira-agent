# Bootstrap: Claude Code Jira Agent

## What you are doing

You are setting up the `claude-code-jira-agent` project — a set of custom Claude Code slash commands for autonomous Jira ticket implementation and review. You will:

1. Clone or create the project from a GitHub repo
2. If the repo doesn't exist yet, create it and push
3. Install the commands so they're available in all Claude Code sessions

## Step 1 — Check if the repo already exists

```bash
# Check if the repo exists on GitHub
gh repo view amastbau/claude-code-jira-agent 2>/dev/null
```

**If the repo exists:** Clone it and skip to Step 3.
```bash
cd ~
git clone https://github.com/amastbau/claude-code-jira-agent.git
cd claude-code-jira-agent
```

**If the repo does NOT exist:** Continue to Step 2.

## Step 2 — Create the repo and push

The full project should already be in your working directory (downloaded from Google Drive or provided inline). If not, the project structure is:

```
claude-code-jira-agent/
├── .claude/
│   └── commands/
│       ├── implement-ticket.md    # Full implementation agent
│       └── review-ticket.md       # Review-only agent
├── scripts/
│   ├── implement-ticket.sh        # Terminal launcher
│   └── review-ticket.sh           # Terminal launcher for reviews
├── install.sh                     # Installer
├── .gitignore
├── LICENSE                        # MIT
└── README.md
```

Run these commands:

```bash
cd ~/claude-code-jira-agent

# Init git
git init
git add -A
git commit -m "feat: initial project — implement-ticket and review-ticket commands

Custom Claude Code slash commands for autonomous Jira ticket implementation:
- /implement-ticket: full lifecycle from ticket to PR (9 phases, 6 review passes)
- /review-ticket: review existing implementations with plan-only mode
- Session naming, state checkpointing, Jira hierarchy traversal
- Anti-pattern scanning and dry simulation (mental execution)
- Launcher scripts with auto-session-naming from Jira"

# Create GitHub repo and push
gh repo create amastbau/claude-code-jira-agent \
    --public \
    --description "Claude Code slash commands for autonomous Jira ticket implementation and review" \
    --source . \
    --push

# Verify
gh repo view amastbau/claude-code-jira-agent --web
```

## Step 3 — Install

### Option A: Global install (recommended)

```bash
cd ~/claude-code-jira-agent
chmod +x install.sh scripts/*.sh
./install.sh
```

This copies:
- Commands → `~/.claude/commands/` (available in all Claude Code sessions)
- Launcher scripts → `~/.local/bin/`
- Shell aliases → your `.bashrc` or `.zshrc`

### Option B: Install into a specific repo

```bash
cd ~/claude-code-jira-agent
chmod +x install.sh scripts/*.sh
./install.sh --repo /path/to/your-project
```

## Step 4 — Verify installation

```bash
# Check commands are installed
ls -la ~/.claude/commands/
# Should show: implement-ticket.md, review-ticket.md

# Check scripts
ls -la ~/.local/bin/implement-ticket.sh
ls -la ~/.local/bin/review-ticket.sh

# Reload shell
source ~/.bashrc  # or ~/.zshrc

# Test the slash commands (from any repo)
claude -p "/implement-ticket --help" 2>/dev/null || echo "Commands installed — start claude to use them"
```

## Step 5 — (Optional) Configure Jira MCP

For full Jira integration, add a Jira MCP server. Edit `~/.claude/mcp.json`:

```json
{
  "mcpServers": {
    "jira": {
      "type": "sse",
      "url": "https://your-jira-mcp-server-url/sse"
    }
  }
}
```

For the `--fetch` flag on launcher scripts, set these env vars:

```bash
export JIRA_BASE_URL="https://issues.redhat.com"
export JIRA_EMAIL="amastbau@redhat.com"
export JIRA_API_TOKEN="your-api-token"
```

## Step 6 — (Optional) Add CLAUDE.md to your repos

For each repo where you'll use the agent, create `.claude/CLAUDE.md` with project-specific context. Example:

```markdown
# Project: JBenchmark OpenShift Provisioner

## Tech Stack
- Go 1.22, Ginkgo v2 test framework
- OpenShift / Kubernetes
- Terraform for cloud provisioning

## Conventions
- Error wrapping: `fmt.Errorf("context: %w", err)`
- Test files: `*_test.go` alongside source
- Linting: `make lint` (golangci-lint)
- CI: Konflux / Tekton

## Architecture
- `pkg/providers/` — cloud provider implementations
- `pkg/provisioner/` — orchestration layer
- `tests/` — e2e test suites
```

---

## Usage after installation

```bash
# From terminal
implement-ticket AIPCC-1234 "implement ibmcloud provider"
review-ticket AIPCC-1234 "ibmcloud provider"

# Inside Claude Code
/implement-ticket AIPCC-1234
/review-ticket AIPCC-1234

# Resume
claude --resume "AIPCC-1234-implement-ibmcloud-provider"
```
