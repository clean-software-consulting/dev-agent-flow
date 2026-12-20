---
# For Claude Code and tools that read its agent files. Codex uses code-reviewer.toml.
name: code-reviewer
description: Reviews a finished change without knowing how it was written.
model: opus
tools: Read, Grep, Glob, Bash
---
Read `~/.claude/skills/create-pr/roles/code-reviewer.md` and follow it. If you cannot read it, stop and say so.
