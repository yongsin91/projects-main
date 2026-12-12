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

## Root Cause

The codebase predates the logging convention defined in `agents.md` (`console.error` for errors, `console.warn` for warnings, `window.debug()` for info logging). When `window.debug()` was introduced as a DEBUG-gated logger, existing call sites were not audited. As a result, normal-gameplay conditions were logged at error/warn level:

- `drawCard()` in `05-turn-engine.js` calls `console.error('Draw pile is empty')` — a normal end-game condition, not an error
- `Player.getPlayerById()` in `04-player.js` calls `console.error('Player not found')` — fires during valid state transitions (player elimination, cleanup)
- `Nope.closeNopeWindow()` in `08-nope.js` calls `console.warn('No pending action')` — expected during cleanup sequences

These clutter the browser console with red/yellow entries during normal play, making it harder to spot real errors during debugging.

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

## Tests Added

No new tests added — this is a logging-only change with no functional behavior change. The existing 165 E2E tests (184 post-rebase) verify no regressions. No regression test was added for console output classification because the test suite does not assert on console output.

**Session gap:** The brief asked to verify (a) console output is cleaner during E2E runs and (b) `window.debug()` behaves correctly with DEBUG flag on/off. These verifications were not performed.

## Verification

| Check | Result |
|-------|--------|
| `npm run lint` | 0 errors (386 pre-existing warnings) |
| `npm run format:check` | No new issues |
| `npm run test:e2e` | All 184 tests pass (post-rebase, 6.1 min) |
| CI | No GitHub Actions workflows configured |
| Submodule pointer | Bumped in projects-main (commit `64c4770`) |
| PR state | MERGED (2026-12-12) |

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

## Out of Scope

- **Modules 01 (constants), 02 (deck), 03 (game state), 06 (card effects), 07 (AI)** — reviewed, no normal-gamepath logging issues found, left unchanged.
- **`window.debug()` infrastructure** — the DEBUG-gated logger itself was not modified, only call sites that should use it.
- **Functional behavior** — no control flow, return values, or game logic changed. Only logging output levels.
- **New test files** — no tests added (logging-only change, existing E2E suite serves as regression verification).
- **Console output assertions in tests** — adding test-suite assertions on console output was considered but deemed out of scope for this ticket.

## Notes

- Solo batch (no parallel ticket) to avoid conflicts since this touches all modules.
- Coder correctly left PR open without merging.
- No functional behavior change — only logging output changes.
- Conflict resolved on 2026-12-12 via coder session. User merged PR after review.
