# Exploding Kittens — P3 & P4 Ticket Progress Tracker

- **Project board:** [GitHub Projects #1](https://github.com/users/yongsin91/projects/1)
- **Repo:** [yongsin91/exploding_kittens](https://github.com/yongsin91/exploding_kittens) (submodule under `yongsin91/projects-main`)
- **SOP:** GitHub Issue-to-PR workflow (read issue → sweep dupes → validate → fix → sabotage test → lint/test → PR → shepherd CI)
- **Workflow:** Coder profile sessions, max 2 parallel, one session per ticket
- **Started:** 2026-12-11

---

## Ticket Status Overview

### P4 — Code Quality (5 tickets)

| # | Title | Status | PR | Tests Added | Date |
|---|-------|--------|-----|-------------|------|
| 26 | Inconsistent function style | ✅ Done (prior) | [PR #34](https://github.com/yongsin91/exploding_kittens/pull/34) | — | Pre-existing |
| 28 | No linting or formatting config | ✅ Done (prior) | [PR #32](https://github.com/yongsin91/exploding_kittens/pull/32) | — | Pre-existing |
| 30 | createDeck playerCount param unused | ✅ Done (prior) | [PR #33](https://github.com/yongsin91/exploding_kittens/pull/33) | — | Pre-existing |
| 27 | Excessive console.error/warn | ✅ Done | [PR #46](https://github.com/yongsin91/exploding_kittens/pull/46) | — | 2026-12-11 |
| 29 | drawCard return shape inconsistent | ✅ Done | [PR #39](https://github.com/yongsin91/exploding_kittens/pull/39) | 5 E2E | 2026-12-11 |

### P3 — UX Improvements (7 tickets)

| # | Title | Status | PR | Tests Added | Date |
|---|-------|--------|-----|-------------|------|
| 19 | No attack turn counter | ✅ Done | [PR #41](https://github.com/yongsin91/exploding_kittens/pull/41) | 7 E2E | 2026-12-11 |
| 20 | No discard pile count | ✅ Done | [PR #42](https://github.com/yongsin91/exploding_kittens/pull/42) | 3 E2E | 2026-12-11 |
| 21 | Player stats tracked but never displayed | ✅ Done | [PR #44](https://github.com/yongsin91/exploding_kittens/pull/44) | 7 E2E | 2026-12-11 |
| 22 | Action log capped at 20 entries | ✅ Done | [PR #43](https://github.com/yongsin91/exploding_kittens/pull/43) | 5 E2E | 2026-12-11 |
| 23 | No card play animations | ✅ Done | [PR #45](https://github.com/yongsin91/exploding_kittens/pull/45) | 6 E2E | 2026-12-11 |
| 24 | No favicon or meta theme-color | ✅ Done | [PR #38](https://github.com/yongsin91/exploding_kittens/pull/38) | — | 2026-12-11 |
| 25 | No game settings persistence | ✅ Done | [PR #40](https://github.com/yongsin91/exploding_kittens/pull/40) | 6 E2E | 2026-12-11 |

---

## Batch Schedule

| Batch | Tickets | Status |
|-------|---------|--------|
| 1 | #24, #29 | ✅ Complete |
| 2 | #25, #19 | ✅ Complete |
| 3 | #20, #22 | ✅ Complete |
| 4 | #21, #23 | ✅ Complete |
| 5 | #27 | ✅ Complete |

---

## Completed Ticket Reports

- [Issue #24 — Favicon + meta theme-color](issue-24-favicon/report.md)
- [Issue #29 — drawCard return shape](issue-29-drawcard-return/report.md)
- [Issue #25 — Game settings persistence](issue-25-settings-persistence/report.md)
- [Issue #19 — Attack turn counter](issue-19-attack-turn-counter/report.md)
- [Issue #20 — Discard pile count](issue-20-discard-pile-count/report.md)
- [Issue #21 — Player stats display](issue-21-player-stats/report.md)
- [Issue #23 — Card animations](issue-23-card-animations/report.md)
- [Issue #22 — Action log buffer](issue-22-action-log/report.md)

- [Issue #27 — Console cleanup](issue-27-console-cleanup/report.md)

---

## Notes

- **PR review policy:** Coder sessions raise PRs; user reviews manually. Earlier sessions auto-merged some PRs (#38, #40, #41) before this policy was enforced. Later batches include explicit "DO NOT MERGE" instructions.
- **CI:** No GitHub Actions workflows configured on this repo. Local E2E suite (Playwright, 152+ tests) is the verification gate.
- **Pre-existing issues:** `npm run test:unit` has a pre-existing failure (`getDeckSummary not found`) unrelated to any ticket work. `prettier --check` fails across 49 files repo-wide (pre-existing).
- **Submodule pointers:** Each ticket bump committed to `projects-main` after submodule push.
