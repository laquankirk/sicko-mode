# Installing Omega into a project

Templates live in this skill's `assets/` folder. Install into the project the user is working in (its root, where `.claude/` lives or will live). Before writing anything, list the changes for the user; never overwrite an existing file — merge.

## 1. Agents
Copy the three agent files from `assets/agents/` into `<project>/.claude/agents/`:

| File | Model | Role |
|---|---|---|
| `omega-researcher.md` | Haiku | one research lane, sourced findings |
| `omega-builder.md` | Haiku | one implementation subtask within owned files |
| `omega-specialist.md` | Sonnet | escalations: failed-twice or harder subtasks |

If a file with the same name exists, show the difference and ask before replacing it.

They use the aliases `model: haiku` / `model: sonnet`, so they follow the latest versions. To pin, change to a full ID (e.g. `claude-haiku-5-5`).

To make the agents available in **every** project instead of one, the user can copy them to `~/.claude/agents/` — offer this, and only do it if they agree.

Adjust the builder's `tools` list if the project needs fewer powers (for example drop `Bash` in a repo where tests should only be run by the main session).

## 2. CLAUDE.md
Append the contents of `assets/claude-md-section.md` to `<project>/CLAUDE.md` (create the file if missing). If an Omega section is already there, update it in place rather than adding a second one.

## 3. Settings (optional — ask first)
`assets/settings.json` holds the recommended project settings:

| Key | Value | Effect |
|---|---|---|
| `model` | `claude-opus-5-5` | Opus 5.5 is the main (planner) model for this project |
| `effortLevel` | `xhigh` | Deep planning and verification. Accepts `low`, `medium`, `high`, `xhigh`. (`max` is only available via the `CLAUDE_CODE_EFFORT_LEVEL` env var or `/effort`.) Lower it to `high` if sessions feel slow or costly. |
| `env.CLAUDE_AUTOCOMPACT_PCT_OVERRIDE` | `"40"` | Compacts the conversation at 40% of the window, keeping the planner's context sharp. Use `"60"` for big tasks that need more history in view. |

Merge these keys into `<project>/.claude/settings.json` — keep every key already there, and if one of these keys already has a different value, ask which to keep. Put them in the **project** file, not `~/.claude/settings.json`: in the user file, `effortLevel` is ignored for 5.5-generation models.

Note: the docs don't explicitly confirm that the auto-compact env var is honored from a project settings file. If compaction doesn't seem to change, the user can set it in their shell instead: `export CLAUDE_AUTOCOMPACT_PCT_OVERRIDE=40`.

## 4. Confirm
Tell the user what was added and where, and that the new agents and settings take effect in the next session (or after `/agents` reloads them).
