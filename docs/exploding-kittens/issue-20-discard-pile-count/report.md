# Report: Issue #20 — No discard pile count

- **Repo:** [yongsin91/exploding_kittens](https://github.com/yongsin91/exploding_kittens)
- **Ticket:** [Issue #20](https://github.com/yongsin91/exploding_kittens/issues/20)
- **Priority:** P3 (UX)
- **PR:** [PR #42](https://github.com/yongsin91/exploding_kittens/pull/42) — OPEN (for user review)
- **Date:** 2026-12-11
- **Batch:** 3 (parallel with #22)

---

## Objective

Only the top card of the discard pile was shown. There was no count of total cards in the discard.

## Fix Applied

Added a count badge to the discard pile label, formatted as `Discard (N)`. Updates in real-time on every render as cards are played.

- **`index.html`** — Added `id="discard-label"` to the discard label `<span>` so it can be targeted from JS.
- **`js/modules/10-ui-renderer.js`** — Cached `discardLabel` in the DOM map; `renderDiscardPile()` now sets the label text to `Discard (N)` using `state.discardPile.length`.

## Tests Added

**`e2e/12-discard-pile-count.spec.js`** (new) — 3 E2E tests:
1. Label shows `Discard (0)` at game start
2. Count updates to `Discard (1)` after playing a card
3. Count reflects state mutations (3 cards added → `Discard (3)`)

**Sabotage run:** Reverted the fix → all 3 tests FAILED (`#discard-label` not found). Restored → all pass.

## Verification

| Check | Result |
|-------|--------|
| `npm run lint` | 0 errors (387 pre-existing warnings) |
| `prettier --check` (changed files) | Passes |
| `npm run test:e2e` | All 168 tests pass (165 existing + 3 new) |
| CI | No GitHub Actions workflows configured |
| Submodule pointer | Bumped in projects-main (commit `33e75ee`) |

## Files Changed

| File | Change |
|------|--------|
| `index.html` | Added id="discard-label" to discard label span |
| `js/modules/10-ui-renderer.js` | Cached discardLabel, renderDiscardPile sets count |
| `e2e/12-discard-pile-count.spec.js` | New — 3 E2E tests |
