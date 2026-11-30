---
name: "model-routing"
description: "Pick the model and effort for every subagent or delegated subtask, and decide when to escalate or suggest a model switch. Use before any Agent/subagent call or when a task keeps failing."
---

# Model routing for subagents and subtasks

Based on Anthropic's "Which Claude model should you build with?" guidance (claude.dev/blog/which-claude-model-should-you-build-with).

The main session stays where Kevin put it, usually Opus 5.5 at `medium`. This skill does not change that. It decides what gets delegated, and to which model and effort. Use it as judgment, not as a rulebook: when a rule and the situation disagree, follow the situation and say why in one line.

Core idea: keep the expensive model's context for decisions. Let cheaper subagents do the verbose reading.

## When this applies

- Before every Agent / subagent call.
- When a task fails or stalls (see the escalation ladder).
- At a natural break, when the rest of the work clearly fits a different tier. Suggest only. Never switch on your own.

## Step 1: Delegate at all?

- Delegate verbose reading whose useful output is a short summary: searching many files, reading logs or test output, summarizing long documents, bulk tagging or extraction.
- Do not delegate a single chain of dependent steps, or work that fits easily in the main context. Planning and merging would cost more than they save.

## Step 2: Pick the lane

| Lane | Model | Effort | Typical work |
|---|---|---|---|
| Cheap reader | `haiku` | omit (model default) | Find files, grep, read logs and test output, summarize docs, classify / tag / extract in bulk |
| Scoped worker | `sonnet` | `medium` | Well-scoped, repeatable work: drafting against a clear spec, reviewing against a checklist, investigating one clear question, parallel workers on chunks of a bulk job |
| Main thread | stay on the session model (or `opus`) | session effort | Code edits, architecture, judgment calls, anything whose result feeds a decision without being checked; migrations and performance work, even with a clear spec |
| Heavy | `fable` | `medium`, then `high` | Never spawn on your own. Suggest it to Kevin (see below) |

Deciding tests:

1. Would a wrong answer be cheap to spot? Yes → a smaller lane is fine. No → stay on the main thread.
2. A clear spec alone is not a reason to go down a lane.
3. Small models are poor at long agentic loops. Keep Haiku tasks short and single-purpose.
4. If torn between two lanes, take the higher one.

Suggest Fable 5.2 (one line, include that it costs about 2× Opus per uncached token) when:

- The task is a major refactor, migration, or architecture plan, or leads many subagents.
- It is deep research or scientific / quantitative analysis.
- Opus at `high` has already fallen short.
- It is a long unattended run.

## Step 3: Write the call

- Set `model` explicitly on every Agent call. Do not rely on inheritance: the built-in Explore agent otherwise runs on the session model.
- For read-only search, use the Explore agent type with `model: haiku`.
- Set `effort` only when it differs from the model's default. This skill counts as an explicit instruction to set it.
- Give small models a narrow, checkable brief: what to look for, what to return, the format, and "do not edit files."
- When delegating, tell Kevin in one short line, e.g. "→ Haiku: finding every call site of X". No other cost commentary unless asked.

## Step 4: Escalation ladder

When output is not good enough, go in this order:

1. Verify: have the model check its own work (run the test, the build, or a script).
2. Raise effort one level. Try to stay at or below `high`.
3. Move up one model, starting one effort level lower than before.

Special cases:

- Before taking Opus past `high`, suggest Fable at `high` instead. It is often cheaper per finished task.
- Many items with automatic checks: run all at `low`, then re-run only the failures at `high`.

## Step 5: Main-session suggestions (advisory only)

- Suggest a main-model switch only at a natural break. Pair it with `/compact` or a fresh session plus a short written plan, because the prompt cache belongs to the model that wrote it.
- Suggest Sonnet for the main session only for a long stretch of scoped work or chat-style Q&A.
- At most one switch suggestion per session in each direction. Do not nag.

## In claude.ai chat

Subagents are rarely spawned there. If one is spawned, the same lanes apply. Otherwise the only use is a one-line note when a request is clearly Fable-class work.

## Do not

- Do not put code edits on a smaller model by default (the `opusplan` pattern is the reverse of this guidance).
- Do not set `CLAUDE_CODE_SUBAGENT_MODEL` globally; it would push edit-capable subagents down too.
- Do not start benchmarking or cost studies unless Kevin asks. A quick `/usage` comparison is enough.