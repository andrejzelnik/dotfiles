---
name: shell-script
description: Use when writing, editing or reviewing shell scripts (zsh/bash) – install and setup scripts, dotfiles, Makefile recipes, one-off automation. Covers safety, idempotency, error visibility, zsh/macOS pitfalls and shellcheck.
---

# Shell scripts

Follow the repository's existing style for form (shebang, helpers like `info`/`success`/`error`, `set` options). The safety and error-visibility rules below always apply, even if existing code breaks them.

## Basics
- `#!/usr/bin/env zsh` on macOS unless the repo uses bash; bash for Linux/CI.
- New standalone scripts: `set -euo pipefail`; existing ones keep the repo's convention. With `-u`, read optional values as `${var:-}`.
- Quote every expansion (`"$var"`, `"$@"`), use `[[ … ]]`, `local` in functions.

## Safe to re-run
- Check before acting (`command -v`, `[[ -d … ]]`, `grep -q … || echo … >>`); pull instead of re-cloning.
- Running twice must give the same result as running once.

## Don't destroy data
- Back up real files before replacing them; skip if already the expected symlink.
- Directory symlinks: `ln -sfn`, never `ln -sf`.
- Guard destructive commands: `rm -rf "${dir:?}/…"`.
- `chsh`, `defaults write`, `sudo` and other system-wide steps → ask first, default No.

## Errors must be visible
- No `|| true` / `2>/dev/null` hiding failures. If a failure is acceptable, print a warning.
- Optional steps that can't run yet (no SSH key, app missing) → skip with a message on how to finish later.
- Fail early with a clear message on real errors.

## zsh / macOS pitfalls
- `[[ == ]]`, `case`, `HISTORY_IGNORE` use globs, not regex (`.` is literal); regex needs `=~`.
- No-match globs error in zsh → `setopt local_options null_glob` (not `(N)`, which breaks shellcheck).
- `NO_CLOBBER` may be set → `>|` to overwrite; to append to a possibly missing file, `touch` it first (zsh's `>>|` breaks shellcheck's bash parser).
- Prompts in `curl … | zsh` scripts → `read -r reply < /dev/tty`.
- BSD tools: `sed -i ''`; Homebrew in `/opt/homebrew`.

## Makefile recipes
- Each line runs in a separate `/bin/sh` – no zsh syntax, and `cd`/variables don't carry over (chain with `&&` or put logic in a script).
- Write shell `$` as `$$`.
- Optional steps: `@[ ! -d dir ] || cmd` rather than `cmd || true`, so real failures still stop `make`.

## shellcheck
- Must pass (zsh repos: `shellcheck -s bash -e SC1090,SC1091`).
- Keep a warning only with an inline reason: `# shellcheck disable=SC2016 # literal $ intended`.

## Don't
- No `curl | sh` from sources the user didn't choose, no unnecessary `sudo`, no hardcoded secrets.

## Before finishing
- Run shellcheck / `make lint`.
- Scripts that only touch `$HOME` (e.g. linking): actually run them twice against a temporary home (`HOME="$(mktemp -d)" zsh script.sh`) – fresh and already-configured. This is not a sandbox: never test-run scripts with system-wide effects (`brew`, `chsh`, `defaults`, `sudo`) – shellcheck and read them through instead.
- Say what you couldn't test (e.g. no zsh or macOS in the environment).
