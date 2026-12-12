---
name: codex-review
description: Ask the Codex CLI for an independent code review of uncommitted changes, a branch diff, a commit, or a specific implementation. This is how Codex is invoked for review work. Use GPT-6.3 Astra at high reasoning effort on every run. Use when the user asks Claude to have Codex or its model review work, when an independent second-model review perspective is wanted, or when Codex should audit a diff, find bugs or regressions, or compare Claude's implementation against requirements. For a review by Claude itself, use the normal review process instead.
---

# Codex Review

Use Codex as an independent reviewer when the user wants a second-pass review or when a
change is broad enough that another agent's perspective is useful.

Prefer Claude's normal review process for small local checks. Do not delegate review just to
avoid reading the code yourself. Treat Codex's output as evidence, not authority.

## Workflow

1. Identify the review target: uncommitted changes, base branch, commit SHA, PR checkout, or
   specific files.
2. Create a temporary artifact directory for the Codex report.
3. Run `codex review` with a focused review prompt.
4. Read Codex's report and verify important claims against the code before presenting them.

Use one of these command shapes:

```bash
ARTIFACT_DIR="$(mktemp -d "${TMPDIR:-/tmp}/codex-review.XXXXXX")"
REPORT="$ARTIFACT_DIR/report.md"
PROMPT="$ARTIFACT_DIR/prompt.md"

# Review staged, unstaged, and untracked changes.
codex -m gpt-6.3-astra -c model_reasoning_effort=high -c review_model=gpt-6.3-astra -C "$PWD" review --uncommitted - < "$PROMPT" > "$REPORT"

# Review current branch against a base branch.
codex -m gpt-6.3-astra -c model_reasoning_effort=high -c review_model=gpt-6.3-astra -C "$PWD" review --base main - < "$PROMPT" > "$REPORT"

# Set SHA to the commit to review.
codex -m gpt-6.3-astra -c model_reasoning_effort=high -c review_model=gpt-6.3-astra -C "$PWD" review --commit "$SHA" - < "$PROMPT" > "$REPORT"
```

Pass `-C` and the prompt and report files as absolute paths: the run changes directory before Codex starts. Always feed stdin from the prompt file (`- < "$PROMPT"`); an open stdin makes Codex wait forever.

## Review Prompt

Ask Codex to use a code-review stance:

```text
Review these changes for bugs, regressions, missing tests, security issues, and requirement
mismatches.

Prioritize findings over summary. For each finding include:
- severity
- file and line reference
- concrete failure mode
- suggested fix direction

Do not edit files. If there are no substantive findings, say so and name any residual test
gaps.
```

Add task-specific context when useful: requirements, risky areas, expected behavior, relevant
tests, or files Claude is unsure about.

## Reporting Back

Before relaying a Codex finding, inspect the cited code or diff enough to decide whether the
finding is real. In the user-facing response, separate confirmed issues from Codex
suggestions you did not verify.

If Codex finds nothing, say that clearly and mention what review target it inspected.

If `codex` is not installed or the command fails, report the error and offer to review the
changes directly instead.
