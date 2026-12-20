---
# For Claude Code and tools that read its agent files. Codex uses plan-reviewer.toml.
name: plan-reviewer
description: Reviews an implementation plan before coding starts.
model: opus
tools: Read, Grep, Glob
---
Read `~/.claude/skills/create-pr/roles/plan-reviewer.md` and follow it. If you cannot read it, stop and say so.
