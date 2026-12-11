# Report: Issue #29 — drawCard return shape inconsistent

- **Repo:** [yongsin91/exploding_kittens](https://github.com/yongsin91/exploding_kittens)
- **Ticket:** [Issue #29](https://github.com/yongsin91/exploding_kittens/issues/29)
- **Priority:** P4 (code quality)
- **PR:** [PR #39](https://github.com/yongsin91/exploding_kittens/pull/39) — OPEN (for user review)
- **Date:** 2026-12-11
- **Batch:** 1 (parallel with #24)

---

## Objective

`TurnEngine.drawCard()` returned inconsistent shapes:
- Success: `{ success: true, card: drawnCard }` (no `error` field)
- Error (caught): `{ success: false, error: error.message, card: null }`
- Player not found: returned `null` directly
- Empty draw pile: returned `null` directly

Some callers checked `result.success`, others checked `result.card` — and null returns could crash callers.

## Fix Applied

Normalized all `drawCard()` return paths to `{ success: boolean, card: Object|null, error: string|null }`:

- **Player not found:** `null` → `{ success: false, card: null, error: '...' }`
- **Empty draw pile:** `null` → `{ success: false, card: null, error: '...' }`
- **Success:** Added `error: null` field
- **Caught error:** Reordered keys for consistency (already had all 3 fields)
- Removed dead variable `isExplodingKitten`
- Updated JSDoc return type

### Callers verified (already correct, now safe)
- `js/modules/12-events.js` (`handleDrawClick`) — already checked `result.success`, no longer crashes on null return
- `js/modules/14-ai-controller.js` (`executeAIDraw`) — already checked `result.success` and `result.card`, no longer crashes on null return

## Tests Added

**`e2e/11-drawcard-return-shape.spec.js`** (new) — 5 regression tests:
1. Successful draw shape
2. Empty deck failure shape
3. Invalid playerId failure shape
4. Nonexistent player failure shape
5. Null/undefined prevention across multiple failure paths

**Sabotage run:** All 5 tests FAIL with old buggy code (returns `null`), PASS with the fix.

Also updated:
- `test/run-test-task4.js` — Test 5.8 now checks `result.success` and accesses `result.card`
- `test/run-test-task12.js` — Tightened assertion from `result.success !== false` to `result.success === true`

## Verification

| Check | Result |
|-------|--------|
| `npm run lint` | 0 errors (385 pre-existing `no-console` warnings) |
| `npm run test:unit` | Pre-existing failure (`getDeckSummary not found`) — unrelated |
| `npm run test:e2e` | All 157 tests pass (152 original + 5 new, 5.6 min) |
| CI | No GitHub Actions workflows configured |
| Submodule pointer | Bumped in projects-main (commit `60898d0`) |

## Files Changed

| File | Change |
|------|--------|
| `js/modules/05-turn-engine.js` | Normalized all drawCard return paths, removed dead variable, updated JSDoc |
| `test/run-test-task4.js` | Updated Test 5.8 assertion |
| `test/run-test-task12.js` | Tightened assertion |
| `e2e/11-drawcard-return-shape.spec.js` | New — 5 regression tests |
