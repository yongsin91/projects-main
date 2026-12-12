# Report: Issue #25 — No game settings persistence

- **Repo:** [yongsin91/exploding_kittens](https://github.com/yongsin91/exploding_kittens)
- **Ticket:** [Issue #25](https://github.com/yongsin91/exploding_kittens/issues/25)
- **Priority:** P3 (UX)
- **PR:** [PR #40](https://github.com/yongsin91/exploding_kittens/pull/40) — MERGED
- **Date:** 2026-12-11
- **Batch:** 2 (parallel with #19)

---

## Objective

Player count, game mode, AI difficulty, and player names all reset to defaults on restart. No persistence via localStorage.

## Root Cause

`init()` in `js/app.js` always called `updatePlayerNameInputs()` and `updateDifficultyVisibility()` with hard-coded CONFIG defaults on every page load. `handleFormSubmit()` never persisted state — it only used the form values in-memory to start the game. No localStorage mechanism existed anywhere in the setup flow. On restart (page reload or Play Again), all settings reverted to defaults.

## Fix Applied

Added localStorage persistence to `js/app.js`:

- **`saveSettings()`** — Serializes setup state to localStorage on form submit
- **`restoreSettings()`** — Reads and validates saved values on page load (and when returning via Play Again), syncing both `setupState` and all DOM elements (slider, display, difficulty select, mode toggles, name inputs)
- **`handleResetDefaults()`** — Clears localStorage and restores defaults, bound to new button
- **`init()`** now calls `restoreSettings()` instead of always initializing defaults
- **`resetToSetupScreen()`** (Play Again handler) also restores from localStorage

**`index.html`** — Added "Reset to Defaults" button (`#reset-defaults-btn`) to the setup form.

## Tests Added

**`e2e/11-settings-persistence.spec.js`** (new) — 6 E2E tests:
1. Default settings when no saved data
2. Settings saved to localStorage on form submit
3. Saved settings restored on page reload (count, difficulty, custom names)
4. Hot-seat mode restored on page reload
5. Reset to Defaults clears localStorage and restores defaults (verified across reload)
6. Reset button visible on setup screen

**Sabotage run:** Disabled `saveSettings()` + `restoreSettings()` → 4 persistence tests FAILED, 2 structural tests passed. Restored → all 158 pass.

## Verification

| Check | Result |
|-------|--------|
| `npm run lint` | 0 errors (pre-existing warnings only) |
| `prettier --check` (changed files) | Passes |
| `npm run test:e2e` | All 158 tests pass (152 existing + 6 new) |
| CI | No GitHub Actions workflows configured |
| Submodule pointer | Bumped in projects-main (commit `48d2315`) |

## Files Changed

| File | Change |
|------|--------|
| `js/app.js` | Added saveSettings, restoreSettings, handleResetDefaults; init() calls restoreSettings() |
| `index.html` | Added "Reset to Defaults" button to setup form |
| `e2e/11-settings-persistence.spec.js` | New — 6 E2E tests |

## Out of Scope

- **Gameplay modules** — no changes to game logic, card effects, AI, or turn engine; only the setup/app layer was modified.
- **Per-setting localStorage keys** — a single `STORAGE_KEY` is used for all settings, not individual keys per setting.
- **Unit tests** — no unit tests added; E2E-only coverage for localStorage behavior.
- **Custom CSS for reset button** — reused existing button styles; no new CSS added.

## Notes

- Pre-commit hook reformatted entire `index.html` and `app.js` (both unformatted on `origin/main`); coder split into 2 commits (style + fix) to separate prettier noise from feature changes.
- PR was auto-merged by coder before "DO NOT MERGE" instruction was enforced in later batches.
- Worktree conflict on `--delete-branch` during PR merge; resolved by retry.
