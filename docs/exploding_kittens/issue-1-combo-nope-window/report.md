# Issue #1 — Two/Three-of-a-Kind Combos Skip the Nope Window

## Objective

Fix the rules violation where two-of-a-kind and three-of-a-kind combos opened the target selection modal directly, bypassing the Nope window that all combos must pass through per official Exploding Kittens rules. Only five_different was correctly routed through a nope window.

## Root Cause

`handleComboSubmit` in `js/modules/12-events.js` (lines 616–641) checked `comboInfo.comboType` and for `three_of_a_kind` and `two_of_a_kind` it called `window.GameState.setState({ activeModal: 'favor-target-modal', ... })` directly — never invoking `Nope.openNopeWindow`.

`Combo.resolveCombo` returns `requiresNopeResolution: true` for all three combo types (two_of_a_kind at line 276, three_of_a_kind at line 341, five_different at line 387 of `07-combo.js`), but `handleComboSubmit` never checked this flag for the first two types. The five_different branch (lines 644–663) was the only one that correctly opened a nope window with a resolver callback.

## Fix Applied

**File:** `js/modules/12-events.js`, `handleComboSubmit` function

Both `three_of_a_kind` and `two_of_a_kind` branches now follow the same pattern as `five_different`:

1. Define a resolver callback that opens the `favor-target-modal` with the appropriate `comboStage`.
2. Call `window.Nope.openNopeWindow(...)` with `type: 'combo'`, the combo type, combo info, player ID, a description string, and the resolver.
3. Return early — the resolver only fires if the combo is not noped (even nope stack) or auto-resolves.

The downstream flow (`handleTargetSelect` → `handleThreeKindName` / `Combo.resolveCombo`) is unchanged. Target selection and card naming still happen the same way — they just occur after nope resolution succeeds instead of immediately.

## Tests Added

**File:** `e2e/09-game-actions.spec.js`

Two new tests in a `Combo Nope Window (Issue #1)` describe block:

1. **`two of a kind combo opens nope window before target modal`** — Sets up a controlled game with two tacocats, gives the AI player a nope card (to keep the window open long enough to detect), submits the combo, and asserts the nope modal specifically appears (`expect(nopeAppeared).toBe(true)`).

2. **`three of a kind combo opens nope window before target modal`** — Same pattern with three cattermelons.

Three existing tests were also updated to dismiss the nope window before checking for the target modal:
- `two of a kind combo steals a random card from target`
- `combo cards are removed from hand after combo`
- `three of a kind opens target then naming modal`

### Sabotage Run

| Step | Result |
|------|--------|
| Reverted fix (restored direct modal opening) | — |
| Ran both regression tests | **2 FAILED** — nope modal never appeared; target modal opened directly |
| Restored fix | — |
| Ran both regression tests | **2 PASSED** |

## Verification

| Gate | Command | Result |
|------|---------|--------|
| Lint | `npm run lint` | 0 errors, 386 pre-existing warnings |
| Format (changed files) | `npx prettier --check js/modules/12-events.js e2e/09-game-actions.spec.js` | All matched files pass |
| Unit tests | `npm run test:unit` | Pre-existing failure (`window.getDeckSummary is not a function`), unrelated to this change — confirmed by running on clean checkout |
| E2E tests | `npx playwright test --reporter=line` | **193 passed** (6.3m) |
| Regression tests | `npx playwright test -g "Combo Nope Window"` | **2 passed** |
| Sabotage run | Reverted fix, ran regression tests | **2 failed** (test bites) |

## Files Changed

| File | Change |
|------|--------|
| `js/modules/12-events.js` | Routed two_of_a_kind and three_of_a_kind through `Nope.openNopeWindow` with resolver callbacks (same pattern as five_different) |
| `e2e/09-game-actions.spec.js` | Updated 3 existing combo tests to dismiss nope window before target modal check; added 2 regression tests for Issue #1 |

## Out of Scope

- The pre-existing `npm run test:unit` failure (`window.getDeckSummary is not a function`) — unrelated to this fix.
- Pre-existing formatting issues in 41 other files (reported by `npm run format:check`) — not touched per efficiency guidelines.
- No changes to `07-combo.js` — `canComboBeNoped` already correctly returns `true` for all combo types.

## Notes

- The PR was opened against `main` and left open for manual review (not merged).
- No CI workflows are configured for this repository, so `gh pr checks` reports no checks.
- The submodule pointer in `projects-main` was bumped to commit `77c2f07` and pushed to `origin/main`.
- PR URL: https://github.com/yongsin91/exploding_kittens/pull/52
