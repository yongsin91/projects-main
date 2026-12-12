# Report: Issue #22 — Action log capped at 20 entries

- **Repo:** [yongsin91/exploding_kittens](https://github.com/yongsin91/exploding_kittens)
- **Ticket:** [Issue #22](https://github.com/yongsin91/exploding_kittens/issues/22)
- **Priority:** P3 (UX)
- **PR:** [PR #43](https://github.com/yongsin91/exploding_kittens/pull/43) — MERGED (2026-12-11)
- **Date:** 2026-12-11
- **Batch:** 3 (parallel with #20)

---

## Objective

The action log only showed the last 20 entries. Longer games lost early history. The log container needed to be taller and scrollable.

## Root Cause

`renderActionLog(state)` in `10-ui-renderer.js` (line ~450) applied `log.slice(-20)` to `state.actionLog` — only the last 20 entries were rendered. The `actionLog` array itself in `03-game-state.js` was uncapped, so history was retained in state but never displayed. The CSS `.action-log` container had `overflow-y: auto` but was only 300px tall (150px on mobile), making scrolling impractical for the limited visible entries.

## Fix Applied

- **`js/modules/10-ui-renderer.js`** — Changed `renderActionLog()` from `log.slice(-20)` to `log.slice(-50)` (line ~450). Updated comment to reflect new buffer size.
- **`styles/main.css`** — Increased `.action-log` height from 300px to 400px desktop, 150px to 250px mobile. `overflow-y: auto` and auto-scroll (`scrollTop = scrollHeight`) left unchanged (already correct).

## Tests Added

**`e2e/12-action-log-buffer.spec.js`** (new) — 5 E2E tests:
1. Buffer retains more than 20 entries after 30+ actions
2. Displays up to 50 most recent entries
3. Log container is scrollable
4. Auto-scroll works on new entries
5. User can scroll up to see older entries

**Sabotage run:** Reverted `slice(-50)` back to `slice(-20)` → tests 1 and 2 FAILED (got 20 entries vs expected ≥30/≥50). Tests 3-5 still passed (they test scroll behavior, independent of buffer size). Fix restored → all 5 passed.

## Verification

| Check | Result |
|-------|--------|
| `npm run lint` | 0 errors (386 pre-existing warnings, none new) |
| `npm run format:check` (changed files) | Passes |
| `npm run test:e2e` | All 170 tests pass (5.5 min) |
| CI | No GitHub Actions workflows configured |
| Submodule pointer | Bumped via batch commit `df459a0` (all P3+P4 PRs merged) |

## Files Changed

| File | Change |
|------|--------|
| `js/modules/10-ui-renderer.js` | `renderActionLog()` buffer 20→50, comment updated |
| `styles/main.css` | `.action-log` height 300→400px desktop, 150→250px mobile |
| `e2e/12-action-log-buffer.spec.js` | New — 5 E2E tests |

## Out of Scope

- **`actionLog` array cap in game-state** — the array in `03-game-state.js` was not capped; it grows with game length. Only the render-side slice was changed.
- **Virtualization/pagination** — not implemented; 50 entries with CSS scroll is sufficient for this game's session length.
- **Auto-scroll logic** — the existing `scrollTop = scrollHeight` behavior was not modified.
- **Pre-existing lint warnings** — 386 `no-console` warnings and 46 prettier failures were not addressed.

## Notes

- Coder session ran out of turns before committing/pushing/PR. Parent agent delegated the mechanical wrap-up (commit, push, open PR) to a subagent.
- Coder had to create a separate git worktree because the parallel #20 session was switching branches in the shared submodule.
