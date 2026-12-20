# dev-agent-flow

Shared skills and subagents for AI coding agents (Claude Code and Codex).
The repository root is your tool's folder: `~/.claude` for Claude Code, `~/.codex` for Codex.
Claude Code uses the `.md` files in `agents/`, Codex uses the `.toml` files. Both use `skills/`.

## Install

Run this for each tool you use. `git clone` does not work because the folder is not empty:

```bash
cd ~/.claude   # Claude Code
# cd ~/.codex  # Codex
git init -b main
git remote add origin https://github.com/clean-software-consulting/dev-agent-flow.git
git fetch
git switch main
```

Codex also reads `~/.codex/skills/`, but marks it as deprecated in favor of `~/.agents/skills/`.
If a new version stops finding the skills, link each skill folder there.

The Codex agents expect the default folder, `~/.codex`. The Claude Code agents expect `~/.claude`.

## Update

In each folder where you installed it:

```bash
git pull --ff-only
```

## Warnings

- **Never run `git clean -x` in `~/.claude` or `~/.codex`.** It deletes your login, settings, history and memory.
- This repository is public. Do not add project names, accounts, internal rules or secrets.
- Everything on `main` is an instruction your agents follow. Review changes as you review code.

## What each project provides

- `docs/pr-rules.md`: accounts, branches, checks, reviews and merge rules. It wins over the shared skills.
- An **Acceptance specs** section in `AGENTS.md` or `CLAUDE.md`: spec folders, the dry-run command and the
  unused-step command.
