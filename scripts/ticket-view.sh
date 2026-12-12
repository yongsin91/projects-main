#!/usr/bin/env bash
# ticket-view.sh — Print full issue body plus comment bodies.
# Usage: ticket-view.sh REPO ISSUE_NUM
set -euo pipefail

REPO="${1:?Usage: ticket-view.sh REPO ISSUE_NUM}"
ISSUE_NUM="${2:?Usage: ticket-view.sh REPO ISSUE_NUM}"
BASE="https://api.github.com/repos/yongsin91/${REPO}"

# --- Issue ---
curl -s "${BASE}/issues/${ISSUE_NUM}" | python3 -c '
import sys, json

i = json.load(sys.stdin)
labels = ", ".join(l["name"] for l in i.get("labels", []))
print(f"Title:  {i[\"title\"]}")
print(f"State:  {i[\"state\"]}")
print(f"Labels: {labels}")
print()
print("--- Body ---")
print(i.get("body") or "(no body)")
'

# --- Comments ---
echo
curl -s "${BASE}/issues/${ISSUE_NUM}/comments" | python3 -c '
import sys, json

comments = json.load(sys.stdin)
if not comments:
    print("(no comments)")
for c in comments:
    user = c["user"]["login"]
    print(f"--- Comment by {user} ---")
    print(c.get("body") or "(no body)")
    print()
'
