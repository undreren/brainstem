---
name: refine-backlog-item
description: Refine an existing GitHub backlog issue — grill-me, description + acceptance criteria templates, blocker/deferral links, status/refined when complete. Use after capture, when user asks to refine, provides #id/keywords, or runs /refine.
---

# Refine backlog item

Enrich an **existing** issue before slice planning or implementation. Agent pulls, grills, drafts in chat, pushes with user approval.

Grill pattern → **`grill-me`**.

GitHub API patterns → **`docs/github-automation.md`** (MCP primary, `gh` fallback).

## When to use

| Trigger | Action |
|---------|--------|
| Post-capture | **Offer** refine — user accepts |
| User asks refine / `#id` / keywords / `/refine` | Start ritual |
| Multiple title matches | `search_issues` (or `gh issue list --search`) → user picks |

## Identify issue

**Primary — GitHub MCP:**

- `issue_read` `method: get` — `owner`, `repo`, `issue_number`
- `search_issues` — `query: "repo:undreren/brainstem is:issue lexer"`

**Fallback — `gh` CLI:**

```bash
gh issue view <id> --repo undreren/brainstem --json number,title,body,state,labels,url
gh issue list --repo undreren/brainstem --search "lexer" --state open --json number,title
```

## Process

1. Read existing issue (+ parent/links if any) via `issue_read`.
2. **Grill-me from start** — one decision per turn until checklist complete.
3. Present **full draft** (body + acceptance criteria + labels + Decisions & follow-ups).
4. User approves → push.

## Templates

### Issue body

```markdown
## Desired outcome
<One short paragraph.>

## Context
<Dependencies, related work, constraints — no "why now".>

## Scope
<In-scope bullets or prose.>

## Out of scope
<Explicit non-goals.>

## Decisions & follow-ups
**Blocking** (must close before refined):
- #… — <decision needed>

**Deferred** (non-blocking):
- #… — <what was deferred>
```

Omit empty sections. Capture blurb seeds **Desired outcome**.

### Acceptance criteria

Separate `## Acceptance criteria` section at the **end** of the issue body.

```markdown
## Acceptance criteria

### BrainScript (if applicable)
- [ ] ...

### Runtime (if applicable)
- [ ] ...

### braind (if applicable)
- [ ] ...

### CLI (if applicable)
- [ ] ...

### Proto (if applicable)
- [ ] ...

### Ollama (if applicable)
- [ ] ...

### Testkit (if applicable)
- [ ] ...

### Other
- [ ] ...
```

Omit empty subsections.

## Blockers vs deferrables

| Kind | Child issue | Link | Refined? |
|------|-------------|------|----------|
| **Blocking** | New issue | `blockedBy` (blocker blocks parent) | **No** until resolved in-session |
| **Deferred** | New issue | cross-reference in body only | **Yes** |

Each child: draft (title + one-liner) → user approves → `issue_write` create → link → document `#id` in **Decisions & follow-ups**.

Create blocker link — **no MCP tool**; use GraphQL fallback:

```bash
gh api graphql -f query='
mutation($repo:ID!,$blocker:ID!,$blocked:ID!) {
  addBlockedBy(input:{repositoryId:$repo,issueId:$blocked,blockingIssueId:$blocker}) {
    clientMutationId
  }
}' -f repo=<repo-node-id> -f blocker=<blocker-node-id> -f blocked=<parent-node-id>
```

Early exit with open blockers: push content, create blocker issues + links, **do not** add `status/refined`.

## Push (after approval)

**Primary — GitHub MCP `issue_write`:**

```json
{
  "method": "update",
  "owner": "undreren",
  "repo": "brainstem",
  "issue_number": 7,
  "body": "<full refined body>",
  "labels": ["enhancement", "status/refined", "area/brainscript"]
}
```

Remove `status/captured` by setting labels to the final set (include `status/refined`, omit `status/captured`).

Omit `status/refined` in labels when blockers remain.

**Fallback — `gh` CLI:**

```bash
gh issue edit <id> --repo undreren/brainstem \
  --body-file <path> \
  --add-label "status/refined" \
  --remove-label "status/captured" \
  --add-label "area/brainscript"   # confirm area labels as needed
```

## Done

| Gate | Requirement |
|------|-------------|
| Content | Body + acceptance criteria per templates; area labels confirmed |
| Blockers | None open — or early exit without `status/refined` |
| Status | `status/refined` when complete |
