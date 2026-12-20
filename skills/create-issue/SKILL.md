---
name: create-issue
description: Create a clear issue that an agent can implement and test, after searching open and closed issues for duplicates. Use when asked to open or write an issue, or to file a ticket.
---
# Create an issue

If the project has `docs/pr-rules.md` or issue rules in `AGENTS.md`, follow them; they win over this file.

**Language.** These instructions are in English, but your output is not necessarily. Write the issue (title, headings and text) in the
language the project uses for it: what its instructions say, otherwise what its existing issues and docs use.

1. **Search** open and closed issues with several terms (`gh issue list --state all --search`). A failed search
   does not mean there is no match. If an open issue covers it, propose completing that one.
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
4. Create it with no assignee, then report the link and the similar issues found.
