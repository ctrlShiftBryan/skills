---
name: codex-computer-use
description: Ask the Codex CLI to run local app verification that needs computer use, browser automation, simulators, screenshots, app launching, or independent runtime inspection. Use when the user asks Claude to test a flow, verify UI behavior, inspect a running app, capture screenshots, or report confirmation and feedback about implemented behavior that benefits from computer use functionality.
---

# Codex Computer Use

Use Codex as a separate local verification agent when the task needs real UI interaction,
screenshots, simulator/browser/device state, or an independent runtime check outside Claude's
current context.

Do not use this for ordinary code reading, typechecking, linting, or tests Claude can run
directly. Launching apps, simulators, or browsers to verify the requested work is fine
without asking; ask first only if the run could disrupt the user's environment beyond that
(closing their apps, changing system settings, acting on real accounts or data).

## Workflow

1. Create a temporary artifact directory.
2. Give Codex a self-contained prompt with the repo path, exact flow, constraints, artifact
   directory, and report format.
3. Run `codex exec` non-interactively.
4. Read Codex's report and look at the screenshots it names. The report is evidence, not proof:
   check its main claims before you summarize the result for the user.

Use this command shape:

```bash
ARTIFACT_DIR="$(mktemp -d "${TMPDIR:-/tmp}/codex-computer-use.XXXXXX")"
REPORT="$ARTIFACT_DIR/report.md"
PROMPT="$ARTIFACT_DIR/prompt.md"
FLAGS="$ARTIFACT_DIR/model-flags"
if command -v kit >/dev/null; then kit model computer-use --codex > "$FLAGS" || exit 1; else : > "$FLAGS"; fi

# Write a self-contained prompt to $PROMPT, then run:
codex exec \
  $(cat "$FLAGS") \
  -C "$PWD" \
  --add-dir "$ARTIFACT_DIR" \
  -s danger-full-access \
  -o "$REPORT" \
  "$(cat "$PROMPT")" < /dev/null
```

Three rules for every run:

- **Let the kit pick the model.** Keep the `FLAGS` lines as they are, and `$(cat "$FLAGS")` unquoted. When `kit` is there but the lookup fails, stop and report its error; never start Codex without the flags. On a machine without the `kit` command, Codex uses the model in its own config.
- **Absolute paths only.** Pass `-C`, `--add-dir`, `-o`, the prompt file and every path inside the prompt as absolute paths. The run changes directory before Codex starts, so a relative path points somewhere else.
- **Close stdin.** End `codex exec` with `< /dev/null`. With stdin open, Codex waits on it and the run hangs.

Use `-s danger-full-access` for GUI automation, iOS simulators, desktop app launching,
screenshots, or access outside the repo. For non-GUI checks that only need the repo and
artifact directory, prefer `-s workspace-write`. Add `--skip-git-repo-check` when the working
directory is not a git repository.

## Web Pages on macOS: Google Chrome Through getApp

Where Google Chrome.app is kept for computer use (no person uses it, and no other tool starts it), its Default profile is the agent's browser. Drive it as an app, not through the ChatGPT browser extension.

1. Stray check, before every run: `ps -axo pid,ppid,command | grep "Google Chrome.app/Contents/MacOS/Google Chrome"`. Every Google Chrome shares the app id `com.google.Chrome`, and a headless copy makes `getApp` hang (`-10005 timeoutReached`). Kill a Google Chrome only when it has `--headless` and its parent is gone (ppid 1). Never kill the Default-profile Chrome. Name any other Google Chrome with its own `--user-data-dir` in the report, and leave it running: a tool may own it.
   A second copy of Chrome makes `getApp` fail with "Ambiguous app identifier", and the error names both paths. The usual one is a Chrome installer still mounted in `/Volumes`: eject it (`diskutil eject "/Volumes/Google Chrome"`) when nothing runs from it, then drop its record, which outlives the eject: `/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -u "/Volumes/Google Chrome/Google Chrome.app"`. When the other copy is an installed app that stays, have Codex call `getApp('/Applications/Google Chrome.app')` instead: the full path names one app (verified 2026-11-08).
2. Open Chrome: `open -a "Google Chrome" --args --profile-directory=Default`.
   Computer use sees no windows on a locked screen: `getApp` fails with `cgWindowNotFound`. Check first with `ioreg -n Root -d1 | grep -o '"CGSSessionScreenIsLocked"=Yes'`; a locked Mac needs a person to unlock it, so report BLOCKED and say so.
3. Tell Codex, in the prompt:
   - Drive Chrome only through `getApp('com.google.Chrome')`, or its full path when the bundle id is ambiguous. Do not use `getBrowser`, the extension, CDP, Playwright, AppleScript or a remote-debugging port.
   - Open the page in a new window (Cmd+N, then the URL), and close only that window at the end.
   - If `getApp` fails or times out, retry once after 10 seconds. Then fall back to Safari (`open -a Safari`, `getApp('com.apple.Safari')`) and say so at the top of the report.
4. Say in your summary which browser the run used.

Computer use sends clicks, single key presses, scrolling and a left-button drag. It cannot hold a key or a mouse button, so checks that need held input (WASD movement, right-drag, hold-to-fly) come back BLOCKED. Leave them out of the Codex prompt and cover them with an automated test that drives the input in code.

## Prompt Requirements

Tell Codex:

- The exact behavior to verify.
- The platform and app type, such as iOS, web, Electron, CLI, or desktop.
- Known launch commands, test credentials, seed data, deep links, or fixtures.
- Whether source edits are allowed. Default to no edits. Never commit, push, deploy or change
  global config unless the user asked for it.
- Where screenshots, logs, and the final report should be saved.
- To return pass, fail, or blocked, plus steps performed, observed behavior, screenshot paths,
  and actionable feedback.

Keep the prompt specific enough that Codex does not need the surrounding Claude conversation.
