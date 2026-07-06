---
name: beast-mode
description: End-to-end sub-issue implementation — refine gate, in-progress, branch, implement, CI loop, PR, link issue. One sub-issue → one branch → one PR. Solo or beast_master subagent (steps 1–8 only under BM). Use when user says "Let's implement #id", "implement <issue>", "beast mode on #id", or similar.
---

# Beast mode

One **sub-issue** → one branch → one PR. Solo: agent closes the issue on merge confirm. Under **`beast_master`**: steps 1–8 only; BM closes on merge.

Index: GitHub MCP patterns in **`docs/github-automation.md`** (`issue_read`, `issue_write`; `gh` fallback). Parent refine → **`refine-backlog-item`**. Slice breakdown → **`vertical-slice-plan`**.

## Status labels

| Label | Meaning |
|-------|---------|
| `status/refined` | Ready — description + acceptance criteria complete |
| `status/in-progress` | Actively being implemented |
| *(none + closed)* | Done — issue closed on merge |

## When to use

| Trigger | Action |
|---------|--------|
| `Let's implement #<id>` | Start ritual (expect **sub-issue** when part of slice flow) |
| `implement <id>` / `beast mode #<id>` | Start ritual |
| Subagent under **`beast_master`** | Steps 1–8; handoff at 9 |

## Steps

| Step | Phase | Skip when | Next |
|------|-------|-----------|------|
| 1 | Load issue | | 2 |
| 2 | Refine gate | slice sub-issue: refined + AC | 3 |
| 3 | Mark in-progress | | 4 |
| 4 | Branch from main | | 5 |
| 5 | Implement | | 6 |
| 6 | CI loop | no code changed | 7 |
| 7 | Commit & push | | 8 |
| 8 | PR | PR already exists | 10 |
| 9 | Handoff — **stop** | under BM always | 10 |
| 10 | Feedback | | per type → 6 or 11 |
| 11 | Close issue | under BM (BM closes) | done |

## Step detail

### 1. Load issue

**Primary — GitHub MCP:**

- `issue_read` `method: get` — issue body, labels, state
- `issue_read` `method: get_parent` — parent context for sub-issues
- `issue_read` `method: get_sub_issues` — children when inspecting parents

**Fallback — `gh` CLI + GraphQL** (dependencies / `blockedBy`):

```bash
gh issue view <id> --repo undreren/brainstem --json number,title,body,state,labels,url,parent
gh api graphql -f query='
query($owner:String!,$repo:String!,$n:Int!) {
  repository(owner:$owner,name:$repo) {
    issue(number:$n) {
      number title body state
      labels(first:20){nodes{name}}
      parent{number title}
      subIssues(first:50){nodes{number title state}}
      blockedBy(first:20){nodes{number state}}
      blocking(first:20){nodes{number state}}
    }
  }
}' -f owner=undreren -f repo=brainstem -F n=<id>
```

| Read | |
|------|--|
| `issue_read` response | Description + acceptance criteria (live) |
| Parent issue | Product context if needed |
| Linked Cursor plan | If referenced in issue body |

### 2. Refine gate

| Issue | Check | If fail |
|-------|-------|---------|
| **Sub-issue** (child from slice plan) | `status/refined` + acceptance criteria in body | Should not happen — re-run **`vertical-slice-plan`** |
| **Top-level** (solo / no parent slice) | `status/refined` + acceptance criteria | **`refine-backlog-item`** |

Parents with sub-issues are **not** beast-mode targets in the BM flow.

### 3. Mark in-progress

**Primary — `issue_write` `method: update`:**

```json
{
  "method": "update",
  "owner": "undreren",
  "repo": "brainstem",
  "issue_number": 8,
  "labels": ["enhancement", "status/in-progress", "area/brainscript", "area/testkit"]
}
```

(Set full label list — include `status/in-progress`, omit `status/refined`.)

**Fallback:**

```bash
gh issue edit <id> --repo undreren/brainstem \
  --remove-label "status/refined" --add-label "status/in-progress"
```

Sub-issue only — parent in-progress is set by **`beast_master`** on first sub-issue launch.

### 4. Branch from main

```bash
git fetch origin main && git checkout main && git pull origin main
git checkout -b cursor/issue-<id>-<short-slug>-afc0
```

| Rule | |
|------|--|
| Slug | kebab from sub-issue title (≤4 words) |
| Suffix | Always `-afc0` per repo branch policy |

### 5. Implement

| Rule | |
|------|--|
| Scope | Sub-issue body + acceptance criteria only |
| Stack | **Rust** under `src/` — see [architecture/SRC-LAYOUT.md](../../../architecture/SRC-LAYOUT.md) and [design/HANDOVER.md](../../../design/HANDOVER.md). ICM docs at repo root are navigation only. |
| Code root | All Rust lives in `src/` — `cd src` before cargo commands |

### 6. CI loop (repeat until pass)

```bash
cd src && cargo fmt --check && cargo clippy -- -D warnings && cargo test
```

If a `justfile` exists with a `check` target, prefer `just check` from `src/`.

| Gate | Requirement |
|------|-------------|
| fmt / clippy / test | All green |
| Coverage | Add tests for changed behavior per [architecture/TESTING.md](../../../architecture/TESTING.md) |

#### Token-efficient CI

| Layer | Rule |
|-------|------|
| **1. Shell stdout** | Use concise pass/fail summary; avoid re-reading full build logs |
| **2. Fix** | Address the first reported failure, re-run |
| **3. Logs** | Full verbose output is human/debug only — don't ingest repeatedly in loops |

#### CI worker (solo escalation)

| When | Action |
|------|--------|
| Under **`beast_master`** | **Skip** — subagent session already isolated |
| Solo, first CI pass | Parent may run step 6 inline |
| Solo, CI fails or context fat | **Task** `generalPurpose` **CI worker** — fix→repeat until green |

Worker prompt must include: sub-issue `#<id>`, repo/worktree cwd, run fmt/clippy/test until pass, commit `test: CI fixes (#<id>)` when green.

Worker returns:

```text
status: green | blocked
rounds: <n>
final_sha: <sha>
summary: <one paragraph>
blocked_reason: ...  # if blocked
```

Parent: read handoff only — optional `git diff <impl_sha>..HEAD` to reject counter-productive CI fixes. If reject → fix, new impl commit, spawn new worker.

Do not proceed with red CI.

### 7. Commit & push

| Rule | |
|------|--|
| Commits | One (or minimal logical); message references `#<id>` |
| When OK | beast-mode invocation = commit OK; else user must ask |

```bash
git push -u origin cursor/issue-<id>-<short-slug>-afc0
```

### 8. PR

**Primary — ManagePullRequest** `create_pr`, or GitHub MCP `create_pull_request`.

**Fallback:**

```bash
gh pr create --repo undreren/brainstem \
  --base main \
  --head cursor/issue-<id>-<short-slug>-afc0 \
  --title "<title> (#<id>)" \
  --body "$(cat <<'EOF'
## Summary
<what changed>

## Test plan
- [ ] cd src && cargo fmt --check && cargo clippy -- -D warnings && cargo test
- [ ] <manual checks from acceptance criteria>

Closes #<id>
EOF
)"
```

Link PR to **sub-issue** only (`Closes #<id>` in body).

### 9. Handoff — **stop**

| Do | Don't |
|----|-------|
| Report PR URL | Close issue (BM or solo step 11) |
| | Start next sub-issue |

User: manual test → review → merge → tell BM (or confirm for solo).

### 10. Feedback

Wait on user. Resume with PR URL if unknown.

| Type | User signal | Action |
|------|-------------|--------|
| `changes` | asks for specific changes | fix → step 6 |
| `pr-comments` | asks to fix PR comments | fetch → fix → step 6 |
| `merged` | confirms PR merged (solo only) | step 11 |

`pr-comments` fetch:

**Primary — `pull_request_read`** (`method: get_comments`, `get_review_comments`).

**Fallback:**

```bash
gh pr view <pr-url> --comments
gh api repos/undreren/brainstem/pulls/<pr-number>/comments
```

Or use **ManagePullRequest** / review tools when available.

### 11. Close issue (solo only)

**Primary — `issue_write` `method: update`:**

```json
{
  "method": "update",
  "owner": "undreren",
  "repo": "brainstem",
  "issue_number": 8,
  "state": "closed",
  "state_reason": "completed",
  "labels": ["enhancement", "area/brainscript", "area/testkit"]
}
```

(Omit `status/in-progress` from final labels.)

**Fallback:**

```bash
gh issue close <id> --repo undreren/brainstem --reason completed
gh issue edit <id> --repo undreren/brainstem --remove-label "status/in-progress"
```

Under **`beast_master`**: skip — user tells BM `merged`; BM closes sub-issue.

| Also | |
|------|--|
| Cursor plan todo | mark `completed` if one exists for this sub-issue |

## Out of scope

| Rule | |
|------|--|
| Parent implementation | use sub-issues + **`beast_master`** |
| Next sub-issue | BM queue (unless solo) |
| Close under BM | BM on merge confirmation |
| PR scope | one sub-issue per PR — no bundling |
