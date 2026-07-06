---
name: capture-backlog-item
description: Capture a thin GitHub backlog issue — draft title, type, area labels, desired-outcome blurb; user approves; then GitHub MCP issue_write (create). Use when the user describes a feature/bug idea, asks to capture backlog work, or runs /capture.
---

# Capture backlog item

Thin GitHub issue. **Mutating commands only after user approves the draft.**

Refine follow-up → **`refine-backlog-item`**.

GitHub API patterns → **`docs/github-automation.md`** (MCP primary, `gh` fallback).

## When to use

| Trigger | Action |
|---------|--------|
| User describes feature/bug idea | **Offer** capture — never start without consent |
| User asks to capture / `/capture` | Start ritual |

## Draft (approval required)

| Field | Required |
|-------|----------|
| Title | Yes |
| Type | `enhancement` or `bug` |
| Area | One or more: `area/brainscript` · `area/runtime` · `area/braind` · `area/cli` · `area/proto` · `area/ollama` · `area/testkit` · `area/docs` |
| Description | `## Desired outcome` + 2–5 sentence blurb |

No acceptance criteria at capture.

Present as a field table → user approves → create.

**Example draft**

| Field | Value |
|-------|-------|
| Title | BrainScript lexer: token stream and span diagnostics |
| Type | `enhancement` |
| Area | `area/brainscript`, `area/testkit` |
| Description | ## Desired outcome — A lexer for the BrainScript v1 subset produces a token stream with source spans and miette-style diagnostics, so the parser and `brain check` can report compile errors with line/column. |

## Create (after approval)

**Primary — GitHub MCP `issue_write`:**

```json
{
  "method": "create",
  "owner": "undreren",
  "repo": "brainstem",
  "title": "BrainScript lexer: token stream and span diagnostics",
  "body": "## Desired outcome\n\nA lexer for the BrainScript v1 subset produces a token stream with source spans and miette-style diagnostics, so the parser and `brain check` can report compile errors with line/column.",
  "labels": ["enhancement", "status/captured", "area/brainscript", "area/testkit"]
}
```

**Fallback — `gh` CLI** (MCP unavailable):

```bash
gh issue create --repo undreren/brainstem \
  --title "BrainScript lexer: token stream and span diagnostics" \
  --label "enhancement" --label "status/captured" \
  --label "area/brainscript" --label "area/testkit" \
  --body "$(cat <<'EOF'
## Desired outcome

A lexer for the BrainScript v1 subset produces a token stream with source spans and
miette-style diagnostics, so the parser and `brain check` can report compile errors
with line/column.
EOF
)"
```

Optional local snapshot (fallback path only — prefer `issue_read` for live data):

```bash
mkdir -p .github-cache/issues
gh issue view <id> --repo undreren/brainstem > .github-cache/issues/<id>.md
```

## Create error recovery

If create errors after partial success, **do not blind-retry create** (duplicates issues).

1. **MCP:** `search_issues` with `query: "repo:undreren/brainstem is:issue <exact title>"`
2. **Fallback:** `gh issue list --repo undreren/brainstem --search "in:title <exact draft title>" --state all`
3. Match found → adopt that `#id`; `issue_write` update (or `gh issue edit`) for missing description/labels
4. No match → create once

## After capture

May **offer** **`refine-backlog-item`** — user must accept.
