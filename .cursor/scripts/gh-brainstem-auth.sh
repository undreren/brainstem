#!/usr/bin/env bash
# Ensure `gh` uses BRAINSTEM_GITHUB_MCP_TOKEN (undreren), not the Cursor integration.
set -euo pipefail

EXPECTED_USER="${BRAINSTEM_GITHUB_USER:-undreren}"
REPO="${BRAINSTEM_GITHUB_REPO:-undreren/brainstem}"

if [[ -z "${BRAINSTEM_GITHUB_MCP_TOKEN:-}" ]]; then
  echo "gh-brainstem-auth: BRAINSTEM_GITHUB_MCP_TOKEN not set; skipping PAT login." >&2
  exit 0
fi

echo "$BRAINSTEM_GITHUB_MCP_TOKEN" | gh auth login --with-token

# Cursor may also be logged in; PAT login alone does not always make it active.
if gh auth status 2>&1 | grep -q "account ${EXPECTED_USER}"; then
  gh auth switch --user "$EXPECTED_USER" >/dev/null 2>&1 || true
fi

active="$(gh api user -q .login 2>/dev/null || true)"
if [[ "$active" != "$EXPECTED_USER" ]]; then
  echo "gh-brainstem-auth: expected active user '${EXPECTED_USER}', got '${active:-<none>}'." >&2
  gh auth status >&2 || true
  exit 1
fi

# Smoke-check repo access (labels need admin/maintain on fine-grained PAT).
if ! gh api "repos/${REPO}" -q .full_name >/dev/null 2>&1; then
  echo "gh-brainstem-auth: cannot access ${REPO} with ${EXPECTED_USER} token." >&2
  exit 1
fi

echo "gh-brainstem-auth: active user ${active}, repo ${REPO} reachable."
