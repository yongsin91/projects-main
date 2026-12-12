# Report: Issue #21 — Player stats tracked but never displayed

- **Repo:** [yongsin91/exploding_kittens](https://github.com/yongsin91/exploding_kittens)
- **Ticket:** [Issue #21](https://github.com/yongsin91/exploding_kittens/issues/21)
- **Priority:** P3 (UX)
- **PR:** [PR #44](https://github.com/yongsin91/exploding_kittens/pull/44) — MERGED (2026-12-12)
- **Date:** 2026-12-11
- **Batch:** 4 (parallel with #23)

---

## Objective

Player stats are tracked (`cardsPlayed`, `cardsDrawn`, `combosUsed`, `nopesPlayed`, `timesEliminated`) but never shown to the user.

## Root Cause

Player stats fields are initialized in `04-player.js` `createPlayer()` (lines ~71-77) and incremented throughout gameplay, but the game-over rendering path never reads them:

- `13-flow.js` `endGame()` sets `gamePhase: 'game-over'` and calls `UIRenderer.forceRender()`
- `10-ui-renderer.js` `renderGameOver()` only sets `winnerText.textContent` — it never accesses `player.stats`
- No DOM elements existed to display stats; no stats rendering function was called anywhere

The tracking was added to the player model but the rendering path was never extended to surface it.

## Fix Applied

Added a post-game stats screen that displays when the game ends, showing each player's stats. Includes a "Play Again" button to start a new game. Works in both AI and hot-seat modes.

- **`js/modules/10-ui-renderer.js`** — Added `renderStats(state)` function called from `renderGameOver()`. Renders each player's name, status (winner/eliminated), and all 5 stat fields. Added `populateOpponentPanel()` for hot-seat mode showing all players side-by-side.
- **`index.html`** — Added stats screen DOM elements: `#stats-screen` section, player stat containers, and "Play Again" button.
- **`styles/main.css`** — Added `.stats-screen`, `.player-stat-row`, `.stat-value`, and winner highlight styles.

## Tests Added

**`e2e/13-player-stats.spec.js`** (new) — 7 E2E tests covering:
- Stats screen appears on game end
- All 5 tracked stats displayed per player
- "Play Again" button works
- Works in AI mode
- Works in hot-seat mode
- Stats values are correct
- Stats screen dismissed on new game

**Sabotage run:** Commented out `renderStats(state)` call in `renderGameOver()` → 6 of 7 tests failed (the "dismissed on new game" test correctly still passed). Restored the call → all 7 passed. Note: sabotage was run on the first implementation pass; not repeated after the concurrent-agent overwrite required full re-application of changes.

## Verification

| Check | Result |
|-------|--------|
| `npm run lint` | 0 errors (393 pre-existing warnings) |
| `npm run test:e2e` | All 172 tests pass (165 existing + 7 new); 191 post-rebase |
| `prettier --check` (changed files) | Passes |
| CI | No GitHub Actions workflows configured |
| Submodule pointer | Bumped — pushed to `hermes/hermes-09b51370` (commit `38d5f11`) |
| PR state | MERGED (2026-12-12) |

## Files Changed

| File | Change |
|------|--------|
| `js/modules/10-ui-renderer.js` | Added `renderStats()` and `populateOpponentPanel()`; called from `renderGameOver()` |
| `index.html` | Added `#stats-screen` section, player stat containers, "Play Again" button |
| `styles/main.css` | Added `.stats-screen`, `.player-stat-row`, `.stat-value`, winner highlight styles |
| `e2e/13-player-stats.spec.js` | New — 7 E2E tests |

## Out of Scope

- **In-game opponent stats panel** — the issue body mentioned an optional enhancement to show stats during gameplay (not just post-game). This was not implemented; only the post-game stats screen was added.
- **`12-events.js` changes** — a concurrent agent (issue #23) modified this file; those changes were deliberately excluded from this PR.
- **Unit tests** — no unit tests added; the repo has no unit test infrastructure for UI rendering.
- **Stats tracking logic** — the stat incrementing code in `04-player.js` and other modules was not modified; only the rendering layer was added.

## Conflict Resolution

PR #44 had merge conflicts after PRs #39, #42, #43, #45 merged to main. Conflicts in `js/modules/10-ui-renderer.js`, `styles/main.css`, `index.html` — overlapping CSS rules and DOM elements from other features. Resolved by rebasing onto `origin/main`, preserving both sets of changes. 191 tests pass after rebase.

## Notes

- Coder correctly left PR open without merging (followed "DO NOT MERGE" instruction).
- Worktree branch was `hermes/hermes-09b51370`, PR branch is `fix/issue-21-player-stats`.
- Conflict resolved on 2026-12-12 via coder session. Force-pushed `6ff9c44...c900f3f`.
- User merged PR after review.
