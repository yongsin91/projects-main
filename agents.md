# Agents Guide — projects-main

> Quick-start for AI coding agents working across the projects-main meta-repo.
> Read this first before starting any ticket-driven work.

---

## Repository Overview

`projects-main` is a **meta-repo** that tracks multiple project submodules.
Documentation for ticket work lives here, not in the submodules.

```
projects-main/
├── agents.md                          ← this file (workflow guide)
├── scripts/                           ← workflow shell scripts
├── docs/                              ← ticket analysis & reports
│   └── <repo-name>/
│       └── issue-<num>-<summary>/
│           └── report.md
├── .gitmodules                        ← submodule definitions
└── exploding_kittens/                 ← git submodule (project repo)
```

### Submodule Setup (first run only)

```bash
cd ~/projects/projects-main
git submodule update --init --recursive
```

### Remotes

All repos use **SSH** remotes (`git@github.com:yongsin91/<repo>.git`). Switch a submodule from HTTPS:

```bash
git -C <submodule-path> remote set-url origin git@github.com:yongsin91/<repo>.git
```

---

## Standard Ticket Workflow

```
1. Select ticket  →  2. Create tmux session  →  3. Launch pi inside tmux
                                                              │
                                                              ▼
6. Commit & push  ←  5. Write report.md  ←  4. Analyze & solve in pi
```

---

### Step 1 — Select a Ticket

```bash
# List all open issues, sorted by priority (P0 first) then number
scripts/ticket-list.sh <repo>

# Fetch full issue body and comments
scripts/ticket-view.sh <repo> <issue-num>
```

#### Priority labels (highest → lowest)

| Label | Category |
|-------|----------|
| `P0-bug` | Critical bugs |
| `P1-logic` | Logic / architecture bugs |
| `P2-cleanup` | Dead code, architecture cleanup |
| `P3-ux` | UX improvements |
| `P4-quality` | Code quality, linting, style |

#### Selection modes

| Mode | How to pick |
|------|-------------|
| **Lowest priority** | Highest `P#` number, then lowest issue number |
| **Highest priority** | Lowest `P#` number, then lowest issue number |
| **Specific ticket** | User provides the issue number directly |

Always confirm the ticket is **open** (not closed).

---

### Steps 2 & 3 — Create Tmux Session & Launch Pi

```bash
tmux new-session -d -s "<kebab-case-summary>" -c ~/projects/projects-main/<repo>
tmux send-keys -t "<session-name>" "pi" Enter
```

Session name: 2-4 word kebab-case summary of the ticket title (strip `[P#]`, drop redundant words).
Attach with `tmux attach -t <name>`; detach with `Ctrl+b d`.

---

### Step 4 — Analyze & Solve the Ticket

Inside the pi session:

1. **Read the ticket body** (fetched via `ticket-view.sh` in Step 1).
2. **Read the relevant source files** cited in the ticket.
3. **Identify root cause** — trace the code flow, find where things go wrong.
4. **Propose fix options** — list 2-3 approaches with pros/cons.
5. **Recommend one fix** with justification.
6. **If implementing:** apply the fix, run tests, verify no regressions.

---

### Step 5 — Write report.md

**The coding agent that did the work writes the report — not the
orchestrator.** The agent has fresh context: exact diffs, test counts,
reasoning for design choices.

```bash
# Creates docs/<repo>/issue-<num>-<summary>/report.md with header pre-filled
scripts/ticket-report.sh <repo> <issue-num> <kebab-summary>
```

Then fill in the body sections:

- **Objective** — one-line goal from the ticket.
- **Root Cause** — what was wrong and why, with code-flow trace.
- **Fix Applied** — what changed and why; reference specific functions/paths.
- **Tests Added** — new test files, test counts, sabotage-run results.
- **Verification** — table: lint, unit, E2E, CI, submodule pointer status.
- **Files Changed** — table: file path + one-line description.
- **Out of Scope** — what was deliberately not changed and why (mandatory).
- **Notes** — anything noteworthy: turn-limit issues, conflicts, etc.

Update the **PR** field (status + date) once the orchestrator confirms merge.

#### Key rules

- Write the report **before** commit & push — it captures the work-in-progress state.
- Be specific — exact file paths, function names, test counts, commit hashes.
- Out of Scope is **mandatory** — explicitly state what was not changed.

---

### Step 6 — Commit & Push

```bash
# Run from the submodule worktree after changes are committed on a fix branch
scripts/ticket-finish.sh <repo> <issue-num> <kebab-summary> <pr-num>
```

This pushes the submodule branch, bumps the pointer in projects-main,
commits docs, and pushes main — all in one step. Handles already-committed
cases gracefully (skips if nothing to commit).

Commit message conventions:
- Submodule fix: `fix: <description> (fixes #<num>)`
- Submodule bump: `Bump <repo> submodule — fix #<num>`
- Docs: `docs: add report for <repo> issue #<num>`
