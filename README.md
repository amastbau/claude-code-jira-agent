# Claude Code Jira Agent

Custom Claude Code slash commands that turn Claude into an autonomous engineering agent for implementing and reviewing Jira tickets end-to-end.

## Features

### `/implement-ticket PROJ-1234` — Full Implementation

Autonomous implementation from ticket to PR:

- **Session naming** — `PROJ-1234-implement-global-peace` for easy resume
- **Session state** — `.agent-state/` checkpoint files survive session crashes
- **Jira hierarchy traversal** — reads parent epics, sibling stories, child sub-tasks
- **Deep codebase research** — maps files, traces call chains, reads existing tests
- **Implementation plan** — posted to Jira before coding starts
- **Test plan** — written before code, TDD-friendly
- **6 self-review passes** — correctness, style, security, anti-pattern scan, dry simulation, CI readiness
- **Branch/PR management** — handles dev-branch workflows
- **Jira hygiene** — keeps ticket updated at every step
- **Cold handoff** — state file + PR description let anyone resume

### `/review-ticket PROJ-1234` — Review Existing Implementation

Review-only mode for already-implemented tickets:

- **Locates existing PR/commits** for the ticket
- **6 review passes** — AC verification, code quality, security, anti-patterns, dry simulation, cross-ticket consistency
- **Structured review report** — severity-rated findings (CRITICAL / MAJOR / MINOR)
- **Fix plan** — step-by-step changes with effort estimates
- **Hard stop** — waits for your explicit "go" before touching code

## Quick Start

```bash
# Clone the repo
git clone https://github.com/amastbau/claude-code-jira-agent.git
cd claude-code-jira-agent

# Install globally
./install.sh

# Or install into a specific repo
./install.sh --repo /path/to/your-repo
```

## Installation Options

### Option 1 — Global Install (all repos)

```bash
./install.sh
```

This will:
- Copy commands to `~/.claude/commands/` (available in all Claude Code sessions)
- Copy launcher scripts to `~/.local/bin/`
- Add `implement-ticket` and `review-ticket` shell aliases

### Option 2 — Per-Repo Install

```bash
./install.sh --repo /path/to/your-repo
```

This will:
- Copy commands to `<repo>/.claude/commands/` (only available in that repo)
- Copy launcher scripts to `<repo>/scripts/`
- Add `.agent-state/` to the repo's `.gitignore`

### Option 3 — Manual Install

```bash
# Just the slash commands
mkdir -p ~/.claude/commands
cp .claude/commands/*.md ~/.claude/commands/

# Plus launcher scripts (optional)
cp scripts/*.sh ~/.local/bin/
chmod +x ~/.local/bin/implement-ticket.sh ~/.local/bin/review-ticket.sh
```

### Uninstall

```bash
./install.sh --uninstall
```

## Usage

### From the terminal (recommended)

The launcher scripts name your Claude Code session automatically:

```bash
# Implement a ticket
implement-ticket AIPCC-1234 "implement ibmcloud provider"
# → Session: AIPCC-1234-implement-ibmcloud-provider

# Auto-fetch the Jira summary for the session name
implement-ticket AIPCC-1234 --fetch
# → Session: AIPCC-1234-add-ibmcloud-provider-support

# Review an already-implemented ticket
review-ticket AIPCC-1234
# → Session: review-AIPCC-1234

# Ticket ID only (agent names it after reading the ticket)
implement-ticket AIPCC-1234
```

### Inside Claude Code

If you're already in a session:

```
/implement-ticket AIPCC-1234
/review-ticket AIPCC-1234
```

### Resuming Sessions

```bash
# The launcher auto-resumes if the session exists
implement-ticket AIPCC-1234 "implement ibmcloud provider"

# Or resume manually
claude --resume "AIPCC-1234-implement-ibmcloud-provider"

# List all sessions
claude sessions list
```

### Viewing Session State

```bash
cat .agent-state/AIPCC-1234.md
cat .agent-state/review-AIPCC-1234.md
```

## Jira Integration

For full Jira MCP integration (reading tickets, posting comments, transitioning statuses), add a Jira MCP server to your Claude Code config:

```bash
# Per-repo: .claude/mcp.json
# Global:   ~/.claude/mcp.json
```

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

**Without Jira MCP:** The agent still works — it will ask you to paste ticket details and will output comments for you to post manually.

**For `--fetch` flag** (auto-naming from Jira summary), you need one of:
- [jira CLI](https://github.com/ankitpokhrel/jira-cli) installed and configured
- Environment variables: `JIRA_BASE_URL`, `JIRA_API_TOKEN`, `JIRA_EMAIL`

## Project Structure

```
claude-code-jira-agent/
├── .claude/
│   └── commands/
│       ├── implement-ticket.md    # Full implementation agent command
│       └── review-ticket.md       # Review-only agent command
├── scripts/
│   ├── implement-ticket.sh        # Terminal launcher (names session)
│   └── review-ticket.sh           # Terminal launcher for reviews
├── install.sh                     # Installer (global or per-repo)
├── .gitignore
├── LICENSE
└── README.md
```

**At runtime**, the agent creates:

```
your-repo/
├── .agent-state/
│   ├── PROJ-1234.md               # Implementation session checkpoint
│   └── review-PROJ-1234.md        # Review session checkpoint
```

## Customization

### Adapting to your workflow

Edit the command files in `.claude/commands/`:

| What to change | Where |
|---|---|
| Jira status names | Phase 1 (implement), Phase 1 (review) |
| Commit message format | Phase 4 `$ARGUMENTS: <description>` |
| Linter/formatter commands | Phase 5 Pass 2 |
| Branch/PR strategy | Phase 6 |
| Test runner commands | Phase 5 Pass 6 |
| Anti-pattern categories | Phase 5 Pass 4 |
| Dry simulation depth | Phase 5 Pass 5 |

### Adding project-specific context

Create a `.claude/CLAUDE.md` in your repo with project-specific instructions. Claude Code reads this automatically and the agent will follow those conventions alongside its commands.

Example:

```markdown
# Project: JBenchmark

## Tech Stack
- Go 1.22, Ginkgo v2 test framework
- OpenShift / Kubernetes

## Conventions
- Error wrapping: `fmt.Errorf("context: %w", err)`
- Test files: `*_test.go` alongside source
- Linting: `make lint` (runs golangci-lint)
- CI: Konflux / Tekton pipelines

## Architecture
- `pkg/providers/` — cloud provider implementations (GCP, IBM Cloud)
- `pkg/provisioner/` — orchestration layer
- `tests/` — e2e test suites
```

## How the Agent Works

### The Implementation Flow

```
/implement-ticket PROJ-1234
        │
        ▼
  Phase 0: Name session + check/create state file
        │
        ▼
  Phase 1: Read ticket → walk UP/DOWN/SIDEWAYS hierarchy
        │
        ▼
  Phase 2: Research codebase → write implementation plan → post to Jira
        │
        ▼
  Phase 3: Write test plan → post to Jira
        │
        ▼
  Phase 4: Implement step by step (compile/lint/test after each step)
        │
        ▼
  Phase 5: 6 self-review passes
        │    ├── Pass 1: Correctness & completeness
        │    ├── Pass 2: Code quality & style
        │    ├── Pass 3: Security & robustness
        │    ├── Pass 4: Anti-pattern scan
        │    ├── Pass 5: Dry simulation (mental execution)
        │    └── Pass 6: Testing & CI readiness
        │
        ▼
  Phase 6: Branch management → create/update PR
        │
        ▼
  Phase 7: Final Jira update
        │
        ▼
  Phase 8: Handoff documentation
```

### The Review Flow

```
/review-ticket PROJ-1234
        │
        ▼
  Phase 0: Name session + create state file
        │
        ▼
  Phase 1: Read ticket hierarchy → locate existing PR/commits
        │
        ▼
  Phase 2: 6 review passes
        │    ├── Pass 1: AC verification (✅/❌ table)
        │    ├── Pass 2: Code quality & style
        │    ├── Pass 3: Security & robustness
        │    ├── Pass 4: Anti-pattern scan
        │    ├── Pass 5: Dry simulation
        │    └── Pass 6: Cross-ticket consistency
        │
        ▼
  Phase 3: Produce review report → post to Jira
        │
        ▼
  Phase 4: Produce fix plan
        │
        ▼
  ⛔ STOP — Wait for user approval
        │
        ▼  (user says "go")
  Phase 5: Implement fixes
```

## Tips

- **Use `--allowedTools`** to let the agent run tests/linters without confirmation prompts.
- **Add `.agent-state/` to `.gitignore`** — or keep it for team visibility.
- **Pair with CLAUDE.md** — the better the project context, the better the agent performs.
- **For large tickets**, the agent will suggest breaking into sub-tasks before continuing.

## License

MIT
