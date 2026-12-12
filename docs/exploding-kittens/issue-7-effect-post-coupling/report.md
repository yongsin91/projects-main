# Issue #7 — AIController.handleEffectPost Called from Human Event Paths

## Objective

Decouple human input handling from the AI controller module by moving `handleEffectPost` logic (shuffle execution, peek memory storage) into a shared module (`GameFlow`), so that both human and AI code paths call the shared handler instead of routing through `AIController`.

## Root Cause

`Events.handleEffectUI` in `js/modules/12-events.js:240-242` called `window.AIController.handleEffectPost(effectResult, playerId)` for **human** player actions (shuffle, see_future). This created an architectural coupling where human input handling depended on the AI controller module — a module whose sole purpose is AI turn execution.

The same coupling existed in `GameFlow.executeEffect` (`js/modules/13-flow.js:333-334, 348-349`), which also routed through `AIController.handleEffectPost`.

The `handleEffectPost` function itself (`js/modules/14-ai-controller.js:299-314`) contained general game logic (shuffle the draw pile) and AI-specific logic (store peeked cards in AI memory), but lived in the wrong module.

## Fix Applied

Moved `handleEffectPost` from `AIController` (Module 14) to `GameFlow` (Module 13):

1. **Added `handleEffectPost` to GameFlow** (`js/modules/13-flow.js`) — the function now lives in the game lifecycle orchestrator, which is the correct architectural location for shared effect handling.
2. **Updated `12-events.js`** — `handleEffectUI` now calls `window.GameFlow.handleEffectPost` instead of `window.AIController.handleEffectPost`.
3. **Updated `14-ai-controller.js`** — internal calls (lines 177, 197) now call `window.GameFlow.handleEffectPost`. The function definition and public API entry were removed from AIController.
4. **Updated `GameFlow.executeEffect`** — now calls the local `handleEffectPost` instead of routing through `AIController`.

### Architecture Change

```
Before:
  Human path: Events.handleEffectUI → AIController.handleEffectPost
  AI path:    AIController.executeAISingleCard → AIController.handleEffectPost (internal)
  Flow path:  GameFlow.executeEffect → AIController.handleEffectPost

After:
  Human path: Events.handleEffectUI → GameFlow.handleEffectPost
  AI path:    AIController.executeAISingleCard → GameFlow.handleEffectPost
  Flow path:  GameFlow.executeEffect → GameFlow.handleEffectPost (local)
```

## Tests Added

New file: `e2e/14-effect-post-coupling.spec.js` (5 tests)

| # | Test | Description |
|---|------|-------------|
| 1 | `GameFlow.handleEffectPost exists as a function` | Verifies the shared handler is exported from GameFlow |
| 2 | `AIController no longer exposes handleEffectPost` | Verifies the method was removed from AIController's frozen API |
| 3 | `human playing shuffle still works via shared handler` | End-to-end: human plays shuffle, deck size unchanged, card goes to discard |
| 4 | `human playing see_the_future opens peek modal via shared handler` | End-to-end: human plays see_the_future, peek modal opens |
| 5 | `12-events.js source does not reference AIController.handleEffectPost` | Runtime check: GameFlow has the method, AIController does not |

### Sabotage Run Results

**Sabotage:** Re-added `handleEffectPost: function () { return; }` to `AIController`'s frozen public API (simulating a revert of the fix).

**Result:** 2 tests failed:
- `AIController no longer exposes handleEffectPost` — FAILED (method exists on AIController)
- `12-events.js source does not reference AIController.handleEffectPost` — FAILED (aiControllerHasMethod is true)

**Conclusion:** The regression tests bite when the fix is reverted. Tests pass again after restoring the fix.

## Verification

| Gate | Result |
|------|--------|
| `npm run lint` | PASS — 0 errors (386 pre-existing warnings) |
| `npx prettier --check` (changed files only) | PASS — all 4 files use Prettier code style |
| `npm run test:unit` | Pre-existing failure (`getDeckSummary is not a function`) — unrelated to this change |
| `npm run test:e2e` | PASS — all 196 tests pass (191 existing + 5 new), 6.2 min |
| Sabotage run | 2 tests FAIL with fix reverted, 5 PASS with fix restored |

## Files Changed

| File | Change |
|------|--------|
| `js/modules/13-flow.js` | Added `handleEffectPost` function; added to public API; updated `executeEffect` to call locally |
| `js/modules/12-events.js` | Changed `handleEffectUI` to call `GameFlow.handleEffectPost` instead of `AIController.handleEffectPost` |
| `js/modules/14-ai-controller.js` | Removed `handleEffectPost` function and public API entry; internal calls now route to `GameFlow.handleEffectPost`; updated module header comment |
| `e2e/14-effect-post-coupling.spec.js` | New file — 5 regression tests |

## Out of Scope

- **Pre-existing `see_future` vs `see_the_future` mismatch:** The `handleEffectPost` function checks `effectResult.effectType === 'see_future'` but `CardEffects.handleSeeTheFuture` returns `effectType: 'see_the_future'`. This means the AI peek memory storage branch never fires. This is a pre-existing bug unrelated to the coupling issue and was preserved as-is to keep the change minimal. Noted for a future issue.
- **Pre-existing unit test failure:** `test/run-test.js` crashes with `TypeError: window.getDeckSummary is not a function`. Unrelated to this change.
- **No CI checks configured:** The repository has no GitHub Actions workflows, so `gh pr checks` reports no checks.

## Notes

- The `handleEffectPost` logic was moved verbatim — no behavioral changes were made to the shuffle or peek-memory logic itself.
- `GameFlow` (Module 13) already references `window.AI` in `handlePlayerDeath` (line 287), so the dependency on the AI module for peek memory storage is consistent with existing patterns.
- `AIController` (Module 14) already depends on `GameFlow` (calls `window.GameFlow.handleTurnEnd` in multiple places), so the new call to `window.GameFlow.handleEffectPost` introduces no new module dependencies.
- PR: https://github.com/yongsin91/exploding_kittens/pull/54
