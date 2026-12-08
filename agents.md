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
├── docs/                              ← ticket analysis & reports
│   └── <repo-name>/
│       └── issue-<num>-<summary>/
│           ├── analysis.md
│           ├── report.md
│           └── ... (other doc types as needed)
├── .gitmodules                        ← submodule definitions
└── exploding_kittens/                 ← git submodule (project repo)
```

### Submodule Setup (first run only)

```bash
cd ~/projects/projects-main
git submodule update --init --recursive
```

### Remotes

Both `projects-main` and all submodules use **SSH** remotes:

```
git@github.com:yongsin91/projects-main.git
git@github.com:yongsin91/exploding_kittens.git
```

If a submodule still uses HTTPS, switch it:

```bash
git -C <submodule-path> remote set-url origin git@github.com:yongsin91/<repo>.git
```

---

## Standard Ticket Workflow

Every ticket follows the same workflow regardless of priority. The only
variation is how the ticket is selected.

```
1. Select ticket  →  2. Create tmux session  →  3. Launch pi inside tmux
                                                              │
                                                              ▼
6. Commit & push  ←  5. Write docs  ←  4. Analyze & solve in pi
```

---

### Step 1 — Select a Ticket

Fetch the issue board from GitHub via the REST API:

```bash
curl -s "https://api.github.com/repos/yongsin91/<repo>/issues?state=all&per_page=100" \
  | python3 -c "
import sys, json
for i in json.load(sys.stdin):
    if 'pull_request' not in i:
        labels = [l['name'] for l in i.get('labels', [])]
        print(f'#{i[\"number\"]}: {i[\"title\"]} | {i[\"state\"]} | {labels}')
"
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
| **Lowest priority** | Highest `P#` number, then lowest issue number among open issues with that label |
| **Highest priority** | Lowest `P#` number, then lowest issue number |
| **Specific ticket** | User provides the issue number directly |

Always confirm the ticket is **open** (not closed).

#### Fetch full ticket details

```bash
curl -s "https://api.github.com/repos/yongsin91/<repo>/issues/<number>" \
  | python3 -c "import sys,json; print(json.load(sys.stdin)['body'])"
```

---

### Step 2 — Create a Tmux Session

Create a **detached tmux session** with a simplified ticket name.

#### Naming convention

```
<short-kebab-case-summary>
```

Derived from the ticket title by:
- Removing the `[P#]` priority prefix
- Removing words like "flow", "may", "conflict", "issue" when redundant
- Converting to kebab-case (lowercase, hyphens, no special chars)
- Keeping it concise (2-4 words max)

| Ticket title | Session name |
|--------------|-------------|
| `[P4] Hot-seat Nope flow may conflict with AI Nope scheduling` | `hotseat-nope-conflict` |
| `[P0] See the Future leaks card info before Nope resolution` | `seefuture-leak` |
| `[P2] No unit tests — only E2E` | `unit-tests` |

#### Command

```bash
tmux new-session -d -s "<session-name>" -c ~/projects/projects-main/<repo-name>
```

The working directory is set to the **submodule path** so `pi` operates in
the project repo directly.

---

### Step 3 — Launch Pi Inside the Tmux Session

A **new `pi` session** is started inside the tmux session to evaluate and
solve the ticket.

```bash
tmux send-keys -t "<session-name>" "pi" Enter
```

This gives the agent a dedicated coding environment scoped to the ticket's
repo. All analysis, code reading, and implementation happen inside this pi
session.

#### To attach and observe

```bash
tmux attach -t "<session-name>"
```

#### To detach

`Ctrl+b` then `d` (standard tmux detach).

---

### Step 4 — Analyze & Solve the Ticket

Inside the pi session:

1. **Read the ticket body** (fetched from GitHub API in Step 1).
2. **Read the relevant source files** cited in the ticket.
3. **Identify root cause** — trace the code flow, find where things go wrong.
4. **Propose fix options** — list 2-3 approaches with pros/cons.
5. **Recommend one fix** with justification.
6. **If implementing:** apply the fix, run tests, verify no regressions.

---

### Step 5 — Write Documentation

All documentation is saved under `projects-main` (not the submodule):

```
docs/<repo-name>/issue-<num>-<summary>/<type>.md
```

#### Folder naming convention

```
issue-<number>-<kebab-case-summary>
```

| Example | Folder |
|---------|--------|
| Issue #31, hot-seat nope conflict | `issue-31-hotseat-nope-conflict` |
| Issue #2, see future leak | `issue-2-seefuture-leak` |
| Issue #11, no unit tests | `issue-11-unit-tests` |

#### Document types

| File | Purpose |
|------|---------|
| `analysis.md` | Technical analysis: ticket description, code flow, root cause, fix options, recommendation, testing plan |
| `report.md` | Process report: objective, steps performed, key findings, artifacts, next steps |
| `fix.md` | (If implemented) Description of the actual fix applied, files changed, diff summary |
| `testing.md` | (If implemented) Test results, manual verification steps, regression notes |

#### `analysis.md` template

```markdown
# Analysis: Issue #<num> — <ticket title>

- **Repo:** [yongsin91/<repo>](https://github.com/yongsin91/<repo>)
- **Ticket:** [Issue #<num>](https://github.com/yongsin91/<repo>/issues/<num>)
- **Priority:** P<#> (<category>)
- **Labels:** <labels>
- **Status:** Open / Closed
- **Date analyzed:** YYYY-MM-DD

---

## Ticket Description
<quoted issue body>

## Code Flow
<diagram or step-by-step trace>

## Root Cause
<explanation>

## Proposed Fixes
### Option A — <name>
<code + pros/cons>
### Option B — <name>
<code + pros/cons>
### Option C — <name>
<code + pros/cons>

## Recommendation
<which option and why>

## Testing Plan
<steps to verify>

## Files Reviewed
<table of files read>
```

#### `report.md` template

```markdown
# Report: Issue #<num> — <short description>

- **Repo:** [yongsin91/<repo>](https://github.com/yongsin91/<repo>)
- **Ticket:** [Issue #<num>](https://github.com/yongsin91/<repo>/issues/<num>)
- **Priority:** P<#> (<category>)
- **Date:** YYYY-MM-DD

---

## Objective
<one-line goal>

## Steps Performed
### 1. <step>
<details>
### 2. <step>
<details>
...

## Key Findings
<table>

## Artifacts
| Path | Description |
|------|-------------|
| docs/.../analysis.md | ... |
| docs/.../report.md | ... |
| tmux session `<name>` | ... |

## Tmux Session Status
<tmux list-sessions output>

## Next Steps
<what to do if proceeding to implementation>
```

---

### Step 6 — Commit & Push

All documentation commits go to `projects-main` on `main`:

```bash
cd ~/projects/projects-main
git add docs/
git commit -m "docs: add analysis & report for <repo> issue #<num>

<one-line summary of what was investigated>

- docs/<repo>/issue-<num>-<summary>/analysis.md
- docs/<repo>/issue-<num>-<summary>/report.md"
```

If the remote has moved ahead, pull with rebase first:

```bash
git pull --rebase origin main
git push origin main
```

#### Commit message convention

```
docs: add analysis & report for <repo> issue #<num>
```

If a fix was also implemented in the submodule:

1. Commit the fix in the submodule:
   ```bash
   cd <submodule-path>
   git add .
   git commit -m "fix: <description> (fixes #<num>)"
   git push origin main
   ```

2. Bump the submodule reference in projects-main:
   ```bash
   cd ~/projects/projects-main
   git add <submodule-path>
   git commit -m "Bump <submodule> submodule — fix #<num>"
   git push origin main
   ```

3. Commit the docs in projects-main (same as above).

---

## Quick Reference — End-to-End Commands

```bash
# 1. Init submodules (first time only)
cd ~/projects/projects-main && git submodule update --init --recursive

# 2. List open issues with priorities
curl -s "https://api.github.com/repos/yongsin91/<repo>/issues?state=open&per_page=100" \
  | python3 -c "
import sys, json
for i in json.load(sys.stdin):
    if 'pull_request' not in i:
        labels = [l['name'] for l in i.get('labels', [])]
        print(f'#{i[\"number\"]}: {i[\"title\"]} | {labels}')
"

# 3. Fetch full ticket body
curl -s "https://api.github.com/repos/yongsin91/<repo>/issues/<num>" \
  | python3 -c "import sys,json; print(json.load(sys.stdin)['body'])"

# 4. Create tmux session + launch pi
tmux new-session -d -s "<summary>" -c ~/projects/projects-main/<repo>
tmux send-keys -t "<summary>" "pi" Enter

# 5. (after analysis is done) Write docs
mkdir -p docs/<repo>/issue-<num>-<summary>
# ... write analysis.md and report.md ...

# 6. Commit & push
git add docs/
git commit -m "docs: add analysis & report for <repo> issue #<num>"
git pull --rebase origin main && git push origin main
```

---

## Debugging Sessions (Existing Tickets)

When a ticket already exists and the user wants to debug/solve it, the same
workflow applies with one addition: **a dedicated tmux session with a `pi`
instance inside** is used as the working environment.

```
User: "Work on issue #8 in exploding_kittens"
  │
  ├─ Fetch issue #8 details from GitHub API
  ├─ Create tmux session: tmux new-session -d -s "nope-timeout" -c .../exploding_kittens
  ├─ Launch pi: tmux send-keys -t "nope-timeout" "pi" Enter
  ├─ Inside pi: read ticket, analyze code, implement fix, run tests
  ├─ Write docs to docs/exploding-kittens/issue-8-nope-timeout/
  └─ Commit & push to projects-main
```

The tmux session persists even after the pi session ends, so the agent can
reattach to review terminal output, test results, or continue work.

---

## Conventions Summary

| Item | Convention |
|------|-----------|
| Tmux session name | `<kebab-case-summary>` (2-4 words, no issue number) |
| Docs folder | `docs/<repo-name>/issue-<num>-<kebab-summary>/` |
| Analysis doc | `analysis.md` |
| Report doc | `report.md` |
| Fix doc (if implemented) | `fix.md` |
| Testing doc (if implemented) | `testing.md` |
| Docs commit message | `docs: add analysis & report for <repo> issue #<num>` |
| Fix commit message (submodule) | `fix: <description> (fixes #<num>)` |
| Submodule bump message | `Bump <submodule> submodule — fix #<num>` |
| Remote protocol | SSH (`git@github.com:...`) |
| Working directory for tmux | Submodule path (e.g., `~/projects/projects-main/exploding_kittens`) |
| Docs working directory | `projects-main` root (e.g., `~/projects/projects-main`) |
