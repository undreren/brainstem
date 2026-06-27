# GitHub delivery discovery

Conventions for **`delivery/.playbooks/`** on **brainstem** (`undreren/brainstem`). GitHub MCP is **not** wired yet — use **`gh` CLI** only.

## Prerequisites

| Tool | Check |
|------|-------|
| GitHub CLI | `gh auth status` |
| Repo context | `gh repo view` from repo root |
| Base branch | `main` |
| Rust | `cd src && cargo test` (see [architecture/TESTING.md](../architecture/TESTING.md)) |

## Issue conventions

| Concept | GitHub mapping |
|---------|----------------|
| Issue id | `#<n>` |
| Refined gate | Label `refined` **and** `## Acceptance criteria` in body |
| In progress | Label `in-progress` (add when beast-mode starts) |
| Done | Close when PR merged (`Closes #n` in PR body or `gh issue close`) |
| Area labels | `runtime`, `brain-script`, `cli`, `proto`, `docs`, `testing` (optional scope hints) |

Bootstrap labels once per repo:

```bash
for spec in \
  'refined:Ready for implementation:0E8A16' \
  'in-progress:Active implementation:FBCA04' \
  'runtime:brain-core / braind / VM:1D76DB' \
  'brain-script:Parser / IR / privileges:B60205' \
  'cli:brain binary / UX:D93F0B' \
  'proto:gRPC / protobuf:5319E7' \
  'testing:Tests / fixtures:FEF2C0' \
  'docs:ICM / handover / research:0E8A16'; do
  IFS=: read -r name desc color <<< "$spec"
  gh label create "$name" --description "$desc" --color "$color" 2>/dev/null || true
done
```

## Local cache (optional)

```text
.github-cache/
├── issues/<n>.md
└── pr-comments/<pr>.md
```

Use for multi-step refine/edit sessions; beast-mode may call `gh issue view` directly.

## Branch and PR conventions

| Field | Rule |
|-------|------|
| Branch | `kba/issue<n>-<short-slug>` (kebab, ≤4 words from title) |
| Title | `<title> (#<n>)` |
| Body | Summary, test plan, `Closes #<n>` |
| Base | `main` |
| Scope | **One issue per PR** — no bundling |

## CI loop (beast-mode step 6)

Run from repo root until `justfile` lands; all Rust under `src/`:

```bash
cd src && cargo fmt --check
cd src && cargo clippy -- -D warnings
cd src && cargo test
```

When workspace and tooling are in place (see [architecture/TESTING.md](../architecture/TESTING.md)):

```bash
cd src && cargo nextest run --profile ci
buf lint proto
```

Add `brain check brainscript/examples/*.md` once the `brain` binary ships.

Fix failures → re-run. Do not open PR with red CI.

## Common `gh` commands

```bash
gh issue view <n> --json number,title,body,labels,state,url
gh issue edit <n> --add-label "in-progress"
gh issue edit <n> --remove-label "in-progress"

gh pr create --base main --head kba/issue<n>-<slug> \
  --title "<title> (#<n>)" \
  --body "$(cat <<'EOF'
## Summary
...

## Test plan
- [ ] cd src && cargo test
- [ ] ...

Closes #<n>
EOF
)"

gh pr view <pr> --comments
gh api repos/$(gh repo view --json nameWithOwner -q .nameWithOwner)/pulls/<pr>/comments

gh issue close <n> --comment "Resolved via PR #<pr>"
```

## Issue dependencies

Before parallel work (beast-master):

```bash
gh issue view <n> --json title,body
```

Read `Blocked by`, `Depends on`, task lists, or GitHub issue links in the body. Do not parallelize unresolved blockers within the same batch.

## Out of scope

- GitHub MCP server setup
- GitHub Projects v2 column automation
- Live Ollama in CI (`BRAIN_LIVE_OLLAMA=1` is manual only)
