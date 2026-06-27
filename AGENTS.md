# Agents

How to **traverse** this repository: layered **`CONTEXT.md`** indexes, **`## Playbooks`** routing, and framework paths (`.…`). **Project- or area-specific rules** (scope, conventions, what belongs where) belong in each scope’s **`CONTEXT.md`**—in the **brief purpose** under the **`H1`**, including at **repo root**—and in **`.playbooks/`** at that scope. This file does not carry them.

---

## Session bootstrap

On the **first user message** in a conversation—including greetings—before replying:

1. **`read`** this file (`AGENTS.md`).
2. **`read`** repo-root [`CONTEXT.md`](CONTEXT.md).

Use real tool calls in the same turn. Do not narrate reads without invoking tools.

---

## Repository playbooks

A **playbook** is an `.mdc` file under a scope’s **`.playbooks/`** with YAML frontmatter **`type: simple`** or **`type: complex`**. Open playbooks **only** via **`## Playbooks`** rows in a `CONTEXT.md` you have already read for that scope, or via a path the user explicitly gave.

It is **not** a Cursor global skill, plugin skill, or procedure inferred from training data.

| Type | Behavior |
|------|----------|
| **simple** | Run **as-is**. Do **not** open or chain other repository playbooks from a simple playbook. |
| **complex** | When a step matches another playbook’s use case (same or another scope), **read and follow that playbook** instead of improvising. |

---

## Framework paths (`.` prefix)

Paths whose **folder or file name starts with `.`** are **framework** assets (scaffolding), not day-to-day domain content. Examples: **`.playbooks/`**, **`.templates/`**, **`.index.md`**.

| Rule | Applies to |
|------|------------|
| **Do not** list `.…` paths in **`## Folder structure`** or **`## Contents`**. | Every `CONTEXT.md` |
| **Do** list each playbook in **`## Playbooks`** only; **Title** links to `.playbooks/<name>.mdc`. | Scopes with `.playbooks/` |
| A folder named **`templates/`** (no leading `.`) is user-maintained and may appear in **Folder structure** / **Contents** when relevant. | Domain areas |

---

## Navigation

Use **`CONTEXT.md`** to find which folders matter.

When work touches a subtree:

- Descend via **Areas**, **Contents**, and **Folder structure**.
- **`read`** every **`CONTEXT.md`** on the path to the task—including **`## Playbooks`** when present.
- **`read`** the full **`CONTEXT.md`** for a scope before other work there, including **brief purpose** prose (project/area rules).

If the user names a path, or disk has an area missing from an ancestor **`CONTEXT.md`**, still **`read`** that area’s **`CONTEXT.md`**, do the work, and **update** ancestor indexes so they match disk again.

**Structural changes** (new top-level areas, index sync): update affected scope **`CONTEXT.md`** files and ancestors so indexes match disk; ask the user before destructive removal of an area.

If in doubt what to do next, notify the user.

---

## CONTEXT.md layout

Each **`CONTEXT.md`** follows this layout:

1. Scope **`H1`** (area name).
2. **Brief purpose** — prose under the title: what the area is for and any **project- or area-specific rules** agents must follow here (root included). Keep navigation tables below for structure only; do not put procedural steps in **Playbooks** rows.
3. **`## Folder structure`** — tree of **this scope only** (fenced ` ```text `). List direct children. **Never** expand a subfolder that has its own **`CONTEXT.md`** (leaf only). **Omit** `.…` framework paths.
4. **`## Contents`** — **Path**, **Description** for non-area targets (no child **`CONTEXT.md`**). Never row this file, child areas, or `.playbooks/*.mdc`. Omit if empty.
5. **`## Areas`** — **Title**, **Path**, **Role** for sub-areas only. Omit if empty.
6. **`## Playbooks`** — when `.playbooks/` exists: one row per `*.mdc`, **exactly once**. **Title** (link), **Type** (`simple` / `complex`, match frontmatter), **When to use**, **Example prompts** (max **four**, ` · ` separated). Routing only.

Playbook bodies live under **`.playbooks/`**; routing rows live in that scope’s **`CONTEXT.md`**. Ancestors **do not** list descendant playbooks.

Each child **area** appears once in the parent **`Areas`** table, never in **Contents**.

---

## Index maintenance

**`CONTEXT.md` files must match disk.** After renames, new areas, or playbook changes, update the affected scope’s **`CONTEXT.md`** in the same task, then ancestors when **Areas** / **Folder structure** / **Contents** change. Reconcile **`## Playbooks`** after playbook add/rename/remove.

| Ask the user first |
|-------------------|
| Destructive removal of an area or large navigation reshapes they did not request |

Before claiming what a file contains, **`read`** it in the same turn.
