# Issue #2 — See the Future leaks card info before Nope resolution

## Objective

Fix the P0 information-leak bug where `handleSeeTheFuture` opened the peek
modal immediately (setting `activeModal: 'peek-modal'`) before the nope
window opened. If the action was noped, the player had already seen the
top 3 cards — an unfair advantage.

GitHub issue: https://github.com/yongsin91/exploding_kittens/issues/2
PR: https://github.com/yongsin91/exploding_kittens/pull/51

## Root Cause

`handleSeeTheFuture` in `js/modules/06-card-effects.js` (lines 303–309)
called `setState({activeModal: 'peek-modal', modalData: {peekedCards: topCards}})`
as part of the card effect resolution. This runs **before** the nope window
opens in `12-events.js:playCard()`.

The call flow is:

1. `playCard()` calls `CardEffects.resolveCardEffect()` → `handleSeeTheFuture()`
2. `handleSeeTheFuture()` sets `activeModal: 'peek-modal'` with the peeked
   cards in `modalData` — **the leak**
3. `playCard()` calls `Nope.openNopeWindow()` which sets `activeModal: 'nope-modal'`

Both `setState` calls fire synchronously in the same call stack, so the
browser does not repaint between them. However, the game **state** is
briefly set to `'peek-modal'` with the peeked cards in `modalData`. Any
observer callback fires during this window and sees the leaked data.

The resolver in `12-events.js:181-186` correctly re-opened the peek modal
after nope resolution succeeded (using `result.peekedCards`), but the
initial opening already leaked the information.

## Fix Applied

**File: `js/modules/06-card-effects.js`**

- Removed the `setState({activeModal: 'peek-modal', modalData: {...}})` call
  from `handleSeeTheFuture`. The peek modal is now only opened in the nope
  resolver callback in `12-events.js`, which fires only after nope resolution
  succeeds (i.e., the action was not noped).
- Updated the `logAction` description from "played See the Future and peeked
  at the top N cards!" to "played See the Future!" — since peeking only
  happens after nope resolution, the original description was inaccurate
  when noped.
- The `peekedCards` data was already returned in the effect result
  (`return { success: true, effectType: 'see_the_future', peekedCards: topCards, ... }`),
  so the resolver in `12-events.js:181-186` uses it to open the peek modal.
  No changes needed in `12-events.js`.

## Tests Added

**File: `e2e/14-see-future-nope-leak.spec.js`** (new, 3 tests)

1. **peek modal is never set before nope window opens**
   - Installs a `GameState.subscribe()` observer before playing See the
     Future to record all `activeModal` transitions.
   - Verifies `'peek-modal'` never appears before `'nope-modal'` in the
     transition log.

2. **noped see the future does NOT show peek modal**
   - Gives the AI player a nope card, plays See the Future, then nopes
     the action via `page.evaluate(() => window.Nope.playNope(aiId))`.
   - Waits for nope resolution, then verifies the peek modal is not
     active in the DOM and `'peek-modal'` never appeared in the modal log.

3. **see the future still opens peek modal when NOT noped** (positive control)
   - Plays See the Future, dismisses the nope window ("Let It Happen"),
     and verifies the peek modal opens as expected.

### Sabotage run

Temporarily re-introduced the bug by re-adding the
`setState({activeModal: 'peek-modal'})` call to `handleSeeTheFuture`.

| Test | Sabotage result | Fix restored |
|------|----------------|--------------|
| peek modal is never set before nope window opens | **FAILED** — `peek-modal` appeared before `nope-modal` in modal log | **PASSED** |
| noped see the future does NOT show peek modal | **FAILED** — `peek-modal` appeared in modal log | **PASSED** |
| see the future still opens peek modal when NOT noped | **PASSED** (positive control, unaffected) | **PASSED** |

The sabotage run confirms the regression tests catch the bug.

## Verification

| Check | Status |
|-------|--------|
| `npm run lint` (0 errors, 386 pre-existing warnings) | PASS |
| `npx prettier --check` (changed files only) | PASS |
| `npm run test:unit` | Pre-existing failure (`getDeckSummary is not a function`) — unrelated to this fix |
| `npm run test:e2e` (194 tests) | 193 passed, 1 flaky (`04-nope-mechanic: game continues normally after nope resolution` — passes in isolation, pre-existing) |
| Sabotage run proves tests bite | Confirmed (2 of 3 tests fail with bug reintroduced) |
| Peek modal does NOT open in `handleSeeTheFuture` | Verified |
| Peek modal opens in resolver after nope succeeds | Verified (existing tests in `09-game-actions.spec.js` + positive control) |
| Noped See the Future shows no cards | Verified |
| PR opened with body linking #2 | PR #51 |
| CI status | No CI workflows configured for this repo |
| Submodule pointer bumped in projects-main | Committed and pushed |

## Files Changed

| File | Change | Lines |
|------|--------|-------|
| `js/modules/06-card-effects.js` | Removed peek modal `setState` from `handleSeeTheFuture`; updated log description; prettier formatting applied by pre-commit hook | +49 / -54 |
| `e2e/14-see-future-nope-leak.spec.js` | New file: 3 regression tests for Issue #2 | +179 |

## Out of Scope

- No changes to `12-events.js` — the resolver callback was already correct.
- No changes to other card effect handlers or the nope module.
- Pre-existing unit test failure (`getDeckSummary is not a function` in
  `test/run-test.js`) is unrelated to this fix.
- Pre-existing flaky E2E test (`04-nope-mechanic: game continues normally
  after nope resolution`) is unrelated — passes in isolation.

## Notes

- The pre-commit hook (lint-staged) applied prettier formatting to
  `06-card-effects.js`, which accounts for the larger diff than the
  semantic change alone. The formatting changes are trailing-whitespace
  cleanup, object-literal spacing, and function-spacing normalization
  required by the project's prettier config.
- No CI workflows are configured for the `exploding_kittens` repo
  (no `.github/workflows/` directory), so `gh pr checks` reports no
  checks.
- The fix is minimal: one `setState` call removed and one log description
  updated. The resolver in `12-events.js` already handled the correct
  path (opening the peek modal after nope resolution succeeds).
