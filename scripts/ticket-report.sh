#!/usr/bin/env bash
# ticket-report.sh - Create docs folder and write report skeleton with header pre-filled.
# Usage: ticket-report.sh REPO ISSUE_NUM KEBAB_SUMMARY
set -euo pipefail

REPO="${1:?Usage: ticket-report.sh REPO ISSUE_NUM KEBAB_SUMMARY}"
ISSUE_NUM="${2:?Usage: ticket-report.sh REPO ISSUE_NUM KEBAB_SUMMARY}"
KEBAB_SUMMARY="${3:?Usage: ticket-report.sh REPO ISSUE_NUM KEBAB_SUMMARY}"

DOC_DIR="docs/${REPO}/issue-${ISSUE_NUM}-${KEBAB_SUMMARY}"
REPORT="${DOC_DIR}/report.md"
DATE="$(date +%Y-%m-%d)"
BASE="https://api.github.com/repos/yongsin91/${REPO}"

# Fetch issue metadata for header
read -r TITLE PRIORITY_LABEL PRIORITY_CAT <<EOF
$(curl -s "${BASE}/issues/${ISSUE_NUM}" | python3 -c '
import sys, json

i = json.load(sys.stdin)
labels = [l["name"] for l in i.get("labels", [])]
prio = "none"
cat = ""
mapping = {
    "P0-bug": "Critical bugs",
    "P1-logic": "Logic / architecture bugs",
    "P2-cleanup": "Dead code, architecture cleanup",
    "P3-ux": "UX improvements",
    "P4-quality": "Code quality, linting, style",
}
for l in labels:
    if l in mapping:
        prio = l
        cat = mapping[l]
        break
print(i["title"].replace("\n", " "))
print(prio)
print(cat)
')
EOF

mkdir -p "${DOC_DIR}"

cat > "${REPORT}" <<EOF
# Report: Issue #${ISSUE_NUM} - ${TITLE}

- **Repo:** [yongsin91/${REPO}](https://github.com/yongsin91/${REPO})
- **Ticket:** [Issue #${ISSUE_NUM}](https://github.com/yongsin91/${REPO}/issues/${ISSUE_NUM})
- **Priority:** ${PRIORITY_LABEL}${PRIORITY_CAT:+ (${PRIORITY_CAT})}
- **PR:** [PR #NUM](https://github.com/yongsin91/${REPO}/pull/NUM) - STATUS (DATE)
- **Date:** ${DATE}
- **Batch:** (parallel with #N, or solo)

---

## Objective
<!-- one-line goal - what the ticket asked for -->

## Root Cause
<!-- what was wrong and why. Include code flow trace or step-by-step
diagnosis. Capture the reasoning here while it is fresh. -->

## Fix Applied
<!-- what was changed and why. Reference specific functions, return paths,
CSS rules, etc. Include fix options considered if non-trivial. -->

## Tests Added
<!-- new test files, test count, what each test covers. Include sabotage
run results (tests fail with old code, pass with fix). -->

## Verification
| Check | Result |
|-------|--------|
| `npm run lint` | |
| `npm run test:unit` | |
| `npm run test:e2e` | |
| CI | |
| Submodule pointer | |

## Files Changed
| File | Change |
|------|--------|
| `<path>` | |

## Out of Scope
<!-- what was deliberately not changed and why. Callers left as-is,
pre-existing bugs noted, etc. -->

## Notes
<!-- anything noteworthy: turn-limit issues, worktree conflicts, batch
interactions, billing interruptions, etc. -->
EOF

echo "${REPORT}"
