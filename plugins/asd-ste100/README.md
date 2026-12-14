# asd-ste100

Makes the agent write in ASD-STE100 (Issue 9) Simplified Technical English, and re-pitch a message you did not follow.

- **Strict**: STE structure plus the controlled vocabulary. Say "use ASD STE", "use ASD STE 100", "ASD-STE100" or "ASDSTE".
- **Loose (~80%)**: STE structure with everyday words and natural phrasing. Say "use loose ASD STE" or "loose ASDSTE".
- **Re-pitch**: say "wait what". The agent gives brief context, then re-explains its last message in STE.

The mode stays on for the thread. Say "switch to loose ASD STE" or "switch to strict ASD STE" to change it, and "stop ASD STE" or "normal English" to end it. Code, identifiers, paths, flags, quotes and error messages stay verbatim. When the repo has a `GLOSSARY.md` (or a `GLOSSARY-MAP.md`), its terms are the approved domain words.

## Install

```
npx skills add ctrlShiftBryan/skills -g --skill asd-ste100
```

## Components

| Component | Name | Purpose |
|---|---|---|
| skill | `asd-ste100` | Mode rules, content boundaries, glossary use, re-pitch steps |
| reference | `STE-WORDS.md` | High-frequency unapproved → approved word swaps, read in strict mode |
