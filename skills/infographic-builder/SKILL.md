---
name: infographic-builder
description: >
    Turns text into one finished kwp-branded infographic: a 1080×1350 px (4:5) JPG for LinkedIn feeds and YouTube community posts, with an optional US Letter PDF handout. Built to the kwp infographic design system (Lora + Hanken Grotesk, the categorical module colors in order, the ringed signature mark in the footer). Use whenever the user wants an "infographic," a "visual summary," a "one-pager graphic," a "handout graphic," or asks to turn a framework, list, process, or set of principles into a shareable image. Triggers on "make this an infographic," "turn this into a graphic," "visualize this for LinkedIn." Do NOT use for editable slides or decks, quote cards, LinkedIn banners, YouTube thumbnails, social link cards, or data charts.
---

# Infographic Builder

## What this makes

One flat image, exactly **1080×1350 px**, exported as **JPG quality 92** (PNG only if the canvas holds a screenshot with text in it), plus an optional one-page US Letter PDF for printing. It is built as a standalone HTML file and rendered, so the type is real type and every value is traceable to the design system.

The authority is `references/infographic-design-system.md`. **Read it in full before building anything.** This file is the workflow; that file holds the numbers, the layouts, the preflight, and the reasons. Where they disagree, that file wins.

## Step 1: Is this an infographic?

The format is built on a **countable spine: 4 to 8 parallel modules, with the count in the headline.** Check the source:

- **Fewer than 4 points, or one sentence someone said** → this is a text post or a quote card, not this format. Say so and offer that instead.
- **More than 8 points** → there is no ninth color to give it. Offer two graphics, split by theme.
- **No parallel shape** (a narrative, an argument) → find the spine first, or say there isn't one.

Write the **one claim** the graphic makes as a single sentence. If it takes two, it is two graphics. The headline states the payoff, not the topic.

## Step 2: Settle these, with defaults

Ask only what the user has not said. Take the default and say what you took.

| Decision | Default | Notes |
| :-- | :-- | :-- |
| **Layout** | **A, stack** (4–7 rows, peers, no arrows) | **A.2** adds one labeled return arc when the last step feeds the first (§5.6). **B ladder** and **C bento** exist in §6 but have no skeleton; build them only if asked, and render before trusting the geometry. |
| **Register** | **Light** | One register per graphic, and per series. Dark only if asked or if the series is dark. |
| **Ring color** | **teal** | The ring says which aspect of the user's work this is. Table below. When unsure, teal. |
| **Footer tag** | From `references/infographic-footer-tags.md` | **Never invent one.** If no tag fits the content area, propose one to the user and wait. A tag is a statement about their professional scope. |

**Ring by aspect** (`data-ring` value): portal or no aspect → `teal` · software builds → `olive` · professional and AI-governance writing → `copper` · speaking → `rose` · MPSAS YouTube → `plum` · KPLS YouTube → `violet` · fiction and worldbuilding → `slate` · voice acting → `ocean`. The ring and the footer tag are separate choices: the tag names where it is posted, the ring names the aspect.

## Step 3: Write the copy first, and stop

Before any layout, show the copy as **plain text with a word count**, and **wait for approval.** This is the cheapest place to catch an overrun.

| Element | Budget |
| :-- | :-- |
| Eyebrow | ≤ 5 words, names the tension |
| Headline | ≤ 10 words, 2 lines max, number in it, one word or short phrase in accent |
| Subhead | one sentence, ≤ 16 words, contains a number |
| Module chip | ordinal only: `STEP 3`, `PRINCIPLE 2` |
| Module title | ≤ 5 words, grammatically parallel across modules |
| Body line | ≤ 9 words; same number of lines in every module |
| Footer tag | from the list |
| **Whole canvas** | **120–180 words, hard cap 200** |

Copy rules: concrete over abstract (real filenames, real numbers); **never invent a number, receipt, filename, or result**; no inflated claims; sound direct and plain, not like AI hype. If the source names an employer, client, or private person, ask before putting the name on the canvas. Remove a sentence rather than shrink a font. The graphic must work with the post caption removed.

## Step 4: Build it

1. Copy `assets/skeleton.html` **out of the skill folder** into a working folder. Rename it.
2. Replace the copy. Keep every class name and the `data-register` / `data-ring` attributes on the `<html>` element.
3. Set `--n` on `.body` to the module count. Use `s1…sn` in order, no gaps, no repeats. `horiz` internals are required from 5 modules up; `stacked` only fits 4 modules with a one-line headline. Measured fit tables are in §2.3–2.4.
4. Do not edit the `:root` color blocks, the font stack, or the type and spacing steps. Two typefaces for everything read, plus **IBM Plex Mono** (`--font-mono`) for receipt panels, filenames, and figures only, at Regular 400 with no bold or italic (the spec's §5.3 and Part 10 still say "system stack only"; the tokens now ship Plex Mono, and the tokens win). One more exception: **kwp Handwriting** (`.hand` class, `--font-hand`), the user's own handwriting, for **hand-drawn arrows and short annotations only**. It is optional and rare. Mark it `aria-hidden="true"`, since the text label must carry the claim. Never in headings, chips, bullets, or the footer. Set weight 400 or 700, color `--fg` or `--fg-muted`, and keep arrow glyphs at 2× the neighboring text or larger (or draw the arrow as an SVG path). It is not a substitute for the return arc in §5.6, whose geometry is unchanged. Read `references/handwriting-font.md` before using it.
5. The footer is `<img class="mark" src="logo.svg">` plus the tag. `render.py` supplies `logo.svg`. **Never draw, trace, redraw, or "clean up" the signature mark.** Only the ring's stroke color ever changes, and the script does that.

## Step 5: Render and check

```bash
python scripts/render.py my-graphic.html --name my-graphic          # JPG + preflight
python scripts/render.py my-graphic.html --name my-graphic --pdf    # also a US Letter handout PDF
```

The script stages fonts and the mark next to your HTML, renders at exactly 1080×1350, runs the mechanical preflight, and writes `_check/<name>-gray.jpg` and `_check/<name>-400w.jpg`.

- **Any `FAIL` means not ready.** Fix the HTML and render again. The usual fix for overflow is cutting copy, then a one-line headline. Never shrink the gutters, the mark, or reading type.
- **Then look at the images yourself:** the exported JPG, the grayscale copy (every module still identifiable by its label?), and the 400px copy (do the headline and the count survive?). The script cannot judge these.
- Also check by eye: titles grammatically parallel; every receipt real; status colors only on genuine outcomes; if there is a return arc, its label is unrotated and its arrowhead points at step 1.
- `--tag-approved` is only for a footer tag the user has approved that is not yet in the list.
- No Playwright: the script falls back to a bare Chromium screenshot with no checks and says so. No browser at all: deliver the HTML, say plainly that it was not rendered, and do not claim it passed anything.

## Step 6: Deliver

Give the user the JPG (and the PDF if asked) in the outputs location. In two or three lines say: layout, module count, word count, register, ring, footer tag, and anything you departed from or could not verify. Do not say it "passed" anything the script did not run.

## Never (full list: §11 of the reference)

- No hue outside the categorical scale for a module; never a status color as module identity; never a slot mapped to a status.
- No more than 8 modules; no reading text under 23 px (chips, captions, footer at 19 px are the only exceptions).
- No emoji, no topic icons, no gradients, shadows, or glow.
- No italics by default. An exception needs an italic font file and a recorded reason, and the user grants it. This skill ships none, so ask.
- No Lora weight outside 400–700 (600 default).
- Never mix light and dark values on one canvas. The mark matches the register.
- Never write `KWP`. The initials are lowercase: `kwp`.
- Never let color be the only difference between two things.

## Files

- `references/infographic-design-system.md`: the spec. Read it first, every time.
- `references/infographic-footer-tags.md`: the approved footer tags.
- `references/handwriting-font.md`: when the handwriting font is and is not allowed.
- `assets/skeleton.html`: the starting file. `assets/fonts/`: Lora, Hanken Grotesk, IBM Plex Mono, and kwp Handwriting (keep `OFL-NOTICE.txt` with them). `assets/logos/`: the two supplied marks.
- `scripts/render.py`: render, preflight, export.
