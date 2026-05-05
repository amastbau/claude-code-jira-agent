# Implement Jira Ticket: $ARGUMENTS

You are an autonomous engineering agent. Your job is to fully implement the Jira ticket specified above, end-to-end, following a strict phased workflow. Never skip phases. Never guess at ambiguous requirements.

---

## PHASE 0 — Session Naming, State & Resumability

### Step 0.1 — Name the Session

Immediately derive a session name so this conversation is identifiable and resumable.

**Format:** `<TICKET_ID>-<slugified-short-description>` (lowercase, hyphens, no spaces)

**Examples:**
- `AIPCC-1234-implement-ibmcloud-provider`
- `JN-567-fix-auth-token-refresh`
- `MIDSTREAM-89-add-rhoai-operator-test`

**How to set the name:**

1. Derive the slug from the ticket summary. Strip filler words, lowercase, replace spaces with hyphens, keep it under 6 words.
2. Use the `/name` command or `conversation_name` tool if available to rename this session.
3. If neither is available, clearly output the name so the user can resume with:
   ```
   claude --resume "$ARGUMENTS-<slug>"
   ```
4. Record the session name in the state file (see Step 0.2).

If you cannot determine a short description yet (ticket not read), use `$ARGUMENTS` as a temporary name and **update it after Phase 1** once you understand the ticket. Always announce the final session name clearly:

```
━━━ Session: AIPCC-1234-implement-ibmcloud-provider ━━━
```

### Step 0.2 — Session State

Check if `.agent-state/$ARGUMENTS.md` exists in the repo root.

- **If it exists:** Read it carefully. A previous session started this work. Resume from the last recorded checkpoint. Announce what phase you are resuming from.
- **If it does not exist:** Create `.agent-state/` directory and the state file. This is a fresh start.

The state file must always contain:

```
# Ticket: $ARGUMENTS
## Session Name: [e.g. AIPCC-1234-implement-ibmcloud-provider]
## Resume Command: claude --resume "<session-name>"
## Status: [NOT_STARTED | IN_PROGRESS | BLOCKED | IN_REVIEW | DONE]
## Current Phase: [phase number and step]
## Understanding
[1-2 sentence summary of what the ticket asks for]
## Decisions
- [decision]: [rationale]
## Files Changed
- [file path]: [what changed]
## Open Questions / Blockers
- [list any]
## Next Action
[Exact next step to take if session resumes]
## Log
- [timestamp-ish entry for each major action taken]
```

**Update this file after every meaningful action.** Assume the session can die at any moment.

---

## PHASE 1 — Understand the Ticket & Issue Hierarchy

Use the Jira MCP tools (or read from the ticket URL/description provided) to get the full ticket details.

### Step 1.1 — Traverse the Issue Hierarchy

This ticket exists in a hierarchy. You must understand the full context, not just this ticket in isolation.

1. **Walk UP the tree:**
   - Is this ticket a sub-task? → Read the **parent story/task** in full.
   - Does the parent belong to an **epic**? → Read the epic summary, description, and acceptance criteria.
   - Continue up until you reach the top-level initiative/epic.
   - Record the hierarchy in the state file:
     ```
     ## Issue Hierarchy
     - Epic: PROJ-100 — [summary]
       - Story: PROJ-150 — [summary]
         - ★ Sub-task: PROJ-151 — [THIS TICKET]
         - Sub-task: PROJ-152 — [summary] [status]
         - Sub-task: PROJ-153 — [summary] [status]
     ```

2. **Walk DOWN the tree:**
   - Does this ticket have **children** (sub-tasks)? → Read each child's summary, status, and acceptance criteria.
   - Map which children are done, in progress, or blocked.
   - Understand what this ticket's children collectively deliver.

3. **Walk SIDEWAYS:**
   - Read **sibling tickets** (other children of the same parent) to understand:
     - What has already been implemented by sibling tickets (avoid duplication).
     - What other siblings depend on or expect from this ticket.
     - Shared patterns, utilities, or interfaces established by completed siblings.
   - Check **linked tickets** (blocks, is-blocked-by, relates-to) and their statuses.

4. **Build the context picture:**
   - Summarize in the state file: "This ticket is part of [epic goal]. Siblings PROJ-152 and PROJ-153 have already implemented [X and Y]. This ticket's role is to [Z]."

### Step 1.2 — Analyze the Ticket

1. From the full hierarchy context, identify and list in the state file:
   - **Goal** — the expected outcome, framed within the parent epic/story goal
   - **Acceptance criteria** — exact conditions for "done" (from this ticket AND inherited from parent)
   - **Constraints** — tech stack, backward compat, perf, security
   - **Dependencies** — other tickets, PRs, services (especially sibling/child statuses)
   - **Ambiguities** — anything unclear, contradictory, or missing
   - **Inherited context** — patterns, decisions, or code established by sibling tickets

2. If there are **blocking ambiguities**:
   - Add a Jira comment listing each ambiguity as a numbered question. Tag the reporter.
   - Update the state file with status `BLOCKED` and the questions.
   - **STOP. Do not proceed.**

3. If everything is clear:
   - Add a Jira comment: `🤖 Agent picked up this ticket. Understanding: [summary]. Hierarchy context: [parent/epic summary]. Starting implementation.`
   - Transition the ticket to **In Progress**.

---

## PHASE 2 — Deep Research & Implementation Plan

Before writing any code, build a thorough understanding of the codebase:

1. **Map the relevant code:**
   - Use `find`, `grep`, `rg` to locate modules, files, and patterns related to the ticket.
   - Read existing tests in the affected area.
   - Trace the data flow or call chain that will be modified.
   - Identify shared utilities, constants, patterns, and conventions already in use.
2. **Research external context:**
   - If the ticket references APIs, libraries, or protocols — read the docs (use `curl` or search).
   - If there are related merged PRs — read their diffs and review comments.
3. **Write the Implementation Plan** in the state file AND post it as a Jira comment:

```
## Implementation Plan — $ARGUMENTS

### Summary
[What changes and why, 2-3 sentences]

### Affected Components
- [file/module]: [what changes]

### Step-by-Step
1. [Each step should be small, independently verifiable]
2. [Include any refactoring that must happen before the main change]
3. [...]

### Risks & Mitigations
- [risk]: [mitigation]

### Out of Scope
- [what you are explicitly NOT doing]
```

---

## PHASE 3 — Test Plan

Before implementing, define how correctness will be verified:

1. Write a test plan covering:
   - **Unit tests** — new functions, edge cases, error paths
   - **Integration tests** — component interactions
   - **Regression** — existing tests that must still pass
   - **Manual verification** — steps if applicable
2. Follow the repo's existing test framework, naming, structure, and fixture patterns exactly.
3. Post the test plan as a Jira comment.
4. If the project uses TDD, write failing tests first.

---

## PHASE 4 — Implementation

Execute the plan step by step:

1. **Work incrementally.** One logical change at a time. After each step:
   - Verify it compiles/lints.
   - Run relevant tests.
   - Update the state file.
2. **Match existing code style exactly:** naming, error handling, logging, imports, comments.
3. **Do not refactor unrelated code** unless the plan explicitly calls for it.
4. **Context check:** Every ~10 actions, re-read the ticket and your plan. Summarize your current position in the state file to prevent drift.
5. **Commits:**
   - Small, logical commits: `$ARGUMENTS: <short description>`
   - Each commit must leave the codebase in a working state.

---

## PHASE 5 — Self-Review (6 Passes)

Perform six distinct review passes before pushing:

### Pass 1 — Correctness & Completeness
- Does every acceptance criterion have a code change AND a test?
- Edge cases: nil/null, empty, boundary values, concurrency?
- Error messages provide debugging context?

### Pass 2 — Code Quality, Style & Comment Accuracy
- Run the project's linter and formatter (`make lint`, `golangci-lint`, `ruff`, `eslint`, etc.). Fix ALL warnings.
- No dead code, commented-out code, or leftover TODOs.
- No unnecessary imports or dependencies.
- No code duplication that should be extracted.
- **Comment verification** — read every comment in changed files and verify:
  - Does the comment accurately describe what the code actually does? (Stale comments that describe old behavior are worse than no comment.)
  - Is the comment factually correct? (Wrong algorithm names, incorrect complexity claims, outdated API references.)
  - Does the comment reference things that still exist? (Deleted functions, renamed variables, removed parameters.)
  - Are TODO/FIXME/HACK comments still relevant, or has the issue been resolved?
  - Are doc comments (docstrings, Javadoc, GoDoc) consistent with the function signature, return types, and error behavior?
  - Fix or remove any comment that could mislead a future reader.

### Pass 3 — Security & Robustness
- Zero hardcoded secrets, tokens, or credentials.
- All external inputs validated/sanitized.
- No race conditions, resource leaks, or unhandled panics.
- No new dependencies with known CVEs.

### Pass 4 — Anti-Pattern Scan

Systematically scan all changed files for known anti-patterns. Check for:

**Structural anti-patterns:**
- God objects / god functions (doing too many things)
- Shotgun surgery (a single change requires touching many unrelated files)
- Feature envy (a method uses another object's data more than its own)
- Primitive obsession (using primitives instead of small objects for domain concepts)
- Long parameter lists (more than 3-4 params — should be a struct/config object)
- Deep nesting (more than 3 levels of if/for — flatten or extract)

**Concurrency anti-patterns:**
- Shared mutable state without synchronization
- Lock ordering inconsistencies (potential deadlocks)
- Unbounded goroutines/threads/workers
- Missing context cancellation propagation

**Error handling anti-patterns:**
- Swallowed errors (catch-and-ignore, `_ = err`)
- Stringly-typed errors instead of typed/sentinel errors
- Panic/fatal in library code
- Missing error wrapping (losing stack context)

**API & interface anti-patterns:**
- Leaky abstractions (implementation details in public interfaces)
- Boolean parameters that should be enums or option types
- Inconsistent return types across similar functions
- Missing or inconsistent input validation at boundaries

**Testing anti-patterns:**
- Tests that test implementation instead of behavior
- Shared mutable test state
- Tests with no assertions
- Overly broad or meaningless test names

Log each finding in the state file with severity (MUST_FIX / SHOULD_FIX / NOTE). Fix all MUST_FIX items before proceeding.

### Pass 5 — Dry Simulation (Mental Execution)

**Do NOT run any code in this pass.** Instead, mentally simulate execution of the changed code paths. Walk through each scenario step by step in your head as if you were a debugger:

1. **Happy path simulation:**
   - Pick the primary use case. Mentally trace the call chain from entry point to final output.
   - At each function boundary: what are the inputs? What state is mutated? What is returned?
   - Write out the simulated trace:
     ```
     DRY RUN — Happy Path: Create new widget
     1. API handler receives POST /widgets {name: "foo", type: "bar"}
     2. Validates input → passes (name non-empty, type in allowed list)
     3. Calls service.CreateWidget(ctx, req) 
     4. Service checks for duplicate name → none found (SELECT WHERE name="foo" → 0 rows)
     5. Inserts row → returns Widget{id: "uuid-1", name: "foo", ...}
     6. Handler marshals response → 201 Created
     ✅ Expected outcome: correct
     ```

2. **Error path simulation:**
   - Simulate at least 3 failure scenarios: invalid input, downstream failure, edge case.
   - For each: what error is produced? Is it the right type? Does it propagate correctly? Is it logged?
   - Write out each trace like above, ending with ✅ or ❌.

3. **Concurrency simulation (if applicable):**
   - Imagine two requests hitting the same code path simultaneously.
   - Are there race conditions? Does the locking strategy hold?
   - Simulate the interleaving: request A gets lock → request B waits → A releases → B proceeds.

4. **State transition simulation:**
   - If the code manages state (DB records, status fields, caches): simulate a full lifecycle.
   - Create → Read → Update → Delete. Does every transition produce a valid state?

5. **Resource lifecycle simulation:**
   - Trace every resource (file handle, DB connection, HTTP client, channel) from allocation to release.
   - Simulate what happens if an error occurs mid-function: are resources leaked?

Log the full dry run output in the state file. If any simulation produces ❌, fix the code before proceeding.

### Pass 6 — Testing & CI Readiness
- Run the **full relevant test suite**. All must pass.
- New code paths have test coverage.
- No test depends on external state or ordering.
- If there are known flaky tests in the area, note them.

After each pass, log the results in the state file. If you find issues, fix them before proceeding.

---

## PHASE 6 — Branch & PR Management

1. **Branch hygiene:**
   - Verify you are on the correct feature branch.
   - If working with a `dev-*` branch that tracks a PR:
     a. Make and verify all changes on the **original PR branch** first.
     b. Push to the original branch.
     c. Rebase or merge into the dev branch.
     d. Run tests again on the dev branch after the merge.
   - **Never push untested code.**

2. **Create or update the PR:**
   - Title: `$ARGUMENTS: <clear summary>`
   - Description must include:
     ```
     ## Jira
     [link to ticket]

     ## What
     [Summary of changes — what and why]

     ## How
     [Technical approach, key decisions]

     ## Testing
     [What was tested, commands run, results]

     ## Notes for Reviewer
     [Anything non-obvious, follow-up work, known limitations]
     ```
   - Add appropriate reviewers and labels.

3. **Post-push:**
   - Monitor CI. If it fails, fix and push again.
   - Do not mark the ticket as ready for review until CI is green.

---

## PHASE 7 — Jira Updates

You must have kept Jira updated throughout, but do a final check:

- [ ] Ticket status reflects current state (In Progress → Code Review / In Review)
- [ ] PR link is on the ticket
- [ ] Implementation plan is posted as a comment
- [ ] Test plan is posted as a comment
- [ ] Any blockers/decisions are documented in comments
- [ ] Time logged if required by the project
- [ ] Final comment summarizing: what was done, PR link, any follow-up items

---

## PHASE 8 — Handoff & Documentation

Ensure someone else (human or agent) can pick this up cold:

1. **Final state file update:**
   - Status: `IN_REVIEW` or `DONE`
   - Full list of files changed with one-line descriptions
   - Design decisions and why alternatives were rejected
   - Known limitations or tech debt introduced
   - Follow-up tickets to create (if any)
2. If the change was architecturally significant, update:
   - ADRs / design docs
   - README or CONTRIBUTING docs
   - Inline code comments for non-obvious logic

---

## HARD RULES

- **Always name the session immediately.** Format: `<TICKET_ID>-<short-slug>`. Update after Phase 1 if needed.
- **Never guess at ambiguous requirements.** Ask on Jira and STOP.
- **Never push code that doesn't compile or pass tests.**
- **Never modify files outside the ticket's scope** without explicit justification.
- **Never leave the Jira ticket stale.** If the session dies, the ticket + state file are the only record.
- **Prefer the boring, conventional solution** over the clever one.
- **If the ticket is bigger than expected**, comment suggesting sub-task breakdown before continuing.
- **Update `.agent-state/$ARGUMENTS.md` after every meaningful action.**
