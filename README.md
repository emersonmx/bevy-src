# bevy-src

Local copies of the [Bevy](https://github.com/bevyengine/bevy) engine source,
one per version, kept as reference while developing Bevy projects. Each version
is indexed with CodeGraph so AI coding agents can look up the exact Bevy API a
project depends on.

This repository only tracks the management files. The Bevy checkouts are ignored
and live next to them.

## Requirements

- `git`
- [`just`](https://github.com/casey/just)
- `bash` (recipe bodies)
- `codegraph`
- `npx` (Node.js), for formatting
- `gitleaks`, for secret scanning

## Setup

```sh
git clone https://github.com/emersonmx/bevy-src.git
cd bevy-src
just setup   # enable the git hooks and clone Bevy into main/
```

## Usage

```sh
just versions        # list released versions, * marks installed ones
just add X.Y.Z      # add vX.Y.Z/ and index it
just tools vX.Y.Z   # re-sync a checkout's CodeGraph index
just remove X.Y.Z   # remove vX.Y.Z/
```

Run `just --list` for every recipe, including the development ones (`check`,
`format`).

`just setup` checks the requirements, enables the git hooks, clones Bevy into
`main/` and indexes it; `just add` runs it automatically.

## Layout

```
.
├── justfile
├── main/          # clone of bevyengine/bevy, branch main
└── v<version>/    # git worktrees of main/, detached at tag v<version>
```

The version directories are git worktrees of `main/`, so they share a single
object store. Updating `main/` (`git -C main pull`) doesn't touch them; run
`just tools main` afterwards to refresh its index.

## Using it from a Bevy project

Install the version the project uses (`just add X.Y.Z`), then tell the project's
AI agents where to find it. The version goes in the project's committed files,
the path in a local, untracked one, since each developer clones bevy-src
wherever they like. A plain text file works with every agent and operating
system.

In the project's committed `AGENTS.md`:

```md
## Bevy source

This project uses Bevy X.Y.Z. The path to its source, a version directory of a
local [bevy-src](https://github.com/emersonmx/bevy-src) clone, is the only line
of `.bevy-src` (untracked). Look Bevy APIs up there, with CodeGraph
(`codegraph_explore` with `projectPath` set to that path) when available,
instead of guessing. Never modify it.

`examples/` has runnable examples covering most of the API; start there to see
how something is used before reading internals. Each subsystem is its own crate
under `crates/bevy_<name>/` (e.g. `bevy_ecs`, `bevy_render`, `bevy_ui`). The
`bevy` crate itself (the root `src/lib.rs`) only re-exports them through
`bevy_internal`, so `bevy::<name>::Foo` lives in `crates/bevy_<name>/`.
```

In the project's `.bevy-src`, the path to that version in your clone:

```
/path/to/bevy-src/vX.Y.Z
```

Add `/.bevy-src` to the project's `.gitignore`. When you upgrade Bevy, run
`just add <version>` here and update both files.
