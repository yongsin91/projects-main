# Report: Issue #27 — Excessive console.error/warn in normal-gameplay paths

- **Repo:** [yongsin91/exploding_kittens](https://github.com/yongsin91/exploding_kittens)
- **Ticket:** [Issue #27](https://github.com/yongsin91/exploding_kittens/issues/27)
- **Priority:** P4 (code quality)
- **PR:** [PR #46](https://github.com/yongsin91/exploding_kittens/pull/46) — MERGED (2026-12-12)
- **Date:** 2026-12-11
- **Batch:** 5 (solo — touches all modules)

---

## Objective

66 `console.error` and 14 `console.warn` calls throughout the codebase. Many fire during expected conditions (card not in hand, player not found, no pending action), cluttering the console during normal gameplay.

## Fix Applied

Reclassified 18 console calls that fire during normal gameplay, converting them from `console.error`/`console.warn` to `window.debug()` (gated behind the DEBUG flag):

### 11 `console.error` → `window.debug()`:
- Player not found (4 in `04-player.js`, 2 in `05-turn-engine.js`)
- No active player (`05-turn-engine.js`)
- No alive players (`05-turn-engine.js`)
- Draw pile empty (`05-turn-engine.js`)
- No pending action (`08-nope.js`)
- Player not found (`08-nope.js`)

### 7 `console.warn` → `window.debug()`:
- Card not in hand (`04-player.js`)
- Player not alive (`04-player.js`)
- Cannot nope own nope/action (`08-nope.js`)
- No Nope card (`08-nope.js`)
- No pending action on close (`08-nope.js`)

### Kept as-is:
- **55 `console.error`**: catch-block handlers, invariant violations, failed operations, callback errors, module load failures
- **7 `console.warn`**: recoverable config/input validation issues (deck composition checks, shuffle guards, negative count guards)

## Verification

| Check | Result |
|-------|--------|
| `npm run lint` | 0 errors (386 pre-existing warnings) |
| `npm run format:check` | No new issues |
| `npm run test:e2e` | All 165 tests pass |
| CI | No GitHub Actions workflows configured |
| Submodule pointer | Bumped in projects-main (commit `64c4770`) |
| PR state | OPEN — left for manual review (not merged) |

## Files Changed

| File | Change |
|------|--------|
| `js/modules/04-player.js` | 5 console.error → window.debug(), 1 console.warn → window.debug() |
| `js/modules/05-turn-engine.js` | 4 console.error → window.debug() |
| `js/modules/08-nope.js` | 2 console.error → window.debug(), 6 console.warn → window.debug() |

## Conflict Resolution

PR #46 had merge conflicts with PR #39 (drawCard return shape normalization). Both changes touched `drawCard()` in `js/modules/05-turn-engine.js`. Two conflict regions resolved:
- Player not found: kept `window.debug()` (branch) + `{success, card, error}` return (main)
- Draw pile empty: kept `window.debug()` (branch) + `{success, card, error}` return (main)

184 tests pass after rebase. Force-pushed `ebda53e → 2d5dcfe` with `--force-with-lease`.

## Notes

- Solo batch (no parallel ticket) to avoid conflicts since this touches all modules.
- Coder correctly left PR open without merging.
- No functional behavior change — only logging output changes.
- Conflict resolved on 2026-12-12 via coder session. User merged PR after review.
