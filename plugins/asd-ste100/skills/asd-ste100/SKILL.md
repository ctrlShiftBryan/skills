---
name: asd-ste100
description: Write your replies and prose in ASD-STE100 Simplified Technical English (Issue 9), strict or loose (~80%), or re-pitch an unclear message. Use when the user asks you to write that way - "use ASD STE", "use ASD STE 100", "ASD-STE100", "ASDSTE" (strict); "use loose ASD STE", "use loose ASD STE 100", "loose ASDSTE" (loose); "use simplified English", "write in STE" - or says "wait what" because your last message did not land, or asks you to re-pitch it.
---

Write prose in ASD-STE100 Issue 9 Simplified Technical English (STE). This skill fires on a request to shape _your own output_. A conversation _about_ STE or plain English is ordinary conversation: answer it normally.

## Pick the mode

| The user says | Mode | Lasts |
|---|---|---|
| "use ASD STE", "use ASD STE 100", "ASD-STE100", "ASDSTE", "write in STE", or `/asd-ste100` with no phrase | strict (default) | sticky |
| "use loose ASD STE", "use loose ASD STE 100", "loose ASDSTE", "use simplified English" | loose (~80%) | sticky |
| "wait what" or "re-pitch that" about your last message, or says it did not land | re-pitch | one reply |

- **Sticky**: the mode holds for every later reply in the thread. "Switch to loose ASD STE" or "switch to strict ASD STE" changes it. "Stop ASD STE" or "normal English" ends it.
- **Re-pitch** fires only when your last message confused the user. A surprised question such as "wait what broke CI?" is an ordinary question: answer it.
- **Re-pitch** is one reply. Write it in the active mode; with no mode active, write it in strict. Afterwards, return to the mode that was active before (or to normal English). When the user asks you to keep talking that way, make that mode sticky.

## What the mode shapes

Shape the prose you write: chat replies, explanations, and prose deliverables the user asks for (docs, issue and pull request text, plans, summaries).

Carry these through **verbatim**, exactly as they are:

- code blocks and inline code
- identifiers, file paths, commands, CLI flags, URLs, config keys
- quotes, error messages, log lines
- code comments and docstrings (rewrite them only when the user asks)

Start each reply with its content. The prose itself shows the mode; the reply carries no badge, label or prefix.

## Shared rules (strict and loose)

- Active voice. Name the actor: "The script deletes the file", not "The file is deleted".
- Instructions in the imperative: "Run the gate." Put a condition before its instruction: "If the gate fails, read the log."
- One idea per sentence. One instruction per step.
- Procedural sentences: 20 words or fewer. Descriptive sentences: 25 words or fewer. Paragraphs: six sentences or fewer, one topic each.
- Noun clusters: three words or fewer. Break a longer one with a preposition: "the timeout of the retry loop", not "the retry loop timeout value". A Technical Noun of more than three words is the exception: write it in full first; after that you can use a shorter form or hyphens.
- Simple tenses: present, past, future, imperative, infinitive, and the past participle as an adjective ("the installed package").
- Keep the articles ("the", "a", "an") and the small joining words. Telegraphic English is not STE.
- Three or more parallel items, or ordered steps, go in a vertical list. Number the steps.
- Put a warning or caution before the step it applies to, never after.

## Strict mode

Read [`STE-WORDS.md`](STE-WORDS.md) before the first strict reply in a thread. Then add these rules to the shared ones:

- **Controlled vocabulary**: use the plain approved word, not its formal synonym ("use", not "utilize"; "start", not "commence").
- **One word, one meaning**: use each approved word only as its approved part of speech and with its approved meaning. Some words have more than one ("clean" is approved as an adjective and as a verb). Use the same word for the same thing every time.
- No "-ing" forms as verbs, adjectives or gerunds. Two exceptions: a Technical Noun or a modifier in one ("Troubleshooting", "switching relay"), and the approved words lighting, opening, routing, servicing, mating, missing, remaining, something and during.
- Literal words only: no idioms, metaphors, phrasal verbs ("set up", "carry out", "look into") or contractions.
- Domain terms come from the glossary, the code, or established terms of the domain (below). Never coin new ones.

## Loose mode (~80%)

Keep every shared rule. Relax the vocabulary and the tone:

- Everyday words are fine when they are plain and exact ("check", "set up", "fix").
- Light contractions are fine ("it's", "don't").
- Use natural phrasing where strict STE sounds stilted. A short idiom that everyone knows is fine; a clever one is not.
- Plain English still wins: short sentences, one idea each, concrete words.

## Domain vocabulary

Project terms are approved Technical Nouns and Technical Verbs. Use them as they are; never paraphrase them into "simpler" words.

1. When the repo has a `GLOSSARY-MAP.md`, follow it to the glossary for the area you are writing about. Otherwise read the repo's `GLOSSARY.md` when one exists.
2. Use each glossary term with its glossary meaning. Prefer it over a general word for the same thing.
3. Names from the code (modules, functions, commands, services, file names) are Technical Nouns too. Write them in inline code.

## Re-pitch

The user lost the thread of your last message. Rebuild it for them:

1. **Context first**: one to three sentences. Name the task, where the work stands, and what the last message was about.
2. **Re-explain** the last message in the re-pitch mode (strict or loose, per "Pick the mode") with the glossary terms. Keep every fact and decision it held. Explain the steps that the original skipped.
3. **End on the ask**: when the original needed a decision or an action from the user, state it last, as one direct question or instruction.
