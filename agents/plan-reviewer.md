---
# For Claude Code and tools that read its agent files. Codex uses plan-reviewer.toml.
name: plan-reviewer
description: Reviews an implementation plan before coding starts.
model: opus
tools: Read, Grep, Glob
---
Read `.claude/skills/create-pr/roles/plan-reviewer.md` in the project. If you cannot read it, read `~/.claude/skills/create-pr/roles/plan-reviewer.md`. Follow the file you read and start your answer with its path. If you cannot read either, stop and say so.
