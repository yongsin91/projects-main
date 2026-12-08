# Report: Issue #31 — Investigation & Documentation

- **Repo:** [yongsin91/exploding_kittens](https://github.com/yongsin91/exploding_kittens)
- **Ticket:** [Issue #31](https://github.com/yongsin91/exploding_kittens/issues/31)
- **Priority:** P4 (lowest — code quality)
- **Date:** 2026-12-08

---

## Objective

Check the lowest priority ticket on the exploding_kittens Kanban board,
create a tmux session named after a simplified ticket name, then read and
analyze the ticket in that session.

---

## Steps Performed

### 1. Initialized the submodule
The `exploding_kittens` directory was an empty git submodule. Ran:

```bash
cd /home/ysin/projects/projects-main
git submodule update --init --recursive
```

This cloned the repo at commit `24f8481`.

### 2. Retrieved the issue board from GitHub
The repo uses GitHub Issues with priority labels instead of a classic
Projects board. Fetched all issues via the REST API:

```bash
curl -s "https://api.github.com/repos/yongsin91/exploding_kittens/issues?state=all&per_page=100"
```

### 3. Identified the lowest priority ticket

Priority label hierarchy (highest → lowest):

| Label | Issues |
|-------|--------|
| `P0-bug` | #1, #2, #3, #4 |
| `P1-logic` | #5, #6, #7, #8 |
| `P2-cleanup` | #9-#18 |
| `P3-ux` | #19-#25 |
| **`P4-quality`** | **#26, #27, #28, #29, #30, #31** |

The open P4 issues are #27, #29, and #31. Issue **#31** is the last/lowest
numbered open P4 ticket and matches the "lowest priority" criterion.

> **#31 — [P4] Hot-seat Nope flow may conflict with AI Nope scheduling**
> Labels: `P4-quality`, `quality` · Status: Open (Backlog)

### 4. Created a tmux session

```bash
tmux new-session -d -s "hotseat-nope-conflict" -c /home/ysin/projects/projects-main/exploding_kittens
```

Session name `hotseat-nope-conflict` is a simplified, kebab-cased version of
the ticket title.

### 5. Read and analyzed the ticket in the session
- Fetched the full issue body via the GitHub API.
- Read the three relevant source files:
  - `js/modules/08-nope.js` — Nope system (`playNope`, `scheduleAINopeChecks`)
  - `js/modules/11-hotseat.js` — Hot-seat controller (`handleNopeResponse`)
  - `js/modules/09-ai.js` — AI logic (`getAINopeDecision`)
- Wrote a detailed analysis covering root cause, code flow, three fix
  options (A/B/C), recommendation, and testing plan.
- Displayed the analysis inside the tmux session.

---

## Key Findings

| Aspect | Detail |
|--------|--------|
| **Root cause** | `scheduleAINopeChecks()` runs on every `playNope()` call, even in hot-seat mode where no AI players exist. When no players are eligible, it sets a 500 ms auto-close timeout that can race with HotSeat's pass-screen flow. |
| **Severity** | Low (P4). Does not break gameplay in common scenarios, but can cause premature nope-window closure in edge cases. |
| **Recommended fix** | Option C — add a data-driven guard at the top of `scheduleAINopeChecks()` that early-returns when no alive AI players exist in game state. |
| **Risk** | Minimal. The guard only skips scheduling that would have no effect anyway. No API changes, no new module dependencies. |

---

## Artifacts

| Path | Description |
|------|-------------|
| `docs/exploding-kittens/issue-31-hotseat-nope-conflict/analysis.md` | Detailed technical analysis of the ticket |
| `docs/exploding-kittens/issue-31-hotseat-nope-conflict/report.md` | This report — steps performed and findings |
| tmux session `hotseat-nope-conflict` | Live session with the analysis loaded, cwd set to the exploding_kittens repo |

---

## Tmux Session Status

```bash
tmux list-sessions
# hotseat-nope-conflict: 1 windows (created ...) — running in exploding_kittens dir
```

The session is detached and ready. To reattach:

```bash
tmux attach -t hotseat-nope-conflict
```

---

## Next Steps (if proceeding to implementation)

1. Apply Option C guard in `scheduleAINopeChecks()` (`js/modules/08-nope.js`).
2. Optionally apply the same guard in `openNopeWindow()` which also calls
   `scheduleAINopeChecks()`.
3. Run `npm run test:e2e` to verify no regressions.
4. Manually test the hot-seat nope flow per the testing plan in `analysis.md`.
5. Open a PR referencing `fixes #31`.
