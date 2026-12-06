---
name: git-commit-message
description: Use when writing a git commit message or committing changes – Conventional Commits prefix, short imperative subject, body explaining why. Use for any repository unless the repo defines its own convention.
---

# Git commit message

If the repository has its own convention (CONTRIBUTING, CLAUDE.md, commitlint config, or a clear pattern in `git log`), follow it. Otherwise use the rules below.

Write commit messages in English, regardless of the conversation language, unless the repository clearly uses another language.

## Subject line
Format: `<type>: <summary>` (optionally `<type>(<scope>): <summary>`)

Types:
- `feat` – new capability (tool, setting, feature)
- `fix` – something didn't work as intended
- `refactor` – code change without behaviour change
- `perf` – performance improvement
- `test` – adding or fixing tests
- `docs` – documentation only
- `style` – formatting, whitespace; no code change
- `build` – build system, dependencies, packaging
- `ci` – CI configuration and workflows
- `chore` – maintenance that fits nothing above (version bumps, cleanup)
- `revert` – reverts a previous commit: rewrite git's default `Revert "…"` to `revert: <original subject>`; the body names the reverted hash and why

Breaking changes: add `!` after the type (`feat!: …`, `feat(api)!: …`) and a `BREAKING CHANGE: <what breaks and how to migrate>` footer.

Rules:
- lowercase after the prefix (except proper nouns: VS Code, Homebrew, GitHub), imperative mood ("add", "fix", "drop"), no trailing period
- ≤ 72 characters; describe the outcome, not the activity ("make update also updates zim modules", not "change Makefile")
- one commit = one topic; split unrelated changes into separate commits. Only if splitting isn't practical, list the main ones comma-separated ("fix: VS Code extension list errors, surface install failures, tmux-256color")

## Body
- Blank line after the subject, wrap at ~72 characters.
- Explain why and what was wrong – do not repeat the diff.
- Single topic → 1–4 sentences of prose.
- Multiple changes → `- ` bullets, one per change, prefixed by the file or area when helpful (`- link.sh: …`, `- Brewfile: …`).
- Mention silent failures that were uncovered (`|| true` hiding an error), user-visible effects, and anything reverted or dropped and why.
- Use backticks for commands, files, variables and options.
- Trivial changes (e.g. adding one package) may have no body.

## Don't
- No "This commit…", no filler, no emoji.
- Don't list every file touched when the bullets already cover it.
- Don't invent motivation – for non-trivial changes where the why isn't clear from the diff or conversation, ask.

## Trailers
Keep any trailers the environment requires (e.g. `Co-Authored-By:`), separated from the body by a blank line. `BREAKING CHANGE:` goes in the same footer block.

## Safety
- Do not push unless explicitly asked.
- Don't rewrite existing commits (`--amend`, rebase, `push --force`) unless explicitly asked – make a new commit instead.
- Never bypass hooks (`--no-verify`). If a pre-commit hook fails, fix the cause, re-stage and commit again.
- Never commit secrets, credentials, `.env`, or generated junk (build output, caches, logs, `.DS_Store`).
- Stage specific files (`git add <path>`), not `git add -A` / `git add .`.
- Review `git status` and `git diff --staged` before committing. If anything looks like a secret or junk, don't commit – stop and tell the user what you found.

## Output
- Asked to write a message → return the full message in one code block, ready for `git commit -F -`.
- Asked to commit → make the commit, then show the message that was used.
