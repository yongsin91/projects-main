# Fix: Issue #31 — Hot-seat Nope flow may conflict with AI Nope scheduling

- **Repo:** [yongsin91/exploding_kittens](https://github.com/yongsin91/exploding_kittens)
- **Ticket:** [Issue #31](https://github.com/yongsin91/exploding_kittens/issues/31)
- **Priority:** P4 (code quality)
- **Date fixed:** 2026-12-08
- **Approach:** TDD (red → green)

---

## Root Cause

`Nope.scheduleAINopeChecks()` runs on every `openNopeWindow()` and `playNope()`
call. In hot-seat mode (no AI players), the function still executed its full
scheduling logic, setting a 500ms auto-close timeout when no players were
eligible to nope. This timeout could race with HotSeat's pass-screen flow,
potentially closing the nope window prematurely.

## Fix Applied

**Option C** (data-driven guard) — added an early return at the top of
`scheduleAINopeChecks()` in `js/modules/08-nope.js`:

```js
function scheduleAINopeChecks() {
    if (!pendingAction) {
        return;
    }

    // Guard: skip AI scheduling entirely if no alive AI players exist.
    // In hot-seat mode (all human players), the HotSeat module manages the
    // nope window lifecycle. Running AI scheduling here would set unnecessary
    // auto-close timeouts that can race with HotSeat's pass-screen flow.
    // (Issue #31)
    const alivePlayers = window.Player.getAlivePlayers();
    const hasAliveAI = alivePlayers.some(function (p) { return p.isAI; });
    if (!hasAliveAI) {
        return;
    }

    // ... existing logic unchanged
}
```

This is the cleanest option because:
- No cross-module coupling (Nope doesn't need to reference HotSeat)
- Data-driven — checks actual player composition, not a mode flag
- Handles edge case of AI games where all AI players are eliminated

## TDD Process

### RED — wrote failing tests first

Created `test/test-issue-31.js` with 3 tests:

1. **Hot-seat, no eligible players:** `openNopeWindow` → wait 700ms → window
   should NOT auto-close (no AI players to schedule)
2. **Hot-seat, after playNope:** `openNopeWindow` → `playNope` → wait 700ms →
   window should NOT auto-close
3. **AI mode, no eligible players:** `openNopeWindow` → wait 700ms → window
   SHOULD auto-close (existing behavior must be preserved)

Before the fix, tests 1 and 2 **failed** (the 500ms auto-close fired),
test 3 **passed**.

### GREEN — implemented minimal fix

Added the guard. All 3 tests pass.

### Verification

```
Results: 3 passed, 0 failed
```

ESLint: 0 errors (only pre-existing warnings).

## Files Changed

| File | Change |
|------|--------|
| `js/modules/08-nope.js` | Added 8-line guard at top of `scheduleAINopeChecks()` |
| `test/test-issue-31.js` | New test file — 3 tests covering hot-seat and AI mode |

## Testing Notes

- E2E (Playwright) tests could not be run in this environment (missing system
  libraries: `libnspr4.so`). The unit test uses mocked dependencies to test
  the nope module's public API directly in Node.js.
- The unit test verifies the observable behavior (nope window auto-closing)
  through the `GameState.setState({activeModal: null})` side effect, which is
  the public seam — no private methods or internal state are accessed.
