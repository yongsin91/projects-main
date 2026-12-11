# Report: Issue #21 — Player stats tracked but never displayed

- **Repo:** [yongsin91/exploding_kittens](https://github.com/yongsin91/exploding_kittens)
- **Ticket:** [Issue #21](https://github.com/yongsin91/exploding_kittens/issues/21)
- **Priority:** P3 (UX)
- **PR:** [PR #44](https://github.com/yongsin91/exploding_kittens/pull/44) — OPEN (for user review)
- **Date:** 2026-12-11
- **Batch:** 4 (parallel with #23)

---

## Objective

Player stats are tracked (`cardsPlayed`, `cardsDrawn`, `combosUsed`, `nopesPlayed`, `timesEliminated`) but never shown to the user.

## Fix Applied

Added a post-game stats screen that displays when the game ends, showing each player's stats. Includes a "Play Again" button to start a new game. Works in both AI and hot-seat modes.

## Tests Added

7 new E2E tests covering:
- Stats screen appears on game end
- All 5 tracked stats displayed per player
- "Play Again" button works
- Works in AI mode
- Works in hot-seat mode
- Stats values are correct
- Stats screen dismissed on new game

**Sabotage run:** Tests fail without the fix.

## Verification

| Check | Result |
|-------|--------|
| `npm run lint` | 0 errors |
| `npm run test:e2e` | All 172 tests pass (165 existing + 7 new) |
| CI | No GitHub Actions workflows configured |
| Submodule pointer | Pending — PR still open for user review |
| PR state | OPEN — left for manual review (not merged) |

## Notes

- Coder correctly left PR open without merging (followed "DO NOT MERGE" instruction).
- Worktree branch was `hermes/hermes-09b51370`, PR branch is `fix/issue-21-player-stats`.
