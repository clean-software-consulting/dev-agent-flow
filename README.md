# dev-agent-flow

Shared skills and subagents for AI coding agents (Claude Code and Codex).
The repository root is meant to be `~/.claude`.

## Install

`git clone` does not work because `~/.claude` is not empty:

```bash
cd ~/.claude
git init -b main
git remote add origin https://github.com/clean-software-consulting/dev-agent-flow.git
git fetch
git switch main
```

Codex reads other folders, so link the files there (not tested yet):

```bash
mkdir -p ~/.agents/skills ~/.codex/agents
ln -s ~/.claude/skills/create-pr ~/.agents/skills/create-pr
ln -s ~/.claude/skills/create-issue ~/.agents/skills/create-issue
ln -s ~/.claude/codex/agents/*.toml ~/.codex/agents/
```

If you use another Claude Code config folder, link `skills/*` and `agents/*.md` there too.

## Update

```bash
cd ~/.claude && git pull --ff-only
```

## Warnings

- **Never run `git clean -x` in `~/.claude`.** It deletes your settings, history and memory.
- This repository is public. Do not add project names, accounts, internal rules or secrets.
- Everything on `main` is an instruction your agents follow. Review changes as you review code.

## What each project provides

- `docs/pr-rules.md`: accounts, branches, checks, reviews and merge rules. It wins over the shared skills.
- An **Acceptance specs** section in `AGENTS.md` or `CLAUDE.md`: spec folders, the dry-run command and the
  unused-step command.
