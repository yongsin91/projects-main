#!/usr/bin/env bash
# ticket-list.sh — List all open issues for a repo, sorted by priority then number.
# Usage: ticket-list.sh REPO
set -euo pipefail

REPO="${1:?Usage: ticket-list.sh REPO}"

curl -s "https://api.github.com/repos/yongsin91/${REPO}/issues?state=open&per_page=100" \
  | python3 -c '
import sys, json

PRIORITY_ORDER = ["P0-bug", "P1-logic", "P2-cleanup", "P3-ux", "P4-quality"]

def priority_rank(labels):
    names = [l["name"] for l in labels]
    for i, p in enumerate(PRIORITY_ORDER):
        if p in names:
            return i
    return len(PRIORITY_ORDER)  # no priority label → last

issues = json.load(sys.stdin)
issues = [i for i in issues if "pull_request" not in i]
issues.sort(key=lambda i: (priority_rank(i.get("labels", [])), i["number"]))

for i in issues:
    labels = ", ".join(l["name"] for l in i.get("labels", []))
    print(f"#{i[\"number\"]}: {i[\"title\"]} | {labels}")
'
