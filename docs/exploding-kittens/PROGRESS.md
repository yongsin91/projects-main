# Exploding Kittens — Ticket Progress Tracker

- **Project board:** [GitHub Projects #1](https://github.com/users/yongsin91/projects/1)
- **Repo:** [yongsin91/exploding_kittens](https://github.com/yongsin91/exploding_kittens) (submodule under `yongsin91/projects-main`)
- **SOP:** GitHub Issue-to-PR workflow (read issue → sweep dupes → validate → fix → sabotage test → lint/test → PR → shepherd CI)
- **Workflow:** Coder profile sessions, max 2 parallel, one session per ticket
- **Phases:** P0 & P1 (critical bugs), P3 & P4 (UX + code quality)

---

## Phase 1 — P0 & P1 Critical Bugs

- **Status:** ALL 8 TICKETS COMPLETE ✅
- **PRs:** All mergeable, zero conflicts

| # | Pri | Title | PR | Status |
|---|-----|-------|-----|--------|
| 1 | P0 | Two/Three-of-a-Kind combos skip Nope window | [#52](https://github.com/yongsin91/exploding_kittens/pull/52) | ✅ Merged |
| 2 | P0 | See the Future leaks card info before Nope | [#51](https://github.com/yongsin91/exploding_kittens/pull/51) | ✅ Merged |
| 3 | P0 | Medium AI always returns "defuse" | [#47](https://github.com/yongsin91/exploding_kittens/pull/47) | ✅ Merged |
| 4 | P0 | Hard AI DECK_COMPOSITION lookup broken | [#49](https://github.com/yongsin91/exploding_kittens/pull/49) | ✅ Merged |
| 5 | P1 | addCardToHand increments cardsDrawn wrongly | [#48](https://github.com/yongsin91/exploding_kittens/pull/48) | ✅ Merged |
| 6 | P1 | handleShuffle doesn't shuffle | [#53](https://github.com/yongsin91/exploding_kittens/pull/53) | ✅ Merged |
| 7 | P1 | AIController.handleEffectPost from human paths | [#54](https://github.com/yongsin91/exploding_kittens/pull/54) | ✅ Merged |
| 8 | P1 | No timeout on Nope window | [#50](https://github.com/yongsin91/exploding_kittens/pull/50) | ✅ Merged |

### P0/P1 Batch Execution Log

| Batch | Tickets | Notes |
|-------|---------|-------|
| 1 | #3 + #5 | Both parallel, zero overlap |
| 2 | #4 + #8 | Both parallel, zero overlap |
| 3a | #1 + #2 | #1 exhausted turns (70), work lost |
| 3b | #1 re-spawn | Re-spawned with --max-turns 80, succeeded |
| 4 | #6 solo | Multi-file architecture refactor |
| 5 | #7 solo | Multi-file architecture refactor |

### Token Budget (Ollama Cloud — Legacy Plan)
- Session limit: Started 97.93% → Ended 30.55% (resets 2 PM UTC / 10 PM SGT)
- Weekly limit: Started 51.44% → Ended 39.52% (resets midnight UTC Sunday)
- Total consumed: ~67% session, ~12% weekly across 9 coder sessions (8 successful + 1 failed re-spawn)

### Out-of-Scope Findings (for future issues)
1. **Card type naming mismatch**: `'see_future'` in AI priorities vs `'see_the_future'` in DECK_COMPOSITION and CardEffects — Hard AI can't count See the Future cards, and `handleEffectPost` peek memory branch never fires. Found by #4 and #7 coders.
2. **Pre-existing unit test failure**: `getDeckSummary is not a function` — unrelated to any changes in this batch.

---

## Phase 2 — P3 & P4 UX Improvements & Code Quality

- **Started:** 2026-12-11
- **Completed:** 2026-12-12 (all 12 tickets merged, all issues closed)

| Metric | Value |
|--------|-------|
| Total P3+P4 tickets | 12 |
| Pre-existing (merged before this session) | 3 (#26, #28, #30) |
| Solved this session | 9 (#19, #20, #21, #22, #23, #24, #25, #27, #29) |
| Total PRs raised | 9 (PRs #38–#46) |
| All PRs merged | ✅ Yes |
| All issues closed | ✅ Yes |
| New E2E tests added | 39 (5+3+5+7+6+6+7) |
| Conflict resolutions | 2 (PR #44, PR #46) |
| Batches | 5 (max 2 parallel per batch) |

### P4 — Code Quality (5 tickets)

| # | Title | Status | PR | Merged | Tests Added | Date |
|---|-------|--------|-----|--------|-------------|------|
| 26 | Inconsistent function style | ✅ Merged | [PR #34](https://github.com/yongsin91/exploding_kittens/pull/34) | 2026-12-02 | — | Pre-existing |
| 28 | No linting or formatting config | ✅ Merged | [PR #32](https://github.com/yongsin91/exploding_kittens/pull/32) | 2026-11-30 | — | Pre-existing |
| 30 | createDeck playerCount param unused | ✅ Merged | [PR #33](https://github.com/yongsin91/exploding_kittens/pull/33) | 2026-12-01 | — | Pre-existing |
| 27 | Excessive console.error/warn | ✅ Merged | [PR #46](https://github.com/yongsin91/exploding_kittens/pull/46) | 2026-12-12 | — | 2026-12-11 |
| 29 | drawCard return shape inconsistent | ✅ Merged | [PR #39](https://github.com/yongsin91/exploding_kittens/pull/39) | 2026-12-11 | 5 E2E | 2026-12-11 |

### P3 — UX Improvements (7 tickets)

| # | Title | Status | PR | Merged | Tests Added | Date |
|---|-------|--------|-----|--------|-------------|------|
| 19 | No attack turn counter | ✅ Merged | [PR #41](https://github.com/yongsin91/exploding_kittens/pull/41) | 2026-12-11 | 7 E2E | 2026-12-11 |
| 20 | No discard pile count | ✅ Merged | [PR #42](https://github.com/yongsin91/exploding_kittens/pull/42) | 2026-12-11 | 3 E2E | 2026-12-11 |
| 21 | Player stats tracked but never displayed | ✅ Merged | [PR #44](https://github.com/yongsin91/exploding_kittens/pull/44) | 2026-12-12 | 7 E2E | 2026-12-11 |
| 22 | Action log capped at 20 entries | ✅ Merged | [PR #43](https://github.com/yongsin91/exploding_kittens/pull/43) | 2026-12-11 | 5 E2E | 2026-12-11 |
| 23 | No card play animations | ✅ Merged | [PR #45](https://github.com/yongsin91/exploding_kittens/pull/45) | 2026-12-11 | 6 E2E | 2026-12-11 |
| 24 | No favicon or meta theme-color | ✅ Merged | [PR #38](https://github.com/yongsin91/exploding_kittens/pull/38) | 2026-12-11 | — | 2026-12-11 |
| 25 | No game settings persistence | ✅ Merged | [PR #40](https://github.com/yongsin91/exploding_kittens/pull/40) | 2026-12-11 | 6 E2E | 2026-12-11 |

### P3/P4 Batch Schedule

| Batch | Tickets | Status | Notes |
|-------|---------|--------|-------|
| 1 | #24, #29 | ✅ Complete | Both PRs merged |
| 2 | #25, #19 | ✅ Complete | Both PRs merged. #19 coder ran out of turns; parent bumped submodule pointer |
| 3 | #20, #22 | ✅ Complete | Both PRs merged. #22 coder ran out of turns; parent delegated PR wrap-up via subagent |
| 4 | #21, #23 | ✅ Complete | Both PRs merged. #23 needed redo (worktree conflict lost changes); second attempt also ran out of turns; parent delegated push+PR via subagent |
| 5 | #27 | ✅ Complete | PR merged. Solo batch — touches all modules |
| Conflict fix | #44, #46 | ✅ Complete | Both PRs had conflicts after other PRs merged to main; resolved via coder sessions |

### Conflict Resolutions

**PR #44 (Issue #21 — Player stats display)**
- Conflict cause: Branch created before PRs #39, #42, #43, #45 merged to main. Conflicts in `js/modules/10-ui-renderer.js`, `styles/main.css`, `index.html` — overlapping CSS rules and DOM elements.
- Resolution: Rebased onto latest `origin/main`. Verified: 0 lint errors, 191 tests pass.
- Force-pushed: `6ff9c44...c900f3f` with `--force-with-lease`

**PR #46 (Issue #27 — Console cleanup)**
- Conflict cause: Branch created before PR #39 (drawCard return shape normalization) merged to main. Both changes touched `drawCard()` in `js/modules/05-turn-engine.js`.
- Resolution: Rebased onto `origin/main`. Two conflict regions in `drawCard()`. Verified: 0 lint errors, 184 tests pass.
- Force-pushed: `ebda53e → 2d5dcfe` with `--force-with-lease`

---

## Completed Ticket Reports

### Phase 1 — P0 & P1
- [Issue #1 — Combo Nope window](issue-1-combo-nope-window/report.md)
- [Issue #2 — See Future info leak](issue-2-see-future-info-leak/report.md)
- [Issue #3 — AI three-of-a-kind naming](issue-3-ai-three-of-kind-naming/report.md)
- [Issue #4 — Deck composition lookup](issue-4-deck-composition-lookup/report.md)
- [Issue #5 — cardsDrawn increment](issue-5-cardsdrawn-increment/report.md)
- [Issue #6 — Shuffle logic](issue-6-shuffle-logic/report.md)
- [Issue #7 — Effect post coupling](issue-7-effect-post-coupling/report.md)
- [Issue #8 — Nope timeout](issue-8-nope-timeout/report.md)

### Phase 2 — P3 & P4
- [Issue #19 — Attack turn counter](issue-19-attack-turn-counter/report.md)
- [Issue #20 — Discard pile count](issue-20-discard-pile-count/report.md)
- [Issue #21 — Player stats display](issue-21-player-stats/report.md)
- [Issue #22 — Action log buffer](issue-22-action-log/report.md)
- [Issue #23 — Card animations](issue-23-card-animations/report.md)
- [Issue #24 — Favicon + meta theme-color](issue-24-favicon/report.md)
- [Issue #25 — Game settings persistence](issue-25-settings-persistence/report.md)
- [Issue #27 — Console cleanup](issue-27-console-cleanup/report.md)
- [Issue #29 — drawCard return shape](issue-29-drawcard-return/report.md)
- [Issue #31 — Hotseat Nope conflict](issue-31-hotseat-nope-conflict/report.md)

---

## Notes

- **PR review policy:** Coder sessions raise PRs; user reviews manually. Earlier sessions auto-merged some PRs before "DO NOT MERGE" instruction was added. User merged all remaining PRs after review.
- **CI:** No GitHub Actions workflows configured on this repo. Local E2E suite (Playwright) is the verification gate. Test count grew from 152 → 191 as new tests were added per ticket.
- **Pre-existing issues:** `npm run test:unit` has a pre-existing failure (`getDeckSummary not found`) unrelated to any ticket work. `prettier --check` fails across 49 files repo-wide (pre-existing).
- **Submodule pointers:** Each ticket's submodule push was followed by a pointer bump commit in `projects-main`. Final pointer bump: `df459a0` (all P3+P4 PRs merged).
- **Coder session turn limits:** Several coder sessions ran out of turns (50 default) before completing the mechanical wrap-up. Parent agent handled these via subagent delegation. Later sessions used `--max-turns 60–80`.
- **Worktree conflicts:** Parallel coder sessions sharing the same submodule directory caused worktree cleanup issues (#23 lost uncommitted changes). Resolved by redoing the work and using separate worktrees more carefully.
- **Billing interruption:** One conflict resolution session (#44) failed due to Ollama Cloud billing exhaustion (HTTP 429). Retried successfully after credits were restored.
