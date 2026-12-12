# Issue #4 — Hard AI DECK_COMPOSITION Lookup Is Broken

## Objective

Fix the broken `DECK_COMPOSITION` lookup in the Hard AI's three-of-a-kind
naming logic (`js/modules/09-ai.js`). The code treated the array like an
object keyed by type, always returning `undefined` and making card-counting
impossible. Add regression tests proving the fix and open a PR.

## Root Cause

`DECK_COMPOSITION` is defined in `js/modules/01-constants.js` as an array
of `{type, count}` objects:

```javascript
const DECK_COMPOSITION = [
    { type: 'exploding_kitten', count: 4 },
    { type: 'defuse', count: 6 },
    { type: 'nope', count: 5 },
    ...
];
```

In `aiNameCardForThreeOfKind()` (`js/modules/09-ai.js:576`), the Hard AI
looked up the total count for a card type like this:

```javascript
const totalInDeck = window.DECK_COMPOSITION[type] || 0;  // Always 0
```

Since `DECK_COMPOSITION` is an array, `DECK_COMPOSITION['defuse']` returns
`undefined` (arrays don't have string-keyed properties for their elements).
With `totalInDeck` always 0, the depletion check
`inDiscard < totalInDeck` (i.e. `x < 0`) was always false for every card
type. The Hard AI could never find a non-depleted type and fell through to
the Medium path, which unconditionally returns `'defuse'` — defeating the
entire purpose of the Hard AI's card-counting logic.

## Fix Applied

**File:** `js/modules/09-ai.js`, line 576

```javascript
// Before (broken):
const totalInDeck = window.DECK_COMPOSITION[type] || 0;

// After (fixed):
const totalInDeck = (window.DECK_COMPOSITION.find(i => i.type === type) || {}).count || 0;
```

The `.find()` approach correctly locates the `{type, count}` entry in the
array by matching the `type` field, then extracts the `count`. If no match
is found (shouldn't happen for valid types), it safely defaults to 0.

## Tests Added

**File:** `e2e/14-deck-composition-lookup.spec.js` (4 tests)

| # | Test | Purpose |
|---|------|---------|
| 1 | Hard AI names defuse when discard pile is empty (not depleted) | Positive: correct lookup returns defuse (count 6, 0 in discard) |
| 2 | Hard AI skips depleted defuse and names next available priority | Depletion: 6 defuses in discard → skips defuse, names attack |
| 3 | Hard AI skips multiple depleted types and names next available | Multi-depletion: defuse + attack depleted → names skip |
| 4 | DECK_COMPOSITION is an array of {type, count} objects, not keyed by type | Data structure: verifies array shape, broken lookup returns undefined, .find() returns 6 |

### Sabotage Run Results

Temporarily reverted the fix (restored `window.DECK_COMPOSITION[type] || 0`)
and ran the 4 new tests:

| Test | Result (sabotaged) | Result (fixed) |
|------|--------------------|-----------------|
| 1 — names defuse (empty discard) | PASS (both paths return defuse) | PASS |
| 2 — skips depleted defuse | **FAIL** — expected 'attack', got 'defuse' (medium fallback) | PASS |
| 3 — skips multiple depleted | **FAIL** — expected 'skip', got 'defuse' (medium fallback) | PASS |
| 4 — data structure test | PASS (tests data, not lookup logic) | PASS |

Tests 2 and 3 bite — they fail without the fix and pass with it, confirming
the regression test correctly guards against this bug.

## Verification

| Gate | Result | Notes |
|------|--------|-------|
| `npm run lint` | PASS | 0 errors, 386 pre-existing warnings |
| `npm run format:check` | PRE-EXISTING FAIL | 42 files failing before and after this change |
| `npm run test:unit` | PRE-EXISTING FAIL | `window.getDeckSummary is not a function` — fails on clean tree too |
| `npm run test:e2e` | PASS | 195 passed (all tests including 4 new) |
| `gh pr checks` | No CI configured | No checks reported on the branch |

## Files Changed

| File | Change | Lines |
|------|--------|-------|
| `js/modules/09-ai.js` | Fixed DECK_COMPOSITION lookup in `aiNameCardForThreeOfKind()` | 1 line changed |
| `e2e/14-deck-composition-lookup.spec.js` | New regression test file | 118 lines added |

## Out of Scope

**Pre-existing type-name mismatch:** The priorities list in
`aiNameCardForThreeOfKind()` uses `'see_future'` but `DECK_COMPOSITION`
uses `'see_the_future'`. This means even with the `.find()` fix, the Hard
AI cannot correctly count `see_the_future` cards — the `.find()` returns
undefined, defaulting `totalInDeck` to 0, so `see_future` is always treated
as depleted. This is a separate bug that should be filed as its own issue.
The regression tests account for this by using types that match between
the priorities list and DECK_COMPOSITION.

**Pre-existing format/lint warnings:** 42 files fail `format:check` and
386 lint warnings exist in the codebase. These are pre-existing and
unrelated to this change.

**Pre-existing unit test failure:** `npm run test:unit` fails with
`window.getDeckSummary is not a function` on the clean tree. Unrelated
to this change.

## Notes

- PR: https://github.com/yongsin91/exploding_kittens/pull/49
- Branch: `fix/issue-4-deck-composition-lookup`
- Commit: `ea229d7`
- Submodule pointer bumped in `yongsin91/projects-main` (commit `e2009a1`)
- PR left OPEN for manual review — not merged.
