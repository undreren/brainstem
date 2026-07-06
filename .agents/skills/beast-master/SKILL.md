---
name: beast_master
description: Orchestrates beast-mode subagents per slice-plan sub-issue — dependency graph gate, parallel worktrees, merge-driven unblock. Requires parent issues with GitHub child sub-issues from vertical-slice-plan. Use when user hands parent #ids after planning, wants parallel implementation, or mentions beast_master / beast master.
---

# Beast master

Conductor skill. **After `vertical-slice-plan`.** Subagents run **`beast-mode`** steps 1–8 on **sub-issues**; BM owns 9–11 (resolution). Step detail → **`beast-mode`**.

Index: GitHub MCP patterns in **`docs/github-automation.md`**. Planning → **`vertical-slice-plan`**.

## Prerequisite

Parent issue must have **≥1 child sub-issue** (slice planning). **No children → stop.** State clearly: parent not ready — run vertical slice planning first.

Detect children — **primary `issue_read` `method: get_sub_issues`**; fallback GraphQL:

```bash
gh api graphql -f query='
query($owner:String!,$repo:String!,$n:Int!) {
  repository(owner:$owner,name:$repo) {
    issue(number:$n) {
      number title state
      subIssues(first:50){nodes{number title state labels{nodes{name}}}}
    }
  }
}' -f owner=undreren -f repo=brainstem -F n=<parent-id>
```

## When to use

| Trigger | Role |
|---------|------|
| Parent `#id`(s) after slice planning | Conductor |
| User confirms merge on in-flight **sub-issue** | Conductor |
| Feedback / PR fixes on in-flight sub-issue | Conductor → resume subagent |
| Single sub-issue in isolated worktree | Subagent (via Task) |

## Conductor workflow

| Step | Action |
|------|--------|
| 1 | Load parents (`issue_read` + GraphQL for `blockedBy`); load children + blockers |
| 2 | **Readiness** — any parent without sub-issues → report + **stop** |
| 3 | **Dependency graph** — unblocked sub-issues = no open `blockedBy` blockers in scope → parallel groups → **user accepts before any Task** |
| 4 | First launch on a parent → `issue_write` update: add `status/in-progress`, remove `status/refined` (if still refined) |
| 5 | Per unblocked **sub-issue**: worktree + launch subagent |
| 6 | Registry: sub-issue `#id` ↔ subagent id ↔ worktree ↔ branch ↔ PR URL |
| 7 | Handoff — report PR URLs; **do not** close issues |
| 8 | On user signal | Feedback |
| 9 | On `merged` for sub-issue | remove worktree → close **sub-issue** → re-evaluate graph → launch newly unblocked |
| 10 | All children closed + user confirms | close **parent** |

### Parallelism rule

Launch subagents in parallel only when the sub-issue has **no unresolved `blockedBy`** from another open sub-issue in scope.

### Worktree (before subagent dev/CI)

From main repo checkout (parent cwd); `<id>` = **sub-issue** number:

```bash
git fetch origin main
git worktree add -b cursor/issue-<id>-<slug>-afc0 ../brainstem-wt-<id> origin/main
```

No secrets copy step unless local config files are added later.

### Remove worktree (after merge confirmed)

```bash
git worktree remove ../brainstem-wt-<id>
git branch -d cursor/issue-<id>-<slug>-afc0   # if fully merged
```

### Launch subagent

Task `generalPurpose` (or `best-of-n-runner` when isolation needed). Prompt must include:

- **Sub-issue** `#id`; worktree absolute path as cwd
- Run **`beast-mode`** steps **1–8** only; **no step 11**
- CI: `cd src && cargo fmt --check && cargo clippy -- -D warnings && cargo test` (or `just check` if present)
- Return: `#id`, branch, PR URL

## Feedback routing (BM step 8–9)

| User signal | Action |
|-------------|--------|
| `changes` / `pr-comments` / fix request | **Task resume** — subagent **`beast-mode`** step 10 |
| `merged` on sub-issue `#id` | Remove worktree → `issue_write` close sub-issue → step 9 |
| `merged` on parent (all children done) | `issue_write` close parent |

PR comments fetch → **`beast-mode`** step 10.

## Subagent scope

| Do | Don't |
|----|-------|
| **`beast-mode`** 1–8 on **sub-issue** in worktree | Step 9 handoff (BM) |
| Step 10 when resumed | Step 11 / close (BM on merge) |
| One **sub-issue** per worktree | Implement parent directly |
| | Start next sub-issue without BM |

## Issue linking

| Concept | GitHub |
|---------|--------|
| Parent issue | Epic / feature issue |
| Child sub-issue | Sub-issue (`parent` link) |
| Hard dependency | `blockedBy` / `blocking` |
| Ready / active / done | `status/refined` / `status/in-progress` / closed |

Create sub-issues and blockers during **`vertical-slice-plan`**, not here.

## Out of scope

| Rule | |
|------|--|
| Vertical slice planning | **`vertical-slice-plan`** |
| Solo **`beast-mode`** on a lone sub-issue | still valid |
| Auto-merge PRs | |
| Product features | |
