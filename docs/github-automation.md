# GitHub automation (cloud agents)

Cloud agents use a fine-grained PAT stored as a **runtime secret** in the Cursor dashboard.

**Default:** GitHub MCP tools. **`gh` CLI:** fallback when MCP is unavailable or a capability has no MCP equivalent (e.g. `blockedBy` GraphQL).

Repo: `undreren/brainstem`

## Secret

| Name | Type | Scopes (fine-grained, `brainstem` only) |
|------|------|-------------------------------------------|
| `BRAINSTEM_GITHUB_MCP_TOKEN` | Runtime secret | Metadata (read), Issues (R/W), Pull requests (R/W), Contents (R/W) |

Add under **Cloud Agents → Environments →** your environment **→ Secrets**.

After adding or rotating the secret, run **Update Existing Env** or **Start Fresh** so the VM picks it up.

## GitHub MCP (primary)

**Dashboard → Integrations & MCP** — add the hosted GitHub MCP server:

```json
{
  "mcpServers": {
    "github": {
      "url": "https://api.githubcopilot.com/mcp/",
      "headers": {
        "Authorization": "Bearer <BRAINSTEM_GITHUB_MCP_TOKEN>"
      }
    }
  }
}
```

Use the dashboard secret picker for the token value — do not commit it.

Enable toolsets: `issues`, `labels`, `pull_requests`, `repos`, `context`.

### MCP tool mapping

| Task | MCP tool | Notes |
|------|----------|-------|
| Read one issue | `issue_read` `method: get` | `owner`, `repo`, `issue_number` |
| Issue comments | `issue_read` `method: get_comments` | |
| Sub-issues / parent | `issue_read` `method: get_sub_issues` / `get_parent` | |
| Search issues | `search_issues` | `query` uses GitHub issue search syntax |
| List issues | `list_issues` | filter by `labels`, `state` |
| Create issue | `issue_write` `method: create` | `title`, `body`, `labels` |
| Update issue | `issue_write` `method: update` | `issue_number`, `body`, `labels`, `state` |
| Close issue | `issue_write` `method: update` | `state: closed`, `state_reason: completed` |
| Add comment | `add_issue_comment` | |
| Link sub-issue | `sub_issue_write` `method: add` | `issue_number` = parent |
| Create PR | `create_pull_request` or **ManagePullRequest** | Cursor tool is fine |
| Read PR / comments | `pull_request_read` | various `method` values |
| Blocker link (`blockedBy`) | — | **No MCP tool** — use `gh api graphql` fallback |

### Example: create issue

```json
{
  "method": "create",
  "owner": "undreren",
  "repo": "brainstem",
  "title": "BrainScript lexer: tokens and diagnostics",
  "body": "## Desired outcome\n\n...",
  "labels": ["enhancement", "status/captured", "area/brainscript", "area/runtime"]
}
```

### Example: update issue (refine)

```json
{
  "method": "update",
  "owner": "undreren",
  "repo": "brainstem",
  "issue_number": 7,
  "body": "## Desired outcome\n\n...",
  "labels": ["enhancement", "status/refined", "area/brainscript", "area/runtime"]
}
```

### Example: read issue

```json
{
  "method": "get",
  "owner": "undreren",
  "repo": "brainstem",
  "issue_number": 7
}
```

## gh CLI fallback

`.cursor/environment.json` runs [`.cursor/scripts/gh-brainstem-auth.sh`](../.cursor/scripts/gh-brainstem-auth.sh) on agent start. That script logs in with `BRAINSTEM_GITHUB_MCP_TOKEN`, **switches the active account to `undreren`**, and smoke-checks `undreren/brainstem` access.

Use `gh` when:

- GitHub MCP is not configured in the environment
- MCP returns permission errors (re-auth first — see below)
- You need GraphQL (`blockedBy` / `addBlockedBy`) with no MCP equivalent

### Cursor integration vs PAT

Cloud VMs often have **two** `gh` accounts: `cursor` (GitHub App integration) and `undreren` (fine-grained PAT). The integration token can create some issues but returns **403** for labels, `gh api user`, and other admin operations:

```text
HTTP 403: Resource not accessible by integration
```

**Before any `gh` mutating command**, ensure the PAT is active:

```bash
bash .cursor/scripts/gh-brainstem-auth.sh
gh api user -q .login   # must print: undreren
```

Verify:

```bash
gh auth status
gh issue list --repo undreren/brainstem --limit 5
```

## Local cache (optional)

Agents may snapshot issues for long sessions — not a backlog store:

```bash
mkdir -p .github-cache/issues
gh issue view <id> --repo undreren/brainstem > .github-cache/issues/<id>.md
```

Prefer `issue_read` for live data; cache only when useful for context size.
