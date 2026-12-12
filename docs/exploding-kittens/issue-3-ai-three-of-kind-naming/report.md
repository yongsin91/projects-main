# Issue #3 — AI Three-of-a-Kind Naming Always Returns "defuse"

## Objective

Fix the broken for-loop in `aiNameCardForThreeOfKind` (medium AI) that unconditionally returned `priorities[0]` (`'defuse'`) on the first iteration, never actually iterating. The medium AI was therefore always predictable and suboptimal when using the Three of a Kind combo.

## Root Cause

**File:** `js/modules/09-ai.js`, function `aiNameCardForThreeOfKind`

### Broken medium logic (original)

```javascript
// Medium: Just use priority list
for (let j = 0; j < priorities.length; j++) {
    return priorities[0]; // Return highest priority
}
```

The loop body executes `return priorities[0]` unconditionally on the first iteration. Since `priorities[0]` is `'defuse'`, the function always returned `'defuse'` for medium difficulty. The loop never iterated past `j = 0`.

### Latent hard logic bug (also found)

```javascript
const totalInDeck = window.DECK_COMPOSITION[type] || 0;
```

`DECK_COMPOSITION` is an array of `{type, count}` objects, not a map keyed by type string. Indexing it with `window.DECK_COMPOSITION['defuse']` returns `undefined`, so `totalInDeck` was always `0`. The condition `inDiscard < totalInDeck` was always `false` (since `inDiscard >= 0`), so the hard loop never returned anything and fell through to the broken medium logic. **Hard AI was also always returning `'defuse'`.**

## Fix Applied

### 1. New helper: `getTotalDeckCount(type)`

Added a utility function that correctly searches the `DECK_COMPOSITION` array to find the total count for a given card type:

```javascript
function getTotalDeckCount(type) {
    for (let i = 0; i < window.DECK_COMPOSITION.length; i++) {
        if (window.DECK_COMPOSITION[i].type === type) {
            return window.DECK_COMPOSITION[i].count;
        }
    }
    return 0;
}
```

### 2. Hard AI path fixed

Now uses `getTotalDeckCount(type)` instead of the broken `window.DECK_COMPOSITION[type] || 0`. The hard AI iterates through priorities and returns the highest-priority card type that hasn't been fully depleted (fewer copies in discard than total in deck). If all priorities are depleted, it falls through to the medium fallback.

### 3. Medium AI path fixed

Replaced the broken loop with proper logic:

- Filters the priority list against the discard pile to exclude fully-depleted card types (all copies in discard → none can be in opponents' hands).
- Randomizes among the top 3 non-depleted candidates for unpredictability.
- Falls back to randomizing among all priorities if every priority type is depleted.

## Tests Added

**File:** `e2e/14-ai-three-of-kind-naming.spec.js` — 5 new E2E tests:

| # | Test Name | What It Verifies |
|---|-----------|-----------------|
| 1 | medium AI does not always return defuse | Calls function 50×, asserts >1 distinct result, not just `['defuse']` |
| 2 | medium AI avoids naming depleted card types | All 6 defuses in discard → medium never names defuse across 30 calls |
| 3 | hard AI does not always return defuse | All 6 defuses in discard → hard skips defuse |
| 4 | hard AI returns defuse when no defuses are depleted | Empty discard → hard picks defuse (highest priority, correct behavior) |
| 5 | easy AI returns a valid non-exploding-kitten card type | Sanity check for easy path |

### Sabotage Run Results

Temporarily reverted the fix (restored the original broken code) and ran the new test suite:

| Test | Sabotage (broken code) | Fixed code |
|------|----------------------|------------|
| medium AI does not always return defuse | **FAIL** | PASS |
| medium AI avoids naming depleted card types | **FAIL** | PASS |
| hard AI does not always return defuse | **FAIL** | PASS |
| hard AI returns defuse when no defuses are depleted | PASS | PASS |
| easy AI returns a valid card type | PASS | PASS |

3 of 5 tests fail with the broken code, confirming they catch the regression. The 2 that pass under sabotage are the ones that expect `'defuse'` as the correct answer in specific scenarios (easy AI random pick, hard AI with empty discard).

## Verification

| Gate | Result |
|------|--------|
| `npm run lint` | PASS — 0 errors (386 pre-existing `no-console` warnings) |
| `npx prettier --check` (changed files) | PASS — both files pass formatting |
| `npm run test:unit` | FAIL — pre-existing failure (`window.getDeckSummary is not a function`), unrelated to this change; confirmed fails on original code before any changes |
| `npm run test:e2e` | PASS — all 196 tests pass (191 existing + 5 new), ~6.4 min |
| Sabotage run | 3/5 new tests FAIL with broken code, all 5 PASS with fix |

## Files Changed

| File | Change |
|------|--------|
| `js/modules/09-ai.js` | Added `getTotalDeckCount` helper; fixed hard AI to use it; replaced broken medium for-loop with discard-pile-aware randomization among top candidates |
| `e2e/14-ai-three-of-kind-naming.spec.js` | New file — 5 regression E2E tests |

## Out of Scope

- **Pre-existing unit test failure** — `test/run-test.js:119` calls `window.getDeckSummary()` which does not exist. This failure is present on the original code before any changes and is not related to this fix. Reported, not fixed.
- **No CI workflows** — the repository has no `.github/workflows/` directory, so `gh pr checks` reports "no checks reported." This is expected.
- **Easy AI path** — already correct (random pick from non-exploding-kitten types); only a sanity test was added, no code change.

## Notes

- The hard AI path was also broken by the same root cause class (incorrect `DECK_COMPOSITION` indexing). Since the fix required a correct lookup helper, both paths were fixed together. The hard AI now properly returns the highest-priority non-depleted card type.
- The medium AI randomizes among the top 3 non-depleted priorities rather than always picking the single highest. This matches the issue's suggestion to "randomize among top priorities" and makes the medium AI less predictable than hard (which deterministically picks highest priority).
- PR: https://github.com/yongsin91/exploding_kittens/pull/47
- Submodule pointer bumped in `projects-main` (commit `e38bb08`).
