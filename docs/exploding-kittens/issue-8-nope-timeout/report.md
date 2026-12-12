# Issue #8 — Nope Window Timeout Fix

## Objective

Fix GitHub Issue #8: "[P1] No timeout on Nope window — game can hang."

The `NOPE_WINDOW_DURATION_MS` timeout (5000ms) documented in TECHNICAL.md was
explicitly removed from the nope window code. In AI mode, if the human player
walks away from the keyboard, the nope modal stays open indefinitely and the
game hangs forever. The fix re-adds a configurable hard timeout that
auto-closes the nope modal with "Let It Happen" (action proceeds) and adds a
visual countdown timer for UX.

## Root Cause

The timeout was removed in three places:

1. **`js/modules/08-nope.js:57`** — The `windowExpiryTimeout` variable was
   deleted and replaced with a comment: "windowExpiryTimeout removed — nope
   modal stays open until user responds."
2. **`js/modules/08-nope.js:135-136`** — The `startNopeWindowExpiry()` call
   was removed from `openNopeWindow()` and replaced with: "No hard timeout —
   the nope modal stays open until the human clicks 'Nope!' or 'Let It
   Happen', or until no one is eligible."
3. **`js/modules/05-turn-engine.js:360`** — `nopeWindowExpires` was set to
   `null` with the comment "No expiration — stays open until user responds."

The constant `GAME_CONFIG.NOPE_WINDOW_DURATION_MS: 5000` remained defined in
`01-constants.js` (line 278) but was unused. The `scheduleAINopeChecks()`
function in `08-nope.js` has branches that say "wait for their input via UI"
when eligible human players exist — these branches never set any timeout,
causing the indefinite hang.

## Fix Applied

### `js/modules/08-nope.js` (core fix)

- Re-added `windowExpiryTimeout` and `countdownInterval` private variables.
- New `startNopeWindowExpiry()` function:
  - Sets `windowExpiryTimeout = setTimeout(closeNopeWindow, NOPE_WINDOW_DURATION_MS)`.
    On timeout, `closeNopeWindow()` resolves the action as "proceeds" (even
    nope count = action proceeds = "Let It Happen").
  - Starts `countdownInterval = setInterval(...)` that updates
    `modalData.nopeCountdown` via `GameState.mutate()` every 500ms.
  - Sets the initial countdown value immediately.
- New `clearNopeWindowExpiry()` function: clears both timers.
- `openNopeWindow()`: calls `startNopeWindowExpiry()` after
  `scheduleAINopeChecks()`, but **only in AI mode** (when alive AI players
  exist). In hot-seat mode, the HotSeat module manages the nope window
  lifecycle via pass-screen flow (Issue #31 guard preserved).
- `playNope()`: resets the expiry timeout via `startNopeWindowExpiry()` if
  it was started, giving a fresh countdown window for counter-noping.
- `closeNopeWindow()`: calls `clearNopeWindowExpiry()` alongside the
  existing `autoCloseTimeout` cleanup. Removed stale comment about no
  `windowExpiryTimeout` to clear.

### `js/modules/05-turn-engine.js`

- `openNopeWindow()`: sets `nopeWindowExpires` to
  `Date.now() + GAME_CONFIG.NOPE_WINDOW_DURATION_MS` (was `null`).
- Updated `isNopeWindowActive()` comment to reflect that expiry is managed
  by the Nope module via `windowExpiryTimeout`.

### `js/modules/10-ui-renderer.js`

- `renderNopeModal()`: reads `modalData.nopeCountdown` and updates the
  `#nope-countdown` element. Shows `"Ns"` when countdown is active, hides
  the element when countdown is null/undefined.

### `index.html`

- Added `<div id="nope-countdown" class="nope-countdown" aria-live="polite">`
  element inside the nope modal, between the description and action buttons.

### `styles/main.css`

- Added `.nope-countdown` styles: bold, orange (`--color-card-nope`),
  centered, `tabular-nums` for stable digit width, `min-height: 1.5em` to
  prevent layout shift.

## Tests Added

File: `e2e/14-nope-timeout.spec.js` — 3 regression tests.

1. **`nope window auto-closes after NOPE_WINDOW_DURATION_MS`**
   - Sets up a 2-player AI game with the human holding a nope card.
   - Overrides `GAME_CONFIG.NOPE_WINDOW_DURATION_MS` to 1500ms for speed.
   - Calls `Nope.openNopeWindow()` directly (simulating AI playing a nopeable
     card where the human is eligible to nope).
   - Verifies the nope modal opens.
   - Waits 3500ms (1500ms timeout + 2000ms buffer).
   - Asserts the nope modal auto-closed.
   - Asserts the resolver callback was called (action proceeded).

2. **`visual countdown timer is displayed in nope modal`**
   - Same setup with 2000ms duration.
   - Opens a nope window.
   - Verifies `#nope-countdown` is visible.
   - Verifies its text content matches `/\d+s/`.
   - Cleans up by closing the nope window.

3. **`nope countdown element exists in DOM`**
   - Verifies `#nope-countdown` element exists in the nope modal HTML.

### Sabotage Run Results

The fix was temporarily disabled by commenting out the
`startNopeWindowExpiry()` call in `openNopeWindow()`. The test suite was run
against the sabotaged code:

| Test | Sabotage Result | Restored Result |
|------|----------------|-----------------|
| auto-closes after timeout | **FAILED** — modal stays open, resolver never called | PASSED |
| countdown timer displayed | **FAILED** — countdown element not visible (no data) | PASSED |
| countdown element exists in DOM | PASSED — element exists in HTML regardless | PASSED |

2 of 3 tests fail without the fix, confirming the regression tests bite. The
third test (DOM element existence) is a structural test that correctly passes
in both cases since the HTML element is always present.

## Verification

| Gate | Command | Result |
|------|---------|--------|
| Lint | `npm run lint` | 0 errors (386 pre-existing warnings) |
| Format | `npm run format:check` | Pre-existing issues in 43 files; new test file formatted |
| Unit tests | `npm run test:unit` | Pre-existing failure (`getDeckSummary` not found) — unrelated to this fix |
| E2E tests | `npm run test:e2e` | 194 passed (all tests including 3 new) |
| Sabotage run | Disable `startNopeWindowExpiry()` | 2/3 new tests fail |

## Files Changed

| File | Change |
|------|--------|
| `js/modules/08-nope.js` | Re-added windowExpiryTimeout + countdownInterval; new `startNopeWindowExpiry()`, `clearNopeWindowExpiry()`; call in `openNopeWindow()`, reset in `playNope()`, clear in `closeNopeWindow()` |
| `js/modules/05-turn-engine.js` | Set `nopeWindowExpires` timestamp; updated stale comments |
| `js/modules/10-ui-renderer.js` | Display countdown timer in `renderNopeModal()` |
| `index.html` | Added `#nope-countdown` element in nope modal |
| `styles/main.css` | Added `.nope-countdown` CSS styles |
| `e2e/14-nope-timeout.spec.js` | New file — 3 regression tests |

## Out of Scope

- Hot-seat mode timeout: The Nope window in hot-seat mode is managed by the
  HotSeat module's pass-screen flow (Issue #31 guard). The timeout only
  applies in AI mode. Adding a timeout to hot-seat mode would risk
  auto-closing during device passing.
- Unit test for nope timeout: The existing unit test infrastructure has a
  pre-existing failure (`getDeckSummary` not found) unrelated to this fix.
  E2E tests provide comprehensive coverage.
- Configurable timeout via UI: The timeout is configurable via
  `GAME_CONFIG.NOPE_WINDOW_DURATION_MS` in code, but no UI setting was added.

## Notes

- The `GAME_CONFIG` object is frozen with `Object.freeze()`. Tests override
  it by creating a new frozen object with a shorter duration, which works
  because modules access `window.GAME_CONFIG` at call time, not at load time.
- The countdown interval updates `modalData.nopeCountdown` via
  `GameState.mutate()`, which triggers a re-render. The interval fires every
  500ms, but the displayed value only changes once per second, so the
  re-render is lightweight and causes no visible flicker.
- PR: https://github.com/yongsin91/exploding_kittens/pull/50
- No CI workflows are configured for this repository.
