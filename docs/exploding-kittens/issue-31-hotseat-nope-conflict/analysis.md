# Analysis: Issue #31 — Hot-seat Nope flow may conflict with AI Nope scheduling

- **Repo:** [yongsin91/exploding_kittens](https://github.com/yongsin91/exploding_kittens)
- **Ticket:** [Issue #31](https://github.com/yongsin91/exploding_kittens/issues/31)
- **Priority:** P4 (lowest — code quality)
- **Labels:** `P4-quality`, `quality`
- **Status:** Open (Backlog)
- **Date analyzed:** 2026-12-08

---

## Ticket Description

> `HotSeat.handleNopeResponse` calls `Nope.playNope`, which internally calls
> `scheduleAINopeChecks()`. In hot-seat mode there are no AI players, but the
> scheduling logic still runs, potentially causing unexpected auto-close
> behavior.

### Locations cited in the ticket
| File | Lines | Role |
|------|-------|------|
| `js/modules/11-hotseat.js` | 204-223 | `handleNopeResponse` calls `Nope.playNope` |
| `js/modules/08-nope.js` | 247 | `scheduleAINopeChecks` called after `playNope` |

### Fix suggested in the ticket
> Add a guard in `scheduleAINopeChecks()` to skip if no AI players are
> eligible. Or make `playNope` accept an option to skip AI scheduling in
> hot-seat mode.

---

## Code Flow

```
HotSeat.handleNopeResponse(wantNope=true)
        │
        ▼
Nope.playNope(playerId)
        │  (validates, removes card, pushes to nopeStack, logs, updates modal)
        ▼
Nope.scheduleAINopeChecks()
        │
        ├─ AI module available?
        │     ├─ eligible AI players exist?  → 1000ms timeout → processAINopeDecisions
        │     ├─ no AI, but humans eligible? → wait for UI (no timeout)
        │     └─ no one eligible?            → 500ms timeout → closeNopeWindow
        │
        └─ AI module not loaded? → 2000ms fallback auto-close
```

Meanwhile, `HotSeat` continues its own flow:

```
handleNopeResponse()
        │
        ├─ Nope.playNope(playerId)   ← triggers scheduleAINopeChecks() (see above)
        │
        ├─ rebuild nopePlayerQueue with remaining alive players
        │
        └─ processNextNopePlayer()
              │
              ├─ queue empty?        → Nope.closeNopeWindow()
              └─ next player exists? → showPassScreen(player.name)
```

---

## Root Cause

In hot-seat mode **all players are human** (`isAI: false`), so the
`eligibleAI` filter in `scheduleAINopeChecks()` always returns an empty array.
The function then falls through to the "no AI eligible" branch:

- If humans are still eligible → it correctly waits for UI input (no timeout).
- If **no humans are eligible either** (e.g. remaining players have no Nope
  cards) → it sets a **500 ms auto-close timeout**.

The race condition arises because `HotSeat` maintains its **own** player queue
(`nopePlayerQueue`) and its **own** eligibility logic
(`Nope.canPlayerNope`). When the two get out of sync:

1. `HotSeat` thinks there are more players to ask → starts showing a pass
   screen (which takes time for the human to dismiss).
2. `Nope.scheduleAINopeChecks()` thinks no one can nope → sets a 500 ms
   auto-close timeout.
3. The 500 ms timeout fires **while the pass screen is still showing** →
   `closeNopeWindow()` runs → the nope window closes before the next player
   gets a chance to respond.

Even when the timeout does not fire, the AI scheduling path still does
unnecessary work (filtering players, checking for AI eligibility) on every
single nope in a mode where it can never produce a result.

---

## Proposed Fixes

### Option A — Mode guard in `scheduleAINopeChecks()` (most direct)

```js
function scheduleAINopeChecks() {
    // Hot-seat mode manages nope flow entirely via HotSeat module.
    if (window.HotSeat && window.HotSeat.isHotSeatMode()) {
        return;
    }
    // ... existing logic
}
```

**Pros:** Explicitly ties behavior to mode; matches the ticket's first
suggestion.
**Cons:** Creates a dependency from `nope.js` → `hotseat.js` (currently
nope.js does not reference HotSeat).

### Option B — Flag parameter on `playNope()`

```js
// In HotSeat.handleNopeResponse:
window.Nope.playNope(playerId, { skipAIScheduling: true });

// In Nope.playNope:
function playNope(playerId, options) {
    // ... existing code ...
    if (!options || !options.skipAIScheduling) {
        scheduleAINopeChecks();
    }
}
```

**Pros:** No new cross-module dependency; caller controls behavior.
**Cons:** Requires updating every call site of `playNope`; API change on a
frozen module.

### Option C — Data-driven guard (recommended)

```js
function scheduleAINopeChecks() {
    if (!pendingAction) return;

    // Skip if no alive AI players exist — nothing to schedule.
    const state = window.GameState.getState();
    const hasAliveAI = (state.players || []).some(function (p) {
        return p.isAI && p.isAlive;
    });
    if (!hasAliveAI) return;

    // ... existing logic
}
```

**Pros:** No cross-module coupling; works for hot-seat AND for AI games
where all AI players have been eliminated; driven by game state rather than
mode flag.
**Cons:** Reads game state on every nope (negligible cost).

---

## Recommendation

**Option C** is the cleanest and most robust. It:
- Requires no new module dependencies.
- Handles the edge case of AI-mode games where all AI players are dead.
- Is data-driven (reflects actual player composition, not a mode flag that
  could be set incorrectly).

If Option C is chosen, the same guard should also be reviewed for
`openNopeWindow()` (line ~247 of `08-nope.js`), which also calls
`scheduleAINopeChecks()`.

---

## Testing Plan

1. **Hot-seat regression:** Start a 3+ player hot-seat game. Play a nopeable
   action (e.g. Attack). Have player 2 click "Nope!". Verify the nope window
   stays open for player 3 to counter-nope (no premature auto-close).
2. **Hot-seat no-eligible-players:** Same setup but ensure only one player has
   a Nope card. After they nope, verify the window closes cleanly without
   errors.
3. **AI mode regression:** Start an AI game. Play a nopeable action. Verify AI
   players still evaluate and execute nope decisions.
4. **Console check:** In hot-seat mode, verify no AI-scheduling-related
   warnings/errors in the console during nope flow.
5. **E2E suite:** Run `npm run test:e2e` — all existing tests should still
   pass.

---

## Files Reviewed

| File | Purpose |
|------|---------|
| `js/modules/08-nope.js` | Nope / counter-play system — contains `playNope`, `scheduleAINopeChecks`, `closeNopeWindow` |
| `js/modules/11-hotseat.js` | Hot-seat controller — contains `handleNopeResponse`, `showNopePrompt`, player queue logic |
| `js/modules/09-ai.js` | AI opponent logic — contains `getAINopeDecision` (called from `processAINopeDecisions`) |
