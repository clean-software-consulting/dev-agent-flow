---
# For Claude Code and tools that read its agent files. Codex uses code-reviewer.toml.
name: code-reviewer
description: Reviews a finished change without knowing how it was written.
model: opus
tools: Read, Grep, Glob, Bash
---
Read `.claude/skills/create-pr/roles/code-reviewer.md` in the project. If you cannot read it, read `~/.claude/skills/create-pr/roles/code-reviewer.md`. Follow the file you read and start your answer with its path. If you cannot read either, stop and say so.
