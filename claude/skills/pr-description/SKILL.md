---
name: pr-description
description: Use when writing a pull request title and description, or opening a PR – summary, why, how it was tested and what wasn't, risks for the reviewer. Use for any repository unless it has a PR template or its own convention.
---

# Pull request description

If the repository has a PR template (`.github/pull_request_template.md`) or a clear convention in past PRs, follow it. Otherwise use the rules below.

Write in English, regardless of the conversation language, unless the repository clearly uses another language.

## Title
- Same style as commit subjects: `<type>: <summary>` (Conventional Commits), imperative, ≤ 72 characters, no trailing period.
- Describe the overall outcome of the PR, not its last commit.

## Body
1. Summary – opening paragraph, no heading: 1–3 sentences on what changes and why. Link the issue if there is one (`Closes #12`).
2. `## Changes` – bullets per file or area, only what a reviewer needs; don't list every commit or repeat the diff.
3. `## Testing` – what was actually run (`make lint`, tests, manual steps) and, explicitly, what was not tested and why (e.g. "not run under zsh – no zsh in the environment").
4. `## Notes for the reviewer` – only if relevant: risks, breaking changes, migration steps, follow-ups, things to check locally (with the exact commands).

- Small PRs: summary paragraph + one line on testing, no headings.
- Code inside the body: indent by 4 spaces or use `~~~`, never ``` – the body is often delivered inside a ``` block, and nested fences break it.
- Use backticks for commands, files and options. No filler, no emoji, no "This PR…".
- Keep any footer the environment requires (e.g. a generated-by line).

## Safety
- Open the PR only when asked. That request also covers pushing the PR branch – never the default branch, never with force.
- Never merge, approve or close the PR.
- Open it as a draft when something important is untested or the user asked for a draft; mark it ready only once verified.
- Never put secrets, tokens or personal data in the description.
- Don't claim tests passed unless you ran them in this session.

## Updating
When new commits change the scope, update the description so it matches the final state, not the original plan.

## Output
- Asked to write a description → title and body in separate code blocks.
- Asked to open the PR → open it, then show the title and link.
