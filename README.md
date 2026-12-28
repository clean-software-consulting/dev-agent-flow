# dev-agent-flow

Shared skills and subagents for AI coding agents (Claude Code and Codex).
The repository root is your tool's folder: `.claude` for Claude Code, `.codex` for Codex, in your home folder or in a project.
Claude Code uses the `.md` files in `agents/`, Codex uses the `.toml` files. Both use `skills/`.

## 1. Install into your home dir

Install in your home folder to use it in every project, or [in one project](#2-install-in-one-project).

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

The agents look for their instructions in the project first, then in the default folder, `~/.claude` or `~/.codex`.

## 2. Install in one project

Run these from the project root, which must be a git repository. Start your agent sessions there too.
The `exclude` lines add the install to `.git/info/exclude`, an ignore list that stays on your machine,
so each developer installs it for themselves.

Claude Code:

```bash
# Hide the install from the project's git, on your machine only
echo '.claude/' >> "$(git rev-parse --git-path info/exclude)"
mkdir -p .claude
git -C .claude init -b main
git -C .claude remote add origin https://github.com/clean-software-consulting/dev-agent-flow.git
git -C .claude fetch
git -C .claude switch main
```

Codex reads project agents from `.codex/agents/`, but project skills from `.agents/skills/`, so link the skills there:

```bash
printf '%s\n' '.codex/' '.agents/skills/create-issue' '.agents/skills/create-pr' '.agents/skills/review-prs' '.agents/skills/dependabot-prs' >> "$(git rev-parse --git-path info/exclude)"
mkdir -p .codex .agents/skills
git -C .codex init -b main
git -C .codex remote add origin https://github.com/clean-software-consulting/dev-agent-flow.git
git -C .codex fetch
git -C .codex switch main
ln -s ../../.codex/skills/create-issue ../../.codex/skills/create-pr ../../.codex/skills/review-prs ../../.codex/skills/dependabot-prs .agents/skills/
```

- If the project already has a file with the same name, `git switch` stops and overwrites nothing.
- Excluding `.claude/` or `.codex/` also hides new files you add there. Use `git add -f` to commit one.
- Do not also install it in your home folder: Claude Code would use the home copy of the skills and the project
  copy of the agents.

## 3. Usage

Start a new session after installing. In Claude Code, type `/` and the skill name. In Codex, type `$` and the skill name.
You can also just ask in plain words.

| Skill | What it does | Claude Code | Codex |
|---|---|---|---|
| `create-issue` | Writes an issue after searching for duplicates | `/create-issue users cannot reset their password` | `$create-issue users cannot reset their password` |
| `create-pr` | Implements an issue and prepares the pull request | `/create-pr implement issue 12 and open the PR` | `$create-pr implement issue 12 and open the PR` |
| `review-prs` | Waits for review requests sent to you, reviews each pull request, comments and approves; it never fixes or merges | `/review-prs` | `$review-prs` |
| `dependabot-prs` | Sorts Dependabot pull requests into security updates and version upgrades, checks that the ones you pick are compatible and merges those you confirm | `/dependabot-prs` | `$dependabot-prs` |

`create-pr` runs these agents for you. It pushes or merges only if you ask. You can also call one by name:

| Agent | What it does | Example |
|---|---|---|
| `plan-reviewer` | Reviews a plan before coding starts | `Use the plan-reviewer agent on this plan` |
| `test-writer` | Writes the acceptance specs before the code | `Use the test-writer agent for this request` |
| `code-reviewer` | Reviews a finished change | `Use the code-reviewer agent on my current branch` |

Claude Code also gets an `Explore` agent: a read-only code search on a cheaper model, which replaces the built-in one.

## 4. Update

In each folder where you installed it (`.claude` or `.codex`):

```bash
git pull --ff-only
```

## 5. Warnings

- **Never run `git clean -x` in `~/.claude` or `~/.codex`.** It deletes your login, settings, history and memory.
- In a project install, `git clean -x` in the project root deletes the `.agents/skills/` links, and with `-ff`
  the whole `.claude/` or `.codex/` install.
- This repository is public. Do not add project names, accounts, internal rules or secrets.
- The agents prefer a project's role files over your home ones. In a pull request or a repository you do not
  trust, check its `.claude/`, `.codex/` and `.agents/` folders before running them.
- Everything on `main` is an instruction your agents follow. Review changes as you review code.
- `code-reviewer` runs the tests of the change it reviews, so it runs that change's code with your credentials. It
  reads the diff first and asks before running a change to test or build configuration, install scripts, CI or hooks.
  It runs tests only against a local or test setup, without real tokens or secrets.
- `dependabot-prs` may install and run the new package versions, install scripts included, with your credentials.
  Reading the diff does not show what a package does.
- In Codex, `code-reviewer` runs in a read-only sandbox, so it cannot create worktrees and skips the test runs; its
  report says so.

## 6. What each project provides

- `docs/pr-rules.md`: accounts, branches, checks, reviews and merge rules. It wins over the shared skills.
- An **Acceptance specs** section in `AGENTS.md` or `CLAUDE.md`: spec folders, the dry-run command and the
  unused-step command.
