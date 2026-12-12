#!/usr/bin/env bash
# ticket-report.sh - Create docs folder and write report skeleton with header pre-filled.
# Usage: ticket-report.sh REPO ISSUE_NUM KEBAB_SUMMARY
#
# All GitHub fetching, parsing, and file writing happen in a single python3
# call so issue titles containing spaces (or any other shell-problematic
# characters) never pass through bash read/heredoc/command-substitution.
set -euo pipefail

REPO="${1:?Usage: ticket-report.sh REPO ISSUE_NUM KEBAB_SUMMARY}"
ISSUE_NUM="${2:?Usage: ticket-report.sh REPO ISSUE_NUM KEBAB_SUMMARY}"
KEBAB_SUMMARY="${3:?Usage: ticket-report.sh REPO ISSUE_NUM KEBAB_SUMMARY}"

python3 - "$REPO" "$ISSUE_NUM" "$KEBAB_SUMMARY" <<'PYEOF'
import json, os, sys, urllib.request
from datetime import date

repo, issue_num, kebab = sys.argv[1], sys.argv[2], sys.argv[3]
base = f"https://api.github.com/repos/yongsin91/{repo}"

with urllib.request.urlopen(f"{base}/issues/{issue_num}") as r:
    issue = json.load(r)

labels = [l["name"] for l in issue.get("labels", [])]
mapping = {
    "P0-bug": "Critical bugs",
    "P1-logic": "Logic / architecture bugs",
    "P2-cleanup": "Dead code, architecture cleanup",
    "P3-ux": "UX improvements",
    "P4-quality": "Code quality, linting, style",
}
prio_label = "none"
prio_cat = ""
for l in labels:
    if l in mapping:
        prio_label = l
        prio_cat = mapping[l]
        break

title = issue["title"].replace("\n", " ")
today = date.today().isoformat()
priority = f"{prio_label} ({prio_cat})" if prio_cat else prio_label

doc_dir = os.path.join("docs", repo, f"issue-{issue_num}-{kebab}")
os.makedirs(doc_dir, exist_ok=True)
report = os.path.join(doc_dir, "report.md")

report_body = f"""# Report: Issue #{issue_num} - {title}

- **Repo:** [yongsin91/{repo}](https://github.com/yongsin91/{repo})
- **Ticket:** [Issue #{issue_num}](https://github.com/yongsin91/{repo}/issues/{issue_num})
- **Priority:** {priority}
- **PR:** [PR #NUM](https://github.com/yongsin91/{repo}/pull/NUM) - STATUS (DATE)
- **Date:** {today}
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
"""

with open(report, "w") as f:
    f.write(report_body)

print(report)
PYEOF
