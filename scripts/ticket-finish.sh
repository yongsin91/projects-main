#!/usr/bin/env bash
# ticket-finish.sh - Push submodule branch, bump pointer, push docs.
# Usage: ticket-finish.sh REPO ISSUE_NUM KEBAB_SUMMARY PR_NUM
#
# Assumes cwd is the submodule worktree with changes on a fix branch.
set -euo pipefail

REPO="${1:?Usage: ticket-finish.sh REPO ISSUE_NUM KEBAB_SUMMARY PR_NUM}"
ISSUE_NUM="${2:?Usage: ticket-finish.sh REPO ISSUE_NUM KEBAB_SUMMARY PR_NUM}"
KEBAB_SUMMARY="${3:?Usage: ticket-finish.sh REPO ISSUE_NUM KEBAB_SUMMARY PR_NUM}"
PR_NUM="${4:?Usage: ticket-finish.sh REPO ISSUE_NUM KEBAB_SUMMARY PR_NUM}"

# Determine projects-main root: if cwd is a submodule, go up one level.
CWD_TOP="$(git rev-parse --show-toplevel 2>/dev/null || true)"
if [ -n "${CWD_TOP}" ] && [ "$(basename "${CWD_TOP}")" != "projects-main" ]; then
  PROJECTS_MAIN="$(dirname "${CWD_TOP}")"
else
  PROJECTS_MAIN="${CWD_TOP:-$(pwd)}"
fi

# 1. Push submodule branch
SUBMODULE_DIR="${CWD_TOP}"
if [ -n "${SUBMODULE_DIR}" ] && [ "$(basename "${SUBMODULE_DIR}")" != "projects-main" ]; then
  BRANCH="$(git -C "${SUBMODULE_DIR}" rev-parse --abbrev-ref HEAD)"
  echo ">> Pushing submodule branch '${BRANCH}'..."
  git -C "${SUBMODULE_DIR}" push origin "${BRANCH}"     || echo "   (push failed or already up-to-date - continuing)"
fi

# 2. Bump submodule pointer in projects-main
cd "${PROJECTS_MAIN}"
echo ">> Bumping submodule pointer for ${REPO}..."
git add "${REPO}"
if git diff --cached --quiet -- "${REPO}"; then
  echo "   (no submodule change to commit - pointer already up to date)"
else
  git commit -m "Bump ${REPO} submodule - fix #${ISSUE_NUM}"     || echo "   (commit failed or nothing to commit)"
fi
git push origin main   || { echo ">> Remote ahead - rebasing..."; git pull --rebase origin main && git push origin main; }

# 3. Push docs
DOC_PATH="docs/${REPO}/issue-${ISSUE_NUM}-${KEBAB_SUMMARY}"
echo ">> Pushing docs at ${DOC_PATH}..."
git add "${DOC_PATH}"
if git diff --cached --quiet -- "${DOC_PATH}"; then
  echo "   (no docs change to commit - already committed)"
else
  git commit -m "docs: add report for ${REPO} issue #${ISSUE_NUM}

PR #${PR_NUM}

- ${DOC_PATH}/report.md"     || echo "   (commit failed or nothing to commit)"
fi
git push origin main   || { echo ">> Remote ahead - rebasing..."; git pull --rebase origin main && git push origin main; }

echo ">> Done. Submodule pushed, pointer bumped, docs pushed."
