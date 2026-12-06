---
name: code-review
description: Use when reviewing code changes – a branch, a PR, a diff or specific files – for bugs, security issues, missing error handling and convention breaks. Reports verified findings ranked by severity with concrete fixes.
---

# Code review

Write the review in English, regardless of the conversation language.

## Scope
- Branch: `git diff <default-branch>...HEAD` (find the default branch, don't assume `main`); PR: its diff; otherwise what the user named.
- Uncommitted work: also check `git diff HEAD` (staged + unstaged). "Review my changes" before a commit means exactly this. State which of these you reviewed.
- Shallow clone without the merge base: fetch more history with a bounded depth (`git fetch --depth=50 origin <default-branch>`) – never review a partial diff.
- Review the change, not the whole codebase. Mention a pre-existing problem only if the change touches it or makes it worse, and label it as pre-existing.
- Read enough surrounding code to judge the change; don't review lines you haven't seen.

## What to check (in this order)
1. Correctness – logic errors, edge cases (empty input, missing file, re-run), wrong assumptions.
2. Security – secrets or personal data in code, history or logs; unsafe input handling; destructive commands without guards.
3. Error handling – failures hidden by `|| true`, `2>/dev/null`, empty `catch`; missing exit codes.
4. Conventions – the repo's own (CLAUDE.md, linters, existing style) and the related skills: `shell-script` for shell, `git-commit-message` for commits, `pr-description` for the PR text (incl. claims about testing).
5. Simplicity – dead code, duplication, needless complexity. Only when it matters.

Style nits that a formatter or linter handles are not findings – run the linter instead.

## Verify before reporting
- Each finding needs a concrete failure scenario: input/state → wrong result. No scenario → not a finding.
- Check it against the code (or run it, if safe – same rules as in `shell-script`). Drop anything you can't confirm, or mark it as uncertain.
- Don't invent problems to fill the review. "No issues found" is a valid result.

## Output
Findings ranked most severe first:

    **[severity] file:line – short claim** (add `(pre-existing)` if the change didn't introduce it)
    What goes wrong, when (the failure scenario).
    Fix: concrete change (code snippet if short).

Severity: `blocker` (bug, security, data loss) · `should-fix` (real problem, not urgent) · `nit` (minor, optional).

End with one line: overall verdict (ready to merge / fix blockers first) and what you ran (lint, tests) or couldn't check.

## Don't
- Don't change code, commit or push during a review unless asked – report only.
- Don't approve, merge or comment on the PR on GitHub unless asked.
