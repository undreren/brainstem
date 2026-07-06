---
name: vertical-slice-plan
description: Vertical-slice planning in Plan Mode — design context + sub-issue manifest for refined parent issues; grill-me before approval; conclude by creating GitHub sub-issues (one sub-issue = one scoped PR). Separate step before beast_master. Use when user mentions slice plan, vertical slice, plan vertical slice, or @vertical-slice-plan.
---

# Vertical slice planning (Plan Mode)

**Plan Mode only** — no source edits unless user exits Plan Mode. **Output = GitHub sub-issues**, not code. Implementation → **`beast_master`** → subagents run **`beast-mode`** per sub-issue.

Parents must be **`status/refined`** (`refine-backlog-item`) before planning.

GitHub API patterns → **`docs/github-automation.md`** (MCP primary, `gh` fallback).

## When to use

| Trigger | Scope |
|---------|-------|
| `plan vertical slice for #…` | One or more parent issues |
| Plan Mode + slice / vertical slice | Same |

**Not** beast master — planning is always explicit. After conclude → user runs **`beast_master`** on parent id(s).

## Rules

1. One plan per [template](#plan-template). Frontmatter todos **only** — 1:1 with manifest `ST-n` rows (count + order).
2. Clarify scope; search repo for similar features.
3. **`grill-me` mandatory** before approval.
4. **Every parent gets ≥1 sub-issue** — even tiny work. Parent is never implemented directly.
5. **Smallest meaningful PR** — soft single-area; avoid huge single-area diffs.

| Signal | Action |
|--------|--------|
| Vague Includes/Excludes | Diff-auditable |
| Too large for one sub-issue | Split same area |
| Stub needed | Excludes names fake surface + manifest row for cleanup |
| Deferred tests/docs | Name in Excludes |
| Cross-parent dep | `Blocks: ST-x` (hard `blockedBy` after create) |
| Preferential order | Prose only — not issue links |

## Areas (soft)

BrainScript · Runtime · braind · CLI · Proto · Ollama · Testkit · Docs. Tests bundled with the area they cover.

**Scope note:** brainstem focuses on **language and runtime**. ICM navigation, research notes, and infra (gateway, deployment) are out of scope unless the parent issue explicitly includes them.

## Plan sections

Plain language · crate boundaries · proto/gRPC touchpoints · CLI/daemon integration · test fixtures · [sub-issue manifest](#plan-template)

## Sub-issue manifest

Each row → one child issue → one PR. Title: **`Area: …`** (e.g. `BrainScript: lexer token stream`).

| Field | GitHub mapping |
|-------|----------------|
| **Goal, Includes, Excludes** | Issue body |
| **Verify** | `## Acceptance criteria` in body |
| **Blocks** | `ST-n` scratch ids → `blockedBy` link after create |
| **Parent** | GitHub sub-issue (`parent` link) |

Parent product AC unchanged — sub-issue AC = **Verify** (+ body detail). No parent AC fragment mapping.

## On approval (conclude)

1. User approves manifest.
2. For each `ST-n`: **`issue_write` `method: create`** as sub-issue → body + `status/refined` + area labels.
3. Link each child to parent via **`sub_issue_write` `method: add`**.
4. Map `ST-n` → `#id`; apply hard `blockedBy` from **Blocks** column (GraphQL fallback — no MCP tool).
5. Mark plan todos completed. Parent stays **`status/refined`** until **`beast_master`** starts first sub-issue.

**Primary — create sub-issue:**

```json
{
  "method": "create",
  "owner": "undreren",
  "repo": "brainstem",
  "title": "BrainScript: lexer token stream",
  "body": "<goal, includes, excludes, acceptance criteria>",
  "labels": ["enhancement", "area/brainscript", "status/refined"]
}
```

Then **`sub_issue_write`:**

```json
{
  "method": "add",
  "owner": "undreren",
  "repo": "brainstem",
  "issue_number": 7,
  "sub_issue_id": "<child-issue-node-id>"
}
```

**Fallback — `gh` CLI:**

```bash
gh issue create --repo undreren/brainstem \
  --title "BrainScript: lexer token stream" \
  --label "enhancement" --label "area/brainscript" --label "status/refined" \
  --body-file <path>
# Link sub-issue via GitHub UI or sub_issue_write / GraphQL
```

Do **not** implement code in this skill.

## Plan template

```markdown
# [Feature / batch name]

## Parents
- #… — [title]

## What we're building
**Out of scope:** …

## BrainScript
[Or **No planned changes.**]

## Runtime
[Or **No planned changes.**]

## braind
[Or **No planned changes.**]

## CLI
[Or **No planned changes.**]

## Proto
[Or **No planned changes.**]

## Integrations
[Or **No planned changes.**]

## Discovered work

## Sub-issue manifest

### ST-1. BrainScript: [short title]
**Parent:** #… · **Area:** BrainScript · **Blocks:** (none | ST-n, …)
**Goal:** · **Includes:** · **Excludes:** · **Verify:**

### ST-2. …
```

**Reference:** [examples/brainscript-lexer.md](examples/brainscript-lexer.md)
