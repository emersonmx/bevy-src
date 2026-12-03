# AGENTS.md

This file provides guidance to AI coding agents when working with code in this
repository.

## Purpose

Local copies of the Bevy engine source, one per version, indexed with CodeGraph
and used as reference while developing Bevy projects. See `README.md` for usage,
including how a Bevy project points at its version. Don't assume a fixed
location for this repository, nor anything else about the developer's
environment.

This repository tracks only the management files. The Bevy checkouts (`main/`,
`v<version>/`) are gitignored, separate repositories: never modify them.

## Layout

- `main/` is a non-bare clone of bevyengine/bevy and every `v<version>/` is a
  git worktree of it, detached at tag `v<version>`. Not bare on purpose: some
  git clients (e.g. lazygit) handle bare repos poorly.
- Worktrees share `main/.git`: run worktree operations via `git -C main ...`.
- The `main/` directory makes `main` an ambiguous revision in this repository:
  use `refs/heads/main` or end with `--` (e.g. `git diff main --`).

## Development

- Recipes: `justfile` (`just --list`).
- Formatting: `.editorconfig` and `.prettierrc`; `just format` applies it.
- Checks: `just check` before committing; `.githooks/pre-commit` (enabled by
  `just setup`) runs them on staged changes.

## Querying the Bevy source

Query the version the calling project uses, not `main/`: `codegraph explore`
from inside its directory, or the CodeGraph MCP tool with `projectPath` set to
it. After updating `main/`, re-sync its index with `just tools main`.
