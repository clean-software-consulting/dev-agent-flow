---
name: create-pr
description: Implement an issue and prepare its pull request, with independent plan and code reviews and acceptance specs written before the code. Use when asked to implement an issue, make a non-trivial change or open a pull request. Skip the flow for typos, renames and one-line fixes.
---
# Implement an issue and prepare the pull request

You orchestrate. Do not ask for approval at each step; stop only where this file says so.

**Project rules first.** If the project has `docs/pr-rules.md`, read it and follow it. It wins over this file.
Read the "Acceptance specs" section of `AGENTS.md` or `CLAUDE.md`. If it is missing, ask before writing specs.

**Language.** These instructions are in English, but your output is not necessarily. Reply to the user, and write each role's prompt, in the language of the
user's prompt. Write plans, specs, commits, the pull request and review comments in the language the project uses for
them: what its instructions say, otherwise what its existing code, docs, issues and commits use.

**Never merge unless the user asked for that in this conversation.**

## Account and authorization

- A request to implement an issue does not authorize merge. If the request is only to prepare,
  deliver the local changes and the commands, without publishing.
- Check the permission (`gh repo view OWNER/REPO --json viewerPermission`, and `gh auth status` for the scopes). Check
  the account with the same token that will write (`gh api user --jq .login`), because the active `gh` account may be
  another one. An API access error is a blocker, not a reason to switch accounts. Never expose tokens.
- To resume work on an issue, first check its assignee, branch, pull request and author, and worktree. If another
  session may be working on it, coordinate before editing.

## Worktree and branch

- Use one worktree per issue. Before creating it, check `git worktree list`, the branch, `git status --short` and the
  open pull requests. Reuse an existing worktree or branch of the issue only after confirming it is yours.
- Start a new branch from the up-to-date default branch of the remote. Do not switch the branch of the main checkout
  or discard changes.

## Parallel implementers

- If you split slices across implementer subagents, first list the shared files and subjects (contracts, migrations, common tests, lock files, shared
  types) and say who edits each one. Give every implementer the list of the others.
- With a messaging tool, each implementer announces the files it will edit, agrees before editing a shared one and
  releases them when done. Without it, an implementer does not edit another's file and reports the need instead.

## Roles

| Role | Prompt | It receives only |
|---|---|---|
| plan-reviewer | `roles/plan-reviewer.md` | The request and the plan |
| test-writer (owns the specs) | `roles/test-writer.md` | The request and the public interface |
| code-reviewer | `roles/code-reviewer.md` | The request and the `.feature` paths |

Each role runs as a subagent with an empty context. Never send your reasoning or why you think you are right.
Reviewers do not edit files or commit.
If the tool cannot run subagents, say so; do not report a review that did not happen.

## Decisions

List as **Assumptions** every choice that does not come from the issue, a decision record (ADR) or existing code.

- Product behaviour, business rules, data or anything hard to undo: **stop and ask**.
- A decision that contradicts an accepted ADR, or needs a new one: propose it and **stop**.
- Local technical choices: continue and record them in the pull request.

## Flow

1. Read the issue and the ADRs that apply. If a criterion cannot be checked or a needed decision is open, stop.
2. If the public interface is unclear, build a throwaway spike, then discard or rewrite it.
3. Write a plan: goal, design, edge cases, assumptions and the slices. A slice is a small change that works
   through all the layers it needs and can be tested on its own. For each one, give its public interface. Do not
   write scenarios.
4. Send the plan to `plan-reviewer`. Address every point or explain why not.
5. For each slice:
   a. `test-writer` writes the scenarios and step definitions and runs the dry-run.
   b. If commits are allowed, commit only the spec files (`test: acceptance spec for <slice>`); otherwise note
      their content hashes (`git hash-object`).
   c. Implement with TDD. You write and maintain the unit, component and end-to-end tests. Keep the existing
      ones passing, and change or delete one only when the requested behaviour changed it, listing it in the pull
      request. Never create, change or delete scenarios or step definitions.
   d. Done only when specs and tests pass **and** the spec files are unchanged since step b.
      If the interface or behaviour must change, send `test-writer` the new one, your request and the reason.
6. Send the request to `code-reviewer`. Address every point or explain why not. A second, new reviewer checks
   the fixes. At most three rounds, then ask the user.
7. Run the project's full checks and the unused-step check. If the change touches a critical user flow, also run
   its end-to-end tests, adding one for a new critical flow. The project says which flows are critical and how to
   run them. `test-writer` removes unused steps.
8. Prepare the pull request: what changed, why, how it was checked, decisions taken. Link the issue.

## Merge and cleanup

Only when the user asked you to merge.

1. Just before merging, check that the pull request is open with the right base, that CI passed on its current head
   commit and that every conversation is answered and resolved.
2. Merge only the reviewed commit (`gh pr merge N --match-head-commit SHA`), with squash or rebase as the project does.
3. Parallel pull requests are merged one at a time. After each merge, update the other branches of this flow: merge
   the base branch in, or, if the project uses rebase merges, rebase and push with `--force-with-lease`. Resolve
   conflicts, check the result and wait for CI. The new head commit is then the reviewed one.
4. If the merge fails, keep the branch. After confirming the pull request is merged (`gh pr view N --json state`) and
   any issue it closes is closed, remove only the worktree and branches that this flow created, and only if they have no
   uncommitted changes and no commits missing from the pull request.
5. Check off the completed acceptance criteria. What became a separate issue links to it.
