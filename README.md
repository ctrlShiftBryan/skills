# ctrlshiftbryan-skills

Bryan's personal agent skills.

## Skills

Install with [skills.sh](https://skills.sh):

```
npx skills add ctrlShiftBryan/skills -g          # pick from a list
npx skills add ctrlShiftBryan/skills -g --all    # everything
```

| Folder | Skills | Description |
|---|---|---|
| [`ai-docs`](plugins/ai-docs) | skill | Set up a repo's `ai-docs` knowledge-base branch: orphan branch + `ai-docs protection` ruleset, private GitHub Pages (asks when it would be public), and a vendored `ai-docs` skill that publishes generated plans, explainers, incident write-ups and research there without asking, with a secret scan and a searchable index. |
| [`post-review-as-bot`](plugins/post-review-as-bot) | skill | Post a code review to a GitHub PR as inline comments attributed to a GitHub App `[bot]` account — mints an installation token, validates comments against the diff, submits one atomic review. |
| [`codex-delegation`](plugins/codex-delegation) | `codex-computer-use` | Have the Codex CLI check a running app: browser, simulator, screenshots, app launching. Claude writes the prompt, reads the report and checks it. |
| [`questionnaire`](plugins/questionnaire) | skill | Batch 3+ clarifying questions into a local HTML form — recommended answers pre-checked, per-question comments, and a "Copy prompt" button that serializes everything into one paste-back prompt. |
| [`pre-batch-grill-me-html`](plugins/pre-batch-grill-me-html) | skill | Pre-generate a whole dependency-aware design interview as one all-rounds HTML form, with deviations locking downstream questions live. |
| [`worktrees`](plugins/worktrees) | skill | Bryan's git worktree conventions (`gw`/`gwct`/`gwb`/`gwl`) — sibling `<repo>-worktrees/<branch>` layout, create from main repo on main, remote-branch checkout with tracking, merged-only cleanup that also deletes the branch. |
| [`asd-ste100`](plugins/asd-ste100) | skill | Write replies and prose in ASD-STE100 Simplified Technical English (Issue 9), strict or loose (~80%), sticky for the thread; re-pitch an unclear message ("wait what") with brief context and the repo glossary. Code, paths and quotes stay verbatim. |

## Plugins (subagents only)

`npx skills` can't install subagents, so these ship as Claude Code plugins.

| Plugin | Components | Description |
|---|---|---|
| [`datadog-fetcher`](plugins/datadog-fetcher) | agent | Auto-delegating Haiku sub-agent that offloads Datadog MCP read calls (logs, metrics, monitors, traces, incidents, dashboards…) out of the main conversation, saving raw payloads to `tmp/datadog/` and returning a capped summary. Read-only. |

```
/plugin marketplace add ctrlShiftBryan/skills
/plugin install datadog-fetcher@ctrlshiftbryan-skills
```

## Layout

```
ctrlshiftbryan-skills/
├── .claude-plugin/
│   └── marketplace.json     ← plugin listing (subagents only)
├── claude/
│   ├── statusline.sh        ← custom status bar script (setup in claude/README.md)
│   └── README.md
└── plugins/
    ├── <name>/skills/<skill>/SKILL.md            ← skills (npx skills)
    └── datadog-fetcher/.claude-plugin/plugin.json ← the one plugin
```

## Adding a skill

1. Add `plugins/<name>/skills/<skill>/SKILL.md` (plus a short `plugins/<name>/README.md`).
2. Add a row to the Skills table above.
3. Check `npx skills@latest add ctrlShiftBryan/skills --list` finds it.

**Public skills only.** A skill that needs a specific app installed — its CLIs,
its server, its repo layout — belongs in that app's own repo, not here.
