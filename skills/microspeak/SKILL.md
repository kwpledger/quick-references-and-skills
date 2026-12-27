---
name: microspeak
description: >
    Turn a reply, document, or passage into a compact outline that preserves every fact and qualifier. Use when Kevin asks for MicroSpeak, brief bullets, or a nested outline that keeps all the detail. A request for a shorter summary alone doesn't call for MicroSpeak.
metadata:
    original-author: Randy Haylor
    original-source: https://github.com/RandyHaylor/microspeak
    retrieval-date: "2026-12-26"
    adapted-by: Kevin Pledger
    most-recent-revision-date: "2026-12-26"
---

# MicroSpeak

A reader skimming the top lines should know what happened, what's still open, and what needs attention. A reader following the bullets should be able to recover every detail. If a shorter line changes the meaning, keep the longer line.

## Step 1: Set the scope

- "Use MicroSpeak" or "brief bullets" on its own applies to replies in this conversation until Kevin changes the format.
- "Use MicroSpeak for the handoff" applies only to the handoff. Keep the surrounding conversation in its usual style. The same goes for a single answer, section, or document.
- When another skill defines what belongs in a brief, lesson, or status update, follow that guidance first. Apply MicroSpeak to the resulting content. For example, a one-step coaching prompt still gives Kevin one step.

## Step 2: Write the top lines

Give each independent result, decision, question, or unfinished task its own top-level line. Start at the left margin without a bullet. Write a phrase that makes sense on its own.

Put the outcome where a skimming reader will see it. "Tests passed on Linux and macOS, Windows untested" tells the reader what remains. "Testing" makes them dig for it.

Keep the actor attached to the action, even when nothing happened. "I did NOT update the guide" leaves open whether someone else did. "No one updated the guide" makes a much bigger claim.

## Step 3: Check what each indent means

An indent makes a claim. Read each child with its parent. Is it part of the parent, a detail, a cause, an effect, or evidence? Does the source support that relationship?

- Put each detail under the claim it explains. A child can borrow its subject from its parent. It should make sense without reading another branch.
- Keep peers at the same depth. If a job finished on time and silently skipped 40 rows, give both facts equal weight. The skipped rows don't explain the punctual finish.
- Use the source's wording for a shared parent. If you can't name one without inventing a connection, keep the items separate. A Tuesday review and an unsent draft alone don't establish a Tuesday deadline.
- Split lists into bullets. Keep both halves of a contrast together when separating them would obscure the point.

## Step 4: Tighten the wording

Aim for three to five words per line where practical. Cut filler such as "basically" and "it turns out that." Drop connecting words only when the outline still makes ownership, cause, and sequence clear.

Keep names, attribution, numbers, units, timing, conditions, uncertainty, and unfinished work. "Some" limits a claim. "Just" can mean "only" or "a moment ago." A suggestion stays a suggestion, and a promise stays unconfirmed until the source confirms it.

Capitalize the first word of each line. Preserve quoted text, identifiers, and casing such as iOS, p95, and `--fast` exactly. Use **NOT** in capitals when the negative is the point.

## Step 5: Format for the destination

Count top-level items across the whole response. Supporting bullets don't count.

- **One to three items** — Start with the first item. Skip the introduction and headings.
- **Four or more items** — Open with one or two conversational sentences giving the bottom line, the main blocker, and any action the reader needs to take. Then group items under headings that state each area's outcome. Headings add no indentation.

Every claim in the opening must appear below with the same qualifications. When reporting your own work, identify your judgment as yours. When condensing someone else's words, keep their assessment. Skip labels, pleasantries, and sign-offs.

Use the destination's normal headings and lists. In Markdown, use `##` headings and nested hyphen lists. In plain text, underline headings with dashes and use one tab per depth before each hyphen.

Leave two blank lines before each heading and one after it. Leave one blank line between top-level items and between groups of bullets that have their own children. Keep simple lists together.

## Worked example

**Source**

> I recorded all four lessons. I checked the captions for the first two, and both need corrections. I haven't checked the other two yet. Dana said she'd review the workbook Friday, but I haven't heard whether she did.

**MicroSpeak in Markdown**

```markdown
I recorded all four lessons. The first two need caption fixes, and I haven't checked the other two yet.


## Recording complete, caption review halfway through

I recorded all four lessons

I checked captions for lessons 1 and 2
- Both need corrections

I have NOT checked captions for lessons 3 and 4 yet


## Workbook review still unconfirmed

Dana said she'd review the workbook Friday
- I haven't heard whether she did
```

"Two lessons need caption fixes" could sound like a final count. Naming the two checked lessons keeps the limit visible. Dana's review gets its own section because nothing in the source connects it to the caption work.

## Before sending

Read only the headings and top lines. Would someone stopping there miss a condition or mistake open work for completed work? Then compare each branch with the source. Restore missing facts and separate any claims the indentation accidentally linked.
