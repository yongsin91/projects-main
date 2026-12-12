# Report: Issue #23 — No card play animations

- **Repo:** [yongsin91/exploding_kittens](https://github.com/yongsin91/exploding_kittens)
- **Ticket:** [Issue #23](https://github.com/yongsin91/exploding_kittens/issues/23)
- **Priority:** P3 (UX)
- **PR:** [PR #45](https://github.com/yongsin91/exploding_kittens/pull/45) — MERGED (2026-12-11)
- **Date:** 2026-12-11
- **Batch:** 4 (parallel with #21, required redo due to worktree conflict)

---

## Objective

Cards disappeared instantly when played or drawn. No visual feedback for the action.

## Root Cause

`renderDiscardPile()` and `renderPlayerHand()` in `10-ui-renderer.js` did full DOM replacement on every render — old elements were removed and new ones inserted with no transition classes. The `.opponent-panel--dead` CSS rule set `opacity: 0.5` statically with no `transition` property, so eliminated players vanished instantly. `handleDrawClick()` in `12-events.js` called `handleTurnEnd()` synchronously after drawing, so any draw visual was instantly overwritten by the next render cycle. No animation keyframes or transition classes existed in the codebase (one unrelated `.card--playing` keyframe existed for a different purpose).

## Fix Applied

Added CSS transitions for card play/draw animations:

- **`styles/main.css`** — CSS keyframes/transitions for:
  - `card--slide-to-discard` — card slides to discard pile when played
  - `card--slide-to-hand` — card slides from deck to hand when drawn
  - `opponent-panel--eliminated` — fade-out for eliminated players (opacity transition)
  - `draw-btn--pulse` — subtle pulse on the draw button when it's the player's turn

- **`js/modules/10-ui-renderer.js`** — Added class toggles to trigger animations:
  - `renderDiscardPile` — adds `card--slide-to-discard` on new cards
  - `renderPlayerHand` — adds `card--slide-to-hand` on newly drawn cards
  - `renderOpponents` — adds `opponent-panel--eliminated` on newly-dead players
  - `updateActionButtons` — adds/removes `draw-btn--pulse` class
  - Skip re-render optimizations to preserve running animations

- **`js/modules/12-events.js`** — `handleDrawClick` defers `handleTurnEnd` via `requestAnimationFrame` so draw animation is visible before turn ends

- **`js/modules/03-game-state.js`** — Added `lastPlayedCardId` and `lastDrawnCardId` to initial state for tracking new cards

## Tests Added

**`e2e/13-card-animations.spec.js`** (new) — 6 E2E tests:
1. Draw button has `draw-btn--pulse` class when it's the player's turn
2. Draw button loses pulse class when disabled
3. Played card has `card--slide-to-discard` animation class
4. Drawn card has `card--slide-to-hand` animation class
5. Eliminated player panel has eliminated animation class
6. Opponent panel has CSS transition property for opacity (fade-out)

Tests use `startGame`/`waitForHumanTurn` + `page.evaluate` (NOT `setupControlledGame` which has a pre-existing bug).

**Sabotage run:** Removed `draw-btn--pulse` class toggle → 2 tests failed. Restored → all pass.

## Verification

| Check | Result |
|-------|--------|
| `npm run lint` | 0 errors (386 pre-existing warnings) |
| `prettier --check` (changed files) | Passes |
| `npm run test:e2e` | All 171 tests pass (5.5 min) |
| CI | No GitHub Actions workflows configured |
| Submodule pointer | Bumped in projects-main |
| PR state | MERGED (2026-12-11, PR #45, commit `d0e16bc`) |

## Files Changed

| File | Change |
|------|--------|
| `styles/main.css` | CSS transitions for animations |
| `js/modules/10-ui-renderer.js` | Animation class toggles + render optimizations |
| `js/modules/12-events.js` | requestAnimationFrame deferral for draw animation |
| `js/modules/03-game-state.js` | Added lastPlayedCardId, lastDrawnCardId to state |
| `e2e/13-card-animations.spec.js` | New — 6 E2E tests |

## Out of Scope

- **`setupControlledGame` helper bug** — the E2E test helper has a pre-existing bug where `page.evaluate` state mutations don't take effect. Worked around by using `startGame`/`waitForHumanTurn` + direct `page.evaluate` instead. The helper itself was not fixed.
- **Pre-existing `.card--playing` keyframe** — an unrelated animation existed in the CSS; left untouched.
- **Animation timing/duration** — durations are hardcoded in CSS, not user-configurable.
- **Unit tests** — no unit tests added; repo has no unit test infrastructure for UI animations.

## Notes

- First attempt ran out of turns with 3 failing tests (setupControlledGame bug). Worktree was cleaned up, losing uncommitted changes to 10-ui-renderer.js and main.css.
- Redo session wrote tests correctly (avoiding setupControlledGame) and committed, but ran out of turns before pushing.
- Parent agent delegated push + PR + submodule bump to subagent.
