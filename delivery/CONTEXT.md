# Delivery

GitHub-backed implementation rituals for **brainstem** — one issue, one branch, one PR. **GitHub MCP** (see [`.cursor/mcp.json`](../.cursor/mcp.json)) for reads; **`gh` CLI** for mutating issue/PR commands in playbooks.

**Rules:** Mutating `gh` commands (issue edit, PR create, close) require the user in the loop unless they explicitly invoked a delivery playbook. Optional session cache: `.github-cache/` (gitignored). Conventions: [github-discovery.md](github-discovery.md).

## Folder structure

```text
delivery/
├── CONTEXT.md
└── github-discovery.md
```

## Contents

| Path | Description |
|------|-------------|
| [github-discovery.md](github-discovery.md) | Labels, branch naming, `gh` commands, CI gate for this repo. |

## Playbooks

| Title | Type | When to use | Example prompts |
|-------|------|-------------|-----------------|
| [Beast mode](.playbooks/beast-mode.mdc) | complex | Implement one refined GitHub issue end-to-end — branch, CI, PR, handoff, close on merge. | “implement #12” · “beast mode on issue 12” · “Let's go beast mode #12” |
| [Beast master](.playbooks/beast-master.mdc) | complex | Conductor: parallel beast-mode across worktrees/subagents; track PRs; resume on feedback. | “beast master #10 #11 #12” · “parallel implement these issues” · “merged #10, unblock the rest” |

Future playbooks (not yet): **capture-issue**, **refine-issue**.
