# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Project Is

This repo contains two Claude Code **slash commands** (`.claude/commands/*.md`) and their companion **shell launcher scripts** (`scripts/*.sh`). There is no application code, build system, or test suite — the deliverables are markdown command definitions and bash scripts.

- `/implement-ticket PROJ-1234` — autonomous 8-phase workflow: read Jira hierarchy, research codebase, plan, implement, 6-pass self-review, PR, Jira updates, handoff docs
- `/review-ticket PROJ-1234` — review-only mode: 6-pass code review with structured findings, fix plan, hard stop before any code changes

## Installation

```bash
./install.sh              # Global: commands → ~/.claude/commands/, scripts → ~/.local/bin/
./install.sh --repo /path  # Per-repo: commands → <repo>/.claude/commands/
./install.sh --uninstall   # Remove global install
```

The installer also adds shell aliases (`implement-ticket`, `review-ticket`) and ensures `.agent-state/` is in `.gitignore`.

## Architecture

### Command files (the core product)

- `.claude/commands/implement-ticket.md` — 8-phase implementation agent prompt. Phases: session naming/state → Jira hierarchy traversal → deep research + plan → test plan → implementation → 6-pass self-review → branch/PR → Jira updates + handoff.
- `.claude/commands/review-ticket.md` — review agent prompt. Phases: session/state → Jira hierarchy → 6-pass review (AC verification, quality, security, anti-patterns, dry simulation, cross-ticket consistency) → structured report → fix plan → hard stop awaiting user approval.

Both commands use `$ARGUMENTS` as the ticket ID placeholder (Claude Code replaces this at invocation time).

### Launcher scripts

- `scripts/implement-ticket.sh` — wraps `claude --name <session>` with auto-naming from ticket ID + description or `--fetch` (pulls summary from Jira via CLI or REST API)
- `scripts/review-ticket.sh` — same pattern, prefixes session name with `review-`

Both scripts auto-resume existing sessions if found via `claude sessions list`.

### Runtime state

The commands create `.agent-state/<TICKET_ID>.md` (or `review-<TICKET_ID>.md`) as checkpoint files. These track current phase, decisions, files changed, open questions, and a log. They survive session crashes and enable cold resume.

## Key Design Decisions

- **Jira hierarchy traversal is mandatory** — both commands walk UP (parent/epic), DOWN (children), and SIDEWAYS (siblings, linked tickets) before doing any work. This prevents implementing in isolation.
- **6-pass review is a fixed protocol** — correctness, style, security, anti-patterns, dry simulation (mental execution without running code), and testing/CI readiness. The review command adds a 6th pass for cross-ticket consistency.
- **Hard stop in review mode** — `/review-ticket` never modifies code until the user explicitly says "go" or "implement".
- **State file is the source of truth** — updated after every meaningful action; assumes the session can die at any moment.

## Customization Points

When modifying the command files, key sections to adjust per-project:

| Aspect | Location in command file |
|---|---|
| Jira status names (e.g. "In Progress") | Phase 1 |
| Commit message format | Phase 4 (`$ARGUMENTS: <description>`) |
| Lint/format commands | Phase 5 Pass 2 |
| Branch/PR workflow | Phase 6 |
| Test runner commands | Phase 5 Pass 6 |
| Anti-pattern categories | Phase 5 Pass 4 |
| Dry simulation depth | Phase 5 Pass 5 |

## Jira Integration

Full integration requires a Jira MCP server configured in `~/.claude/mcp.json` (or per-repo `.claude/mcp.json`). Without it, the agent asks the user to paste ticket details and outputs comments for manual posting.

The `--fetch` flag on launcher scripts requires either `jira` CLI or env vars: `JIRA_BASE_URL`, `JIRA_API_TOKEN`, `JIRA_EMAIL`.
