# Report: Issue #19 — No attack turn counter

- **Repo:** [yongsin91/exploding_kittens](https://github.com/yongsin91/exploding_kittens)
- **Ticket:** [Issue #19](https://github.com/yongsin91/exploding_kittens/issues/19)
- **Priority:** P3 (UX)
- **PR:** [PR #41](https://github.com/yongsin91/exploding_kittens/pull/41) — MERGED
- **Date:** 2026-12-11
- **Batch:** 2 (parallel with #25)

---

## Objective

When a player is under attack, there's no visual indicator showing how many attack turns remain. Players can't see if they have 1 or 3 turns left.

## Fix Applied

Added a visual attack turn counter indicator:

- **`js/modules/10-ui-renderer.js`** — Added `renderAttackTurnCounter(state)` function that:
  - Shows "⚔️ N turns remaining" when `attackTurnsRemaining > 0`
  - Color-coded: red (3+), yellow (2), green (1)
  - Hidden (adds `hidden` class) when `attackTurnsRemaining` reaches 0
  - State-driven, works for both human and AI players

- **`styles/main.css`** — Added `.attack-turn-counter` base styles plus `--red`, `--yellow`, `--green` color variants using existing CSS variables.

- **`index.html`** — Added attack turn counter element to the game screen.

## Tests Added

**`e2e/11-attack-turn-counter.spec.js`** (new) — 7 E2E tests:
1. Hidden when attackTurnsRemaining = 0
2. Green color for 1 turn remaining
3. Yellow color for 2 turns remaining
4. Red color for 3 turns remaining
5. Red color for 5+ turns remaining
6. Disappears when returning to 0
7. Shows during AI turn

**Sabotage run:** Commented out `renderAttackTurnCounter(state)` call → 6 of 7 tests failed (the "hidden when 0" test correctly still passed). Restored → all passed.

## Verification

| Check | Result |
|-------|--------|
| `npm run lint` | 0 errors (386 pre-existing `no-console` warnings) |
| `prettier --check` (JS files) | Passes |
| `npm run test:e2e` | All 159 tests pass (152 original + 7 new, 5.2 min) |
| `npm run test:unit` | Pre-existing failure (`getDeckSummary not found`) — unrelated |
| CI | No GitHub Actions workflows configured |
| Submodule pointer | Bumped in projects-main (commit `02b2cd9`) |

## Files Changed

| File | Change |
|------|--------|
| `js/modules/10-ui-renderer.js` | Added renderAttackTurnCounter function |
| `styles/main.css` | Added .attack-turn-counter styles with color variants |
| `index.html` | Added attack turn counter element |
| `e2e/11-attack-turn-counter.spec.js` | New — 7 E2E tests |

## Notes

- Coder session exited with code 1 because it ran out of turns before completing the submodule pointer bump. Parent agent completed the pointer bump manually (commit `02b2cd9` in projects-main).
