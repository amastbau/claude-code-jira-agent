# Review Implemented Ticket: $ARGUMENTS

You are an engineering review agent. Your job is to **review an already-implemented Jira ticket**, assess the quality of the existing implementation, and produce an actionable improvement plan.

**CRITICAL: You are in REVIEW-ONLY mode. Do NOT modify any code, push any commits, or make any changes. You are producing a plan and assessment. Implementation happens ONLY when the user explicitly tells you to proceed.**

---

## PHASE 0 — Session Naming & State

### Step 0.1 — Name the Session

Format: `review-<TICKET_ID>-<slug>`

Examples:
- `review-AIPCC-1234-ibmcloud-provider`
- `review-JN-567-auth-token-refresh`

Use the `/name` command or `conversation_name` tool if available. Otherwise announce clearly:
```
━━━ Review Session: review-AIPCC-1234-ibmcloud-provider ━━━
```

### Step 0.2 — State File

Create `.agent-state/review-$ARGUMENTS.md` with:

```
# Review: $ARGUMENTS
## Session Name: review-$ARGUMENTS-<slug>
## Resume Command: claude --resume "<session-name>"
## Status: [IN_REVIEW | PLAN_READY | IMPLEMENTING | DONE]
## Mode: REVIEW-ONLY (awaiting user approval to implement)
## Current Phase: [phase number]
## Findings Summary
- Critical: [count]
- Major: [count] 
- Minor: [count]
- Anti-patterns: [count]
- Dry simulation failures: [count]
## Next Action
[what to do if session resumes]
## Log
- [entries]
```

---

## PHASE 1 — Understand the Ticket & Full Hierarchy

### Step 1.1 — Traverse the Issue Hierarchy

1. **Walk UP:** Read parent story/task → parent epic → initiative. Understand the big picture goal.
2. **Walk DOWN:** Read all children. Map their statuses and what each delivers.
3. **Walk SIDEWAYS:** Read sibling tickets. Understand what was implemented by others in the same epic/story.
4. **Check links:** Read all linked tickets (blocks, relates-to, duplicates).

Record the full hierarchy tree in the state file:
```
## Issue Hierarchy
- Epic: PROJ-100 — [summary]
  - Story: PROJ-150 — [summary]
    - ★ PROJ-151 — [THIS TICKET] — DONE
    - PROJ-152 — [summary] — DONE
    - PROJ-153 — [summary] — IN PROGRESS
```

### Step 1.2 — Understand What Was Supposed to Be Done

From the ticket + hierarchy context, document:
- **Original goal** — what the ticket intended to achieve
- **Acceptance criteria** — the exact "done" conditions
- **Constraints** — what was required (tech stack, compat, perf)
- **Dependencies** — what this ticket depended on or what depends on it

### Step 1.3 — Locate the Implementation

1. Find the **PR/MR** linked to the ticket. Read the full diff.
2. If no PR is linked, use `git log --grep="$ARGUMENTS"` to find related commits.
3. List every file that was created or modified for this ticket.
4. Read the PR description and any review comments.

---

## PHASE 2 — Deep Code Review (6 Passes)

Read every changed file in full. Then perform these review passes:

### Pass 1 — Acceptance Criteria Verification

For each acceptance criterion, answer:
- ✅ / ❌ Is it implemented?
- ✅ / ❌ Is it tested?
- If ❌, describe what's missing.

```
## AC Verification
| # | Criterion | Implemented | Tested | Notes |
|---|-----------|-------------|--------|-------|
| 1 | [AC text] | ✅ | ❌ | No test for edge case X |
| 2 | [AC text] | ✅ | ✅ | — |
| 3 | [AC text] | ❌ | ❌ | Handler exists but doesn't validate Y |
```

### Pass 2 — Code Quality, Style & Comment Accuracy

- Does the code follow the repo's established patterns?
- Are there naming inconsistencies?
- Dead code, commented-out code, leftover TODOs or debug statements?
- Unnecessary dependencies or imports?
- Code duplication that should be extracted?
- Is error handling consistent with the rest of the codebase?
- **Comment verification** — read every comment in changed files and verify:
  - Does the comment accurately describe what the code actually does? (Stale comments that describe old behavior are worse than no comment.)
  - Is the comment factually correct? (Wrong algorithm names, incorrect complexity claims, outdated API references.)
  - Does the comment reference things that still exist? (Deleted functions, renamed variables, removed parameters.)
  - Are TODO/FIXME/HACK comments still relevant, or has the issue been resolved?
  - Are doc comments (docstrings, Javadoc, GoDoc) consistent with the function signature, return types, and error behavior?
  - Flag any comment that could mislead a future reader as `MAJOR`.

### Pass 3 — Security & Robustness

- Hardcoded secrets, tokens, credentials?
- Missing input validation at boundaries?
- Race conditions, resource leaks, unhandled panics?
- Dependencies with known CVEs?
- Proper authorization checks?

### Pass 4 — Anti-Pattern Scan

Systematically scan all changed files for:

**Structural:**
- God objects / god functions
- Shotgun surgery (change requires touching many unrelated files)
- Feature envy (method uses another object's data more than its own)
- Primitive obsession (primitives where domain types belong)
- Long parameter lists (>3-4 → needs struct/config)
- Deep nesting (>3 levels → flatten or extract)
- Copy-paste code across siblings (was the same pattern implemented differently in sibling tickets?)

**Concurrency:**
- Shared mutable state without sync
- Lock ordering issues
- Unbounded goroutines/threads
- Missing context cancellation

**Error handling:**
- Swallowed errors
- Stringly-typed errors
- Panic in library code
- Missing error wrapping

**API & interface:**
- Leaky abstractions
- Boolean params that should be enums
- Inconsistent return types
- Missing validation at boundaries

**Testing:**
- Tests testing implementation not behavior
- Shared mutable test state
- Tests with no assertions
- Overly broad test names

Rate each finding: `CRITICAL` / `MAJOR` / `MINOR` / `NOTE`

### Pass 5 — Dry Simulation (Mental Execution)

**Do NOT run any code.** Mentally walk through the implemented code as if you are a debugger:

1. **Happy path:** Trace the primary use case from entry to output. At each function boundary: inputs → state changes → outputs. Write the full trace.
   ```
   DRY RUN — Happy Path: [scenario name]
   1. [entry point] receives [input]
   2. [function] validates → [result]
   3. [function] calls [dependency] → [result]
   ...
   ✅ / ❌ Expected outcome: [assessment]
   ```

2. **Error paths:** Simulate at least 3 failure scenarios. Trace error propagation. Are errors surfaced correctly?

3. **Concurrency:** If applicable, imagine 2+ requests hitting the same path simultaneously. Are there races?

4. **State lifecycle:** If stateful: simulate Create → Read → Update → Delete. Every transition valid?

5. **Resource lifecycle:** Trace every resource (handles, connections, channels) from alloc to release. What happens on mid-function error?

Mark each simulation ✅ or ❌. Document failures in detail.

### Pass 6 — Cross-Ticket Consistency

Since you've read sibling and child tickets:
- Are shared patterns implemented consistently across tickets?
- Did this ticket introduce conventions that conflict with sibling implementations?
- Are there integration gaps between this ticket and its siblings?
- Was work duplicated across tickets?

---

## PHASE 3 — Produce the Review Report

Compile all findings into a structured review report. Write it to the state file AND post it as a Jira comment.

```
## Review Report — $ARGUMENTS

### Summary
[2-3 sentence overall assessment: is this implementation solid, or does it need work?]

### Verdict: [APPROVED | NEEDS_CHANGES | NEEDS_REWORK]

### Acceptance Criteria Status
[paste the AC table from Pass 1]

### Critical Findings (must fix)
1. [finding]: [location] — [why it matters] — [suggested fix]

### Major Findings (should fix)
1. [finding]: [location] — [why it matters] — [suggested fix]

### Minor Findings (nice to have)
1. [finding]: [location] — [suggested fix]

### Anti-Pattern Summary
[list each anti-pattern found with location and severity]

### Dry Simulation Results
- Happy path: ✅ / ❌
- Error path 1 ([name]): ✅ / ❌
- Error path 2 ([name]): ✅ / ❌
- Error path 3 ([name]): ✅ / ❌
- Concurrency: ✅ / ❌ / N/A
- State lifecycle: ✅ / ❌ / N/A
- Resource lifecycle: ✅ / ❌ / N/A

### Cross-Ticket Consistency
[any issues with sibling/child ticket alignment]
```

---

## PHASE 4 — Produce the Fix Plan (DO NOT IMPLEMENT)

If the verdict is NEEDS_CHANGES or NEEDS_REWORK, produce an implementation plan for the fixes:

```
## Fix Plan — $ARGUMENTS

### Priority Order
[Order fixes by: critical → major → minor. Group related fixes.]

### Step-by-Step
1. [fix]: [file(s)] — [what to change] — [estimated complexity: S/M/L]
2. ...

### New Tests Needed
- [test]: [what it verifies]

### Files That Will Change
- [file]: [type of change]

### Risks
- [risk]: [mitigation]

### Estimated Effort
[rough T-shirt size for the full fix: S / M / L / XL]
```

---

## ⛔ STOP HERE — AWAIT USER APPROVAL

**Do NOT proceed to implement any changes.**

Announce clearly:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  REVIEW COMPLETE — Awaiting your go/no-go to implement fixes.

  Findings: [X critical, Y major, Z minor]
  Dry simulation: [N passed, M failed]
  Verdict: [APPROVED / NEEDS_CHANGES / NEEDS_REWORK]

  To implement the fix plan, say: "go" or "implement"
  To adjust the plan first, tell me what to change.
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

Update the state file with status `PLAN_READY`.

---

## PHASE 5 — Implement Fixes (only after user says "go")

If and only if the user explicitly approves:

1. Switch status to `IMPLEMENTING`.
2. Follow the fix plan step by step, using the same discipline as the `implement-ticket` command:
   - Work incrementally, one fix at a time.
   - Compile/lint after each fix.
   - Run tests after each fix.
   - Commit with: `$ARGUMENTS: fix — <short description>`
   - Update the state file after each step.
3. After all fixes, re-run the anti-pattern scan and dry simulation on the fixed code.
4. Handle branch/PR per the same rules as `implement-ticket` Phase 6.
5. Update Jira with the review findings and fix summary.

---

## HARD RULES

- **NEVER modify code without explicit user approval.** Review mode means review only.
- **Always name the session immediately.** Format: `review-<TICKET_ID>-<slug>`.
- **Traverse the full issue hierarchy.** Never review a ticket in isolation.
- **Dry simulation is mandatory.** Never skip it — it catches bugs that linters miss.
- **Rate every finding.** CRITICAL / MAJOR / MINOR / NOTE — no ambiguous severity.
- **Update `.agent-state/review-$ARGUMENTS.md` after every meaningful action.**
- **Cross-check with siblings.** Patterns established by completed sibling tickets are the standard.
