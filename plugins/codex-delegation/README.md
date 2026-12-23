# codex-delegation

Have the Codex CLI check a running app for Claude Code. Codex runs non-interactively with a self-contained prompt and writes a report; Claude scopes the run, checks the report and presents the result.

## Components

- **`codex-computer-use`** (skill): Codex checks runtime behavior that needs real UI interaction (browsers, iOS simulators, app launching, screenshots) through `codex exec -s danger-full-access`, and returns pass, fail or blocked plus screenshot paths.

## Install

```
npx skills add ctrlShiftBryan/skills -g --skill codex-computer-use
```

## Usage

Triggers on requests such as "have codex test the login flow in the simulator" or "verify this in the browser".

## Notes / Requirements

- Requires the `codex` CLI installed and authenticated.
- The model comes from `kit model computer-use --codex` where that command exists (Bryan's private agent kit). Everywhere else Codex uses the model in its own config.
- `-s danger-full-access` is only for GUI, simulator or off-repo access.
- Codex does not edit source, commit, push, deploy or change global config unless you ask for it.
