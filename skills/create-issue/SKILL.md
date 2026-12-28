---
name: create-issue
description: Create a clear issue that an agent can implement and test, after searching open and closed issues for duplicates. Use when asked to open or write an issue, or to file a ticket.
---
# Create an issue

If the project has `docs/pr-rules.md` or issue rules in `AGENTS.md`, follow them; they win over this file.

**Language.** These instructions are in English, but your output is not necessarily. Reply to the user in the language of their prompt.
Write the issue (title, headings and text) in the language the project uses for it: what its instructions say,
otherwise what its existing issues and docs use.

Before creating, check with the token that will create the issue that the account is the right one
(`gh api user --jq .login`) and can reach the repository (`gh repo view OWNER/REPO --json viewerPermission`, and
`gh auth status` for the scopes). `READ` is enough to open an issue in a public repository. An API access error is a
blocker, not a reason to switch accounts.

1. **Search** open and closed issues with more than one combination of terms (synonyms, module name, English and the
   repository's language): `gh issue list --state all --limit 100 --search`. If the limit is reached, refine the search
   or page through the API before concluding that nothing similar exists. If access or the search fails, fix it or
   report the blocker before creating anything. Read the description and comments of the candidates
   (`gh issue view N --comments`). If an open issue covers it, propose completing that one and edit it only after the user agrees. If you cite a closed one,
   explain what is still unsolved. If they are only related, create the new issue with links to them and say what it
   solves.
2. **Write:**
   - **Why:** the user's problem, in plain words, with an example.
   - **Acceptance criteria:** behaviour only, with concrete values. Process rules (reviews, screenshots, CI)
     stay in the project's definition of done.
   - **Checks for this issue:** only what is specific to this change.
   - **Edge cases** and **out of scope**.
   - **Owner decisions:** every open decision, declared. Never decide one silently. An open decision blocks
     the implementation.
3. **Clarity test:** a subagent with an empty context reads only the draft and lists what it would have to
   guess. Fix the draft or move the item to "Owner decisions".
4. Create it with no assignee, using the matching template in `.github/ISSUE_TEMPLATE` (if there is one) and only
   labels that exist (`gh label list`).
5. Report the link of the created or completed issue, the similar issues found and why you decided that way. If
   there are none, say so.
