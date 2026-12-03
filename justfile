set quiet

# List available recipes
default:
    just --list

# Check tool dependencies, enable the git hooks and clone Bevy into main/
setup: && (tools "main")
    #!/usr/bin/env bash
    set -euo pipefail

    git config core.hooksPath .githooks
    git config blame.ignoreRevsFile .git-blame-ignore-revs

    if ! command -v gitleaks &> /dev/null; then
        echo "gitleaks not found, install it, see:" >&2
        echo "    https://github.com/gitleaks/gitleaks#installing" >&2
        exit 1
    fi

    if ! command -v npx &> /dev/null; then
        echo "npx not found, install Node.js, see:" >&2
        echo "    https://nodejs.org/en/download" >&2
        exit 1
    fi

    if ! command -v codegraph &> /dev/null; then
        echo "codegraph not found, install it first" >&2
        exit 1
    fi

    if [[ ! -d main ]]; then
        git clone https://github.com/bevyengine/bevy.git main
    fi

# Add a worktree for a Bevy version (e.g. just add X.Y.Z)
add version: setup && (tools "v" + version)
    #!/usr/bin/env bash
    set -euo pipefail

    git -C main fetch --tags
    git -C main worktree add "../v{{version}}" "v{{version}}"

# Set up AI tooling in a checkout: CodeGraph index (e.g. just tools vX.Y.Z)
tools dir:
    #!/usr/bin/env bash
    set -euo pipefail

    # Shared by every worktree, keeps tool output out of git status
    exclude="$(git -C "{{dir}}" rev-parse --path-format=absolute --git-common-dir)/info/exclude"
    mkdir -p "$(dirname "$exclude")"
    grep -qxF '.codegraph/' "$exclude" 2>/dev/null || echo '.codegraph/' >> "$exclude"

    if [[ -d "{{dir}}/.codegraph" ]]; then
        codegraph sync "{{dir}}"
    else
        codegraph init --yes "{{dir}}"
    fi

# Remove a version's worktree (e.g. just remove X.Y.Z)
remove version:
  git -C main worktree remove "../v{{version}}"

# Remove every version worktree and the main/ clone
clean:
    #!/usr/bin/env bash
    set -euo pipefail

    if [[ ! -d main ]]; then
        exit 0
    fi

    main_path="$(git -C main rev-parse --show-toplevel)"
    git -C main worktree list --porcelain | sed -n 's/^worktree //p' | while read -r wt; do
        if [[ "$wt" != "$main_path" ]]; then
            echo "Removing worktree $wt"
            git -C main worktree remove --force "$wt"
        fi
    done

    echo "Removing $main_path"
    rm -rf main

# List released Bevy versions, marking installed ones with *
versions:
    #!/usr/bin/env bash
    set -euo pipefail

    git ls-remote --tags --refs https://github.com/bevyengine/bevy.git 'v*' \
        | sed 's|.*refs/tags/v||' \
        | grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' \
        | sort -V \
        | while read -r v; do
            if [[ -d "v$v" ]]; then echo "* $v"; else echo "  $v"; fi
        done

# Run every check: formatting and secrets
check: format-check secrets

# Run Prettier on the tracked files, skipping the ones it can't parse
_prettier MODE:
    git ls-files -z | xargs -0 npx --yes prettier {{ MODE }} --ignore-unknown

# Format the tracked files with Prettier
format: (_prettier "--write")

# Fail if a tracked file is not formatted (no changes made)
format-check: (_prettier "--check")

# Scan the whole git history for committed secrets
secrets:
    gitleaks git --redact
