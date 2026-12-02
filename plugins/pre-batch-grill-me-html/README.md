# pre-batch-grill-me-html

`batch-grill-me-html`, but the whole interview at once.

Instead of one decision frontier per turn, the skill walks the recommended-answer
path to full depth up-front — research included — and opens **every round in one
HTML form**, with recommended answers preselected and rounds stacked as labeled
sections.

The page embeds the dependency graph:

- Every question with dependents shows an **"affects …"** chip (its blast radius).
- Picking a non-recommended option or **Other** is a **deviation**: the full
  transitive closure of dependent questions locks read-only — "Impacted by your
  answer to X — needs revisiting" — with only a comment box left editable.
  Comments never lock anything. Re-picking the recommendation unlocks.
- An **Execution stack** card below the last round picks who builds the plan:
  a model dropdown and an effort dropdown for each of Coordinator, Builder and
  Reviewer, plus optional Stack notes. The agent fills the defaults and the model
  list when it builds the form, from your setup's stack catalog when it has one. Editing the card is never a deviation and locks nothing. Every returned
  prompt ends with an `EXECUTION STACK` block, and the next pass keeps your edits.
- A **clean pass** returns one prompt with every answer; the agent then presents
  a final synthesis, Execution stack included, for confirmation.
- **confirm implement** and **confirm later** hand off to the `publish-plan` skill
  (Bryan's private agent kit): it files a visual HTML plan on `ai-docs` and an issue
  with a phase checklist on the repo's forge, then starts the chosen coordinator
  that builds the plan, or stops. Without that skill, the plan doc and issue are
  filed and both URLs returned.
- A **deviated pass** returns DEVIATIONS / IMPACTED / CONFIRMED sections; the
  agent settles what survived, re-runs pre-generation on the invalidated part of
  the tree, and opens the next pass. Repeat until clean.

Invoke explicitly with `/pre-batch-grill-me-html` (or "pre-batch grill me").

Forked from `batch-grill-me-html`; self-contained (own template at
`skills/pre-batch-grill-me-html/assets/allrounds.html`).
