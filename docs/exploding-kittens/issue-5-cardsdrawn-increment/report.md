# Issue #5 — cardsDrawn increment fix

## Objective

Fix the bug where `addCardToHand` incremented `player.stats.cardsDrawn` on every call, inflating the stat for non-draw card transfers (favor, combo steals, five-different discard picks). The `cardsDrawn` stat should only count actual deck draws via `TurnEngine.drawCard()`.

## Root Cause

`Player.addCardToHand()` in `js/modules/04-player.js:109` unconditionally incremented `player.stats.cardsDrawn++` every time a card was added to a player's hand. This function is a generic hand-management utility called from 7 production call sites, only one of which is an actual deck draw:

| Call site | Type | Should count? |
|-----------|------|---------------|
| `05-turn-engine.js:275` (drawCard) | Deck draw | Yes |
| `13-flow.js:119` (initial deal) | Dealing | No |
| `13-flow.js:124` (defuse deal) | Dealing | No |
| `12-events.js:431` (favor transfer) | Transfer | No |
| `07-combo.js:257` (two-of-a-kind) | Steal | No |
| `07-combo.js:320` (three-of-a-kind) | Steal | No |
| `07-combo.js:422` (five-different pick) | Discard pick | No |

Because the increment was in the shared function, all 7 call sites inflated `cardsDrawn`, making the stat meaningless.

## Fix Applied

1. **Removed** `player.stats.cardsDrawn++` from `Player.addCardToHand()` in `js/modules/04-player.js`
2. **Added** `state.players[playerId].stats.cardsDrawn++` to `TurnEngine.drawCard()` in `js/modules/05-turn-engine.js`, inside the `mutate` block that pops a card from the draw pile. This ensures the stat only increments when a card is actually drawn from the deck — including Exploding Kitten draws, since drawing an EK is still a draw.

The increment is placed inside the existing `mutate` block in `drawCard()`, right after `drawPile.pop()`, so it only fires when a card is successfully drawn (not when the pile is empty).

## Tests Added

New file: `e2e/14-cardsdrawn-increment.spec.js` (7 tests)

| # | Test | Description |
|---|------|-------------|
| 1 | initial deal does not increment cardsDrawn | After game start (4 cards + 1 defuse dealt), cardsDrawn is 0 for all players |
| 2 | TurnEngine.drawCard increments cardsDrawn by 1 | Direct drawCard call increases stat by exactly 1 |
| 3 | addCardToHand does NOT increment cardsDrawn | Direct addCardToHand call does not change stat |
| 4 | favor transfer does NOT increment cardsDrawn | Simulated favor transfer (remove from target, add to requester) leaves stat unchanged |
| 5 | two-of-a-kind combo steal does NOT increment cardsDrawn | Simulated combo steal transfer leaves stat unchanged |
| 6 | five-different discard pick does NOT increment cardsDrawn | Simulated discard pick transfer leaves stat unchanged |
| 7 | drawing multiple cards increments cardsDrawn correctly | Drawing 3 cards increases stat by exactly 3 |

Also updated: `e2e/13-player-stats.spec.js` — the "opponent panels show brief stats summary" test previously expected `cardsDrawn=5` at game start (the buggy behavior). Updated to expect `cardsDrawn=0` since initial dealing is not a draw.

### Sabotage Run

Reverted the fix (restored `cardsDrawn++` in `addCardToHand`, removed it from `drawCard`, reverted the player-stats test) and ran the test suite:

```
5 failed
  - initial deal does not increment cardsDrawn
  - addCardToHand does NOT increment cardsDrawn
  - favor transfer does NOT increment cardsDrawn for requester
  - two-of-a-kind combo steal does NOT increment cardsDrawn
  - five-different discard pick does NOT increment cardsDrawn
9 passed
```

The 2 new drawCard tests (#2 and #7) still pass under sabotage because the old code also incremented via `addCardToHand` inside `drawCard`. The 5 transfer/deal tests fail, confirming they bite the bug. The reverted player-stats test passes under sabotage (old behavior: cardsDrawn=5 at start).

After restoring the fix, all 198 tests pass.

## Verification

| Gate | Result |
|------|--------|
| `npm run lint` | 0 errors, 389 pre-existing warnings (all `no-console`) |
| `npx prettier --check` (changed files) | All pass |
| `npm run test:unit` | Pre-existing failure (`getDeckSummary` not a function) — unrelated to this fix, fails on clean main |
| `npm run test:e2e` | 198 passed (152 original + 7 new + 39 other) |
| Sabotage run | 5 of 7 new tests fail without fix |

## Files Changed

| File | Change |
|------|--------|
| `js/modules/04-player.js` | Removed `player.stats.cardsDrawn++` from `addCardToHand` (line 109) |
| `js/modules/05-turn-engine.js` | Added `state.players[playerId].stats.cardsDrawn++` to `drawCard` mutate block (line 213) |
| `e2e/13-player-stats.spec.js` | Updated opponent stats test: expects cardsDrawn=0 at game start instead of 5 |
| `e2e/14-cardsdrawn-increment.spec.js` | New file: 7 regression tests for cardsDrawn behavior |

## Out of Scope

- The pre-existing unit test failure (`window.getDeckSummary is not a function` in `test/run-test.js:119`) is unrelated to this fix and was not addressed.
- No changes to the stat display UI (`10-ui-renderer.js`) — it already reads `stats.cardsDrawn` correctly.
- EK draws now count toward `cardsDrawn` (previously they did not, since `addCardToHand` was only called for non-EK cards). This is a deliberate improvement: drawing an Exploding Kitten is still a draw.

## Notes

- PR: https://github.com/yongsin91/exploding_kittens/pull/48
- No CI checks are configured for this repository (`statusCheckRollup` is empty).
- Submodule pointer bumped in `projects-main` (commit `e12f0d8`).
