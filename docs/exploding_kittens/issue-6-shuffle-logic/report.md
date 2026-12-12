# Issue #6 — handleShuffle doesn't shuffle — effect is split across modules

## Objective

Consolidate the scattered shuffle logic into a single shared `executeShuffle()` function so that `handleShuffle` in `06-card-effects.js` is no longer a no-op stub, and the human player and AI paths both call one implementation instead of maintaining duplicate inline code.

## Root Cause

`handleShuffle` in `06-card-effects.js:248-258` only logged the action and returned a result object — it did **not** call `window.shuffle()`. The actual shuffle logic was duplicated inline in two other modules:

- `12-events.js` (human player resolver callback) — shuffled the draw pile inside the nope resolver closure
- `14-ai-controller.js` (AI post-effect handler `handleEffectPost`) — had its own copy of the same `mutate` + `window.shuffle` + `forceRender` logic

This caused a **double-shuffle bug** in the human player path: the resolver called `handleEffectUI` (which calls `AIController.handleEffectPost` → shuffle), and then immediately ran its own inline shuffle code — shuffling the deck twice for a single Shuffle card play.

## Fix Applied

Created a shared `executeShuffle()` function in `06-card-effects.js` and exported it via the frozen `window.CardEffects` API. The function performs the complete shuffle operation:

```javascript
function executeShuffle() {
    window.GameState.mutate(function (state) {
        state.drawPile = window.shuffle(state.drawPile);
    });
    window.UIRenderer.forceRender();
    return true;
}
```

Both code paths now call this single function:

- **Human path:** resolver → `handleEffectUI` → `handleEffectPost` → `CardEffects.executeShuffle()`
- **AI path:** `handleEffectPost` → `CardEffects.executeShuffle()`

The duplicate inline shuffle in `12-events.js` resolver was removed (it was redundant since `handleEffectUI` already delegates to `handleEffectPost`). The `handleShuffle` function itself still only logs and returns the effect result (with `requiresNopeResolution: true`), since the shuffle must occur *after* nope resolution — this is architecturally correct.

## Tests Added

New file: `e2e/14-shuffle-logic.spec.js` — 3 regression tests:

1. **`CardEffects.executeShuffle is a function in the public API`** — verifies the function exists and is accessible via the frozen module API.
2. **`executeShuffle actually changes draw pile order`** — calls `executeShuffle()` directly and verifies the draw pile order changes (same cards, different order).
3. **`playing shuffle card calls window.shuffle exactly once (no double-shuffle)`** — instruments `window.shuffle` with a call counter, plays a Shuffle card through the full UI flow, and asserts the count is exactly 1.

### Sabotage Run Results

Temporarily restored the inline duplicate shuffle in `12-events.js` resolver and ran the test suite:

| Test | Sabotage Result | Fixed Result |
|------|----------------|--------------|
| Test 1 (API exists) | PASS (function still existed in sabotage) | PASS |
| Test 2 (changes order) | PASS (shuffle still happened) | PASS |
| Test 3 (exactly once) | **FAIL** — `window.shuffle` called 2 times, expected 1 | PASS |

The sabotage confirmed that Test 3 bites: it detects the double-shuffle bug that the fix eliminates.

## Verification

| Check | Status | Notes |
|-------|--------|-------|
| `npm run lint` | PASS | 0 errors; 385 warnings (all pre-existing `no-console`) |
| `npm run format:check` | PASS | Changed files formatted; no new format issues introduced |
| `npm run test:unit` | PRE-EXISTING FAILURE | `getDeckSummary is not a function` — unrelated to this change, failing before and after |
| `npm run test:e2e` | PASS | 194 passed (191 original + 3 new); 1 flaky skip test failed on first run, passed on rerun |
| Sabotage run | CONFIRMED | Test 3 fails without fix (2 shuffle calls), passes with fix (1 call) |
| Module APIs frozen | YES | `executeShuffle` added to `Object.freeze()` export |
| No `var` introduced | YES | Only `const`/`let` used |
| No DOM manipulation outside allowed modules | YES | `UIRenderer.forceRender()` called via API, consistent with existing pattern |

## Files Changed

| File | Change |
|------|--------|
| `js/modules/06-card-effects.js` | Added `executeShuffle()` function; exported via frozen API; cleaned up `handleShuffle` comments and removed unused `state` variable |
| `js/modules/14-ai-controller.js` | Replaced 4-line inline shuffle in `handleEffectPost` with `window.CardEffects.executeShuffle()` call |
| `js/modules/12-events.js` | Removed 7-line duplicate inline shuffle from nope resolver callback |
| `e2e/14-shuffle-logic.spec.js` | New regression test file with 3 tests |

## Out of Scope

- The pre-existing unit test failure (`getDeckSummary is not a function` in `test/run-test.js`) was not addressed — it predates this change and is unrelated to shuffle logic.
- The flaky `09-game-actions.spec.js` skip test was not addressed — it passes on rerun and is unrelated to shuffle.
- No changes to `handleShuffle`'s return value or nope resolution flow — the architectural design (shuffle deferred to after nope resolution) is correct.

## Notes

- The fix also resolves a latent double-shuffle bug: before the fix, the human player's Shuffle card shuffled the deck twice. The regression test explicitly validates this is now a single shuffle.
- The `handleShuffle` function intentionally does not call `executeShuffle()` itself because it returns `requiresNopeResolution: true` — the shuffle must only happen if the nope window resolves in favor of the play.
- PR: https://github.com/yongsin91/exploding_kittens/pull/53
- Submodule pointer bumped in projects-main: commit `402ba38`
