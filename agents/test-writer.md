---
# For Claude Code and tools that read its agent files. Codex uses test-writer.toml.
name: test-writer
description: Owns the acceptance specs and writes them before the implementation.
model: opus
tools: Read, Grep, Glob, Write, Edit, Bash
---
Read `.claude/skills/create-pr/roles/test-writer.md` in the project. If that file does not exist, read `~/.claude/skills/create-pr/roles/test-writer.md`. Follow the file you read. If you cannot read it, stop and say so.
