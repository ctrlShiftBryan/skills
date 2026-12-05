---
name: pre-batch-grill-me-html
description: Pre-generate an entire dependency-aware design interview and deliver it as one all-rounds HTML form. Walks the recommended-answer path to full depth up-front (research included), embeds the dependency graph so deviations lock their downstream questions live in the page, and loops rebuild passes until an aligned pass closes on confirmed shared understanding. Use only when the user explicitly invokes `pre-batch-grill-me-html`, says "pre-batch grill me", or clearly asks for this exact pre-generated HTML grilling workflow; do not start it during ordinary planning or clarification.
disable-model-invocation: true
---

# Pre-Batch Grill Me HTML

Reach a genuinely shared understanding by treating the problem as a decision tree — but instead of interviewing one frontier per turn, pre-generate the **whole interview** by assuming the recommended answer at every step, and deliver all rounds as one HTML form. The form knows the dependency graph: when the user deviates from a recommendation, every question that assumed it locks itself, and the returned prompt tells you exactly what to rebuild.

Do not implement, publish, or otherwise act on the resulting design until an aligned pass returns and the user confirms (either via the form's **When aligned** choice or in chat); confirmation then runs the hand-off in step 9.

## 1. Frame the design tree

Read the conversation and inspect the in-scope environment before generating anything. Separate:

- **Facts**: discoverable from files, documentation, tools, or external systems. Finding these is your job.
- **Decisions**: choices that depend on the user's goals, preferences, authority, or appetite for tradeoffs. Put these to the user.
- **Assumptions**: beliefs that are neither verified facts nor explicit decisions. Turn each material assumption into research or a decision.

Map the decisions as a tree. Every node has a stable short ID (`scope-1`, `auth-2`), the decision to settle, its prerequisites, the branches each plausible answer may unlock, and its state: `blocked`, `frontier`, or `settled`.

## 2. Research everything up-front

All research the recommended path needs runs **before** the form opens. Use read-only inspection and available tools; delegate independent fact-finding to sub-agents when available. Never ask the user for a fact you can discover safely yourself.

Because later rounds are generated ahead of time, a fact that would normally be looked up between rounds must be looked up now, under the assumption that earlier recommendations hold.

## 3. Pre-generate all rounds

Walk the recommended path to full depth:

1. Compute the current frontier: every unresolved decision whose prerequisites are settled.
2. Write the frontier's questions (format below), each with exactly one recommended answer per single-choice question (one or more for multi).
3. **Assume every recommendation is accepted.** Mark those decisions provisionally settled, add newly exposed branches, prune branches the assumed answers make irrelevant.
4. Repeat until the frontier is empty. No depth cap.

Each iteration becomes one **round** in the form. Later rounds are written in the context of the assumed answers — that assumption is exactly what the form's deviation-locking protects, so record `prerequisites` accurately: they are the dependency graph the page enforces. If any plausible non-recommended answer to A would remove B, reword B, change B's options, or change B's recommendation, then A belongs in B's prerequisites and B belongs in a later round.

Audit before rendering: no question may share a round with one of its prerequisites, and no prerequisite may appear in a later round than its dependent. Never satisfy this by erasing a real dependency.

## 4. Question format

Every question needs:

- `id`: stable across passes
- `prerequisites`: decision IDs settled before this pass **or asked in an earlier round of this same form**; `[]` only for true roots
- `question`: the decision in plain language
- `context`: why it matters and what downstream choice it affects
- `type`: `single` or `multi`
- `options`: concrete choices, each with `label`, `detail` (the tradeoff), and boolean `recommended`

The template adds an `Other` option and an **Additional comments** box to every question automatically, renders an "affects …" chip from the dependency graph, and preselects recommendations. Do not create freeform-only questions: research the option space and present concrete choices. Do not hide behind "it depends" — recommend, expose the tradeoff, let the user decide.

For visual or spatial decisions (layouts, widgets, navigation), attach an optional `mockup` — `{ "html": "...", "height": 220, "caption": "..." }` — on the question or on individual options. Mockup HTML must be fully self-contained (inline CSS/JS, no network); it renders in a sandboxed iframe. Every option label must still stand alone in the text-only prompt.

## 5. Build and share the all-rounds form

Read `assets/allrounds.html` from this skill's directory and replace every placeholder:

- `__TITLE__`: short topic title (plain text; appears twice)
- `__PASS__`: pass number, starting at 1 (a number; appears several times)
- `__TOPIC__`: one sentence describing what the interview settles, **as a JSON string including quotes** (it is assigned to a JS const)
- `__SETTLED_JSON__`: JSON array of concise settled-decision strings, or `[]`
- `__SETTLED_IDS_JSON__`: JSON array of decision IDs settled before this pass, or `[]`
- `__ROUNDS_JSON__`: the whole interview as a JSON **array of rounds**, each an array of question objects
- `__STACK_JSON__`: the execution stack for the Execution stack card, as a JSON object or `null`:

  ```json
  {
    "defaults": {
      "coordinator": { "model": "Model A", "effort": "high" },
      "builder": { "model": "Model A", "effort": "high" },
      "reviewer": { "model": "Model B", "effort": "high" },
      "notes": "",
      "confirm": "implement"
    },
    "models": [
      { "label": "Model A", "efforts": ["low", "medium", "high", "max"], "defaultEffort": "high" },
      { "label": "Model B", "efforts": ["low", "medium", "high"] }
    ],
    "reviewerExtras": [
      { "label": "Council", "efforts": ["default", "heavy"], "defaultEffort": "default" }
    ]
  }
  ```

  The names above are placeholders. When a skill or `AGENTS.md` in your setup defines a stack catalog, copy its `models` exactly; otherwise fill `models` with the models actually available to you now, each with its effort levels. Fill each role in `defaults` from the repo's `AGENTS.md` build and review flow, else from the catalog's defaults or your own model setup. Never invent a model. Extra keys on a model entry are ignored. Each role shows two dropdowns: a model from `models`, then an effort from that model's `efforts`. A default that is not in `models` is still offered for its role.

  `reviewerExtras` is optional and has the same entry shape as `models`. Its entries appear only in the Reviewer dropdown, after the models. When the catalog has a `reviewerExtras` list, copy it as-is like `models`; otherwise omit it. Unknown catalog keys beside it (rosters and the like) are ignored. **Council** is a reviewer-only entry: a review by three model providers that the coordinator runs. It reads like any role in the output (`Council (default)`, `Council (heavy)`). `defaults.reviewer` may name a reviewer-only entry (`{ "model": "Council", "effort": "default" }`); a Coordinator or Builder default naming one is ignored and reads `(default)`.

  `defaults.confirm` sets the **When aligned** radio (`"implement"` or `"later"`; defaults to `"implement"` when omitted). On pass 1 use the defaults. On pass `n+1` after a deviated pass, set `defaults` to the submitted EXECUTION STACK values (`Model (effort)` splits into `model` and `effort`) and set `defaults.confirm` from the submitted `CONFIRMATION` line (`implement` or `later`); a role that came back `(default)` gets the original default. Use `null` when you know of no stack; the card then shows plain text fields and keeps the **When aligned** radio defaulting to `Confirm implement`.

Keep the template's validation: it rejects duplicate IDs, unknown prerequisites, same-round prerequisites, and forward references — do not bypass it.

JSON-encode all substituted values, and serialize `__ROUNDS_JSON__`, `__STACK_JSON__` and `__TOPIC__` with `&`, `<`, `>` escaped as `\u0026`, `\u003c`, `\u003e` so no `</script>` can terminate the inline script (mockup HTML makes this easy to violate). Example: `json.dumps(rounds).replace('&','\\u0026').replace('<','\\u003c').replace('>','\\u003e')`.

Write the result to `/tmp/pre-batch-grill-me-html-<topic-slug>-pass-<n>.html`. After generating, verify the inline script parses — e.g. extract it and run `node --check` — before sharing it.

Deliver the form as a clickable Markdown `file://` link only — for example `[pre-batch-grill-me-html-auth-pass-1.html](file:///tmp/pre-batch-grill-me-html-auth-pass-1.html)`. Assume the user is in T3 Code (possibly on a remote environment), where clicking the file link opens the HTML form in the side panel directly. Do not open the file (`open`, `xdg-open`, `preview_open`), do not start a local HTTP server, and do not render the HTML inline in chat (`html_render`).

End the turn with:

> Pass `<n>` is ready: [<file name>](file://<absolute path>) — all `<r>` rounds pre-generated on the recommended path. Change anything you disagree with; dependent questions will lock themselves. Then **Copy prompt** and paste it back into this chat.

Do not ask more questions while the form is pending.

## 6. What the form does (behavior contract)

The page enforces the design so the returned prompt is trustworthy:

- **Deviation** = selecting a non-recommended option or `Other`. Comments never count as deviations.
- A deviation locks the **full transitive closure** of its dependents: grayed, inputs disabled, labeled "Impacted by your answer to `<id>` — needs revisiting", comment box still editable. Re-selecting the recommendation unlocks them.
- A deviated question that is itself downstream of another deviation counts as impacted, not deviated.
- The **Execution stack** card sits below the last round: a model dropdown and an effort dropdown for each of Coordinator, Builder and Reviewer (the Reviewer's model list adds any `reviewerExtras`), optional Stack notes, and a **When aligned** radio (`Confirm implement` or `Confirm later`, defaulting to `Confirm implement`). Editing it is never a deviation and locks nothing.
- Clean pass prompt (no deviations, no impacted): every answer by round, `EXECUTION STACK`, `CONFIRMATION`, plus an instruction to synthesize and run the chosen confirmation hand-off immediately unless a comment reopens an unresolved decision.
- Unimpacted-deviations prompt (deviations present, 0 impacted): DEVIATIONS and CONFIRMED sections, `EXECUTION STACK`, `CONFIRMATION`, plus an instruction to synthesize and run the chosen confirmation hand-off immediately when the deviations and comments open no new unresolved decisions — otherwise rebuild.
- Impacted-deviations prompt (impacted questions present): three sections — DEVIATIONS, IMPACTED (with assumed-now-invalid answers and comments), CONFIRMED — then `EXECUTION STACK`, `CONFIRMATION`, and a rebuild instruction (do not file or implement yet).
- The EXECUTION STACK block lists `Coordinator`, `Builder` and `Reviewer`. A blank role reads `(default)`. A `Notes` line appears only when Stack notes is filled. The `CONFIRMATION` line sits right after it as `CONFIRMATION: confirm implement` or `CONFIRMATION: confirm later`.

## 7. Process the returned pass

Treat comments as authoritative when they conflict with a selection; a conflicting comment on a confirmed answer can reopen its subtree even though the form did not lock it.

**Aligned pass** — either a clean pass (0 deviations, 0 impacted) or unimpacted deviations (deviations present, 0 impacted) where neither the deviated answers nor any comments open a new unresolved decision:

1. Settle every answered decision (using the user's deviated answers and authoritative comments).
2. Present a concise final synthesis — goal and boundaries, decisions and consequences, exclusions and deferred work, remaining risks, and the **Execution stack** (coordinator, builder, reviewer, and notes when set).
3. If the returned prompt includes `CONFIRMATION: confirm implement` or `CONFIRMATION: confirm later`, treat that as the user's confirmation and run step 9 (`publish-plan`) immediately in the same turn — do not wait for another confirmation reply.
4. Only when no `CONFIRMATION` line is present, end the turn with:

   > Reply **confirm implement** to file this plan and hand it to a `<coordinator>` coordinator that builds it while you're away, or **confirm later** to file it and stop here.

   Fill `<coordinator>` with the Coordinator from the EXECUTION STACK. When it reads `(default)`, name the default coordinator from `__STACK_JSON__`, or write "the default coordinator" when there is none.

**Needs rebuild** — either impacted questions are present (`IMPACTED` non-empty), or an unimpacted deviation or comment opens a new unresolved decision:

1. Do not implement or file the plan yet.
2. Move CONFIRMED and DEVIATIONS decisions to settled (deviations settle with their new answers).
3. Rebuild the invalidated or newly opened part of the tree: re-run steps 2–3 for the impacted and still-open branches, honoring every comment left on locked questions.
4. Build and share pass `n+1` as a new all-rounds form. Settled decisions go in the settled panel and do not reappear as editable questions. Pre-fill its `__STACK_JSON__` defaults from the submitted `EXECUTION STACK` and `CONFIRMATION`.
5. Repeat until a pass comes back aligned, then close as above.

## 8. Keep manual checks off the critical path

When the plan has phases or dependent issues, apply these rules to the recommendations and the final plan:

- Never make a manual review, walkthrough, playtest or unjudged "feel" check a prerequisite for a downstream phase or issue.
- An implementation issue closes when its code lands and its automated checks and review pass. It never stays open for a manual check.
- A human-judgment check goes in a separate, optional follow-up issue. Open one only for critical feel or visual items. A chain of dependent issues gets one combined check at the end, with a few focused stops.
- That follow-up issue never blocks downstream work.

## 9. Confirm and hand off

A change to the plan in a reply that opens unresolved decisions is a deviation: rebuild and share the next pass.

Any confirmation — `CONFIRMATION: confirm implement` or `CONFIRMATION: confirm later` on an aligned form pass, or a chat reply ("confirm implement", "confirm later", a bare "confirm", "go, I'm AFK") — runs the `publish-plan` skill with the confirmed plan, its decisions grouped by round, and its Execution stack. That skill reads implement or later, files the plan doc and the phase-checklist issue on the repo's forge, then starts the coordinator or closes.

Without `publish-plan`: commit one self-contained HTML plan to the repo's `ai-docs` branch at `plans/<YYYY-MM-DD>-<slug>.html`, open an issue with a three-line summary, the doc URL, the Execution stack and one `- [ ]` item per phase, and reply with both URLs.
