# Report: Issue #22 — Action log capped at 20 entries

- **Repo:** [yongsin91/exploding_kittens](https://github.com/yongsin91/exploding_kittens)
- **Ticket:** [Issue #22](https://github.com/yongsin91/exploding_kittens/issues/22)
- **Priority:** P3 (UX)
- **PR:** [PR #43](https://github.com/yongsin91/exploding_kittens/pull/43) — OPEN (for user review)
- **Date:** 2026-12-11
- **Batch:** 3 (parallel with #20)

---

## Objective

The action log only showed the last 20 entries. Longer games lost early history. The log container needed to be taller and scrollable.

## Fix Applied

- **`js/modules/10-ui-renderer.js`** — Increased log buffer from 20 to 50 entries.
- **`styles/main.css`** — Made the log container taller with overflow scrolling. Auto-scroll to bottom still works when new entries arrive.

## Tests Added

**`e2e/12-action-log-buffer.spec.js`** (new) — 5 E2E tests:
1. Buffer retains 50+ entries
2. Log container is scrollable
3. Auto-scroll works on new entries
4. Early entries preserved after 50+ actions
5. Log container height increased

**Sabotage run:** Restored 20-entry cap → tests FAIL. Restored fix → all pass.

## Verification

| Check | Result |
|-------|--------|
| `npm run lint` | 0 errors (386 pre-existing warnings, none new) |
| `npm run format:check` (changed files) | Passes |
| `npm run test:e2e` | All 170 tests pass (152 original + 18 new from all tickets) |
| CI | No GitHub Actions workflows configured |
| Submodule pointer | Pending — coder ran out of turns; PR wrap-up done by parent via subagent |

## Files Changed

| File | Change |
|------|--------|
| `js/modules/10-ui-renderer.js` | Buffer 20→50 |
| `styles/main.css` | Taller scrollable log container |
| `e2e/12-action-log-buffer.spec.js` | New — 5 E2E tests |

## Notes

- Coder session ran out of turns before committing/pushing/PR. Parent agent delegated the mechanical wrap-up (commit, push, open PR) to a subagent.
- Coder had to create a separate git worktree because the parallel #20 session was switching branches in the shared submodule.
