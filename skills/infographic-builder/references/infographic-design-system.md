> **Skill note (newer than this file):** `--font-mono` is now **IBM Plex Mono, Regular 400 only**, shipped at `assets/fonts/ibm-plex-mono-latin.woff2` (tokens v0.12.0). Where §5.3, §8.3 and Part 10 say the mono is a system stack with no font file, the tokens win. `kwp Handwriting` (§3) ships too.
>
> **Vendored from `kwpledger-design` v0.15.0 (commit 388f875). Do not edit.** Change it upstream and re-vendor. Links to other files in that repo (SPEC, PALETTE, logo-usage, examples/) do not resolve here: every value this skill needs is already in this file or in `SKILL.md`.

# Read this before every infographic.

The kwp infographic system — a 1080×1350 portrait format for LinkedIn and YouTube.

This is a **layer-3 consumer** of [the kwp design system](SPEC.md). It defines nothing new about color, type, or spacing; it decides how those settled values get arranged on one fixed canvas. Where this document and [SPEC.md](SPEC.md) disagree, SPEC.md wins.

Values here are correct as of the tokens at this commit. Hex is copied from [PALETTE.md](PALETTE.md) so this file can be pasted into a tool that cannot take a dependency — which is the normal case, since these get built in ChatGPT.

---

## 0. Scope

**1080×1350 exactly.** That is the native 4:5 LinkedIn targets and YouTube community posts accept without resampling. Any other width — even ten pixels off — gets soft-scaled on upload, which costs the hairlines and the smallest type first. Everything below derives from `--ig-w: 1080`; treat it as fixed, not as a default.

**This format is not a YouTube thumbnail.** A thumbnail is 1280×720, carries three to five words, and is read at 210px wide. Nothing in this document applies to one. Use this for LinkedIn feed posts, LinkedIn document-post covers, YouTube community posts, and the end-of-video card. A separate spec covers thumbnails when you get to them.

---

## Part 1 — The methodology, reverse-engineered

Three reference infographics were analyzed: a dark five-step process graphic, a light seven-row framework graphic, and a light bento-grid "starter pack." They differ in palette, layout, and density. Underneath, they run the same nine moves.

### 1.1 The nine moves

| # | Move | How the references do it |
| :-- | :-- | :-- |
| 1 | **A frame, not a bleed** | All three inset the content inside a visible border or a contrasting frame. The graphic reads as an object, not a screenshot. |
| 2 | **Eyebrow → headline → promise** | Small caps tension line ("STOP DESIGNING IN CANVA"), then the headline, then one sentence naming the payoff with a number in it ("under 5 minutes"). |
| 3 | **An enumerable spine** | 5 steps / 7 layers / a fixed pack. The count is in the headline. The reader knows the shape before reading a word of body. |
| 4 | **Parallel modules** | Every module is the same internal shape: label chip → title → 2–3 short lines. Deviating once breaks the scan. |
| 5 | **Color as wayfinding** | Each module gets a distinct hue from a small ordered set. The hue says "new module," never "important" or "bad." |
| 6 | **Every module is also labeled in text** | "LAYER 3", "STEP 2". The color is never the only thing distinguishing the module. |
| 7 | **A receipt beside every claim** | Terminal windows with real filenames, mini screenshots, icon triads. Each abstract claim sits next to a concrete artifact. This is the single biggest driver of credibility and the one most often skipped. |
| 8 | **Directed flow, only when there is one** | The process graphic uses dashed arrows between steps. The framework and pack graphics do not — their modules are peers. Arrows are claims about sequence; do not draw them decoratively. |
| 9 | **Attribution bar** | Footer rule, name on one side, what-you-help-with on the other. Same position every time, so a series accumulates recognition. |

### 1.2 What the references get wrong for our purposes

- **The traffic-light window chrome.** Red/amber/green dots as decoration. Our system reserves those three hues for actual outcomes (SPEC §5). Reused as chrome, they stop meaning anything. Our receipt panels use neutral dots — see §5.3.
- **Icon soup.** Two of the three lean hard on stock icon sets. Generated icons come back inconsistent in stroke weight, optical size, and metaphor, and there is no kwp icon system to hold them to. **We ship no icons in v1** — see §5.7.
- **Density creep.** The bento reference runs ~250 words. That works in a tighter sans at high chroma. It does not work in Lora at our chroma ceiling. Our budget is §7.4.
- **Saturation.** All three sit well above chroma 0.091. We do not follow them there. Our differentiation comes from lightness discipline and type, not volume.

---

## Part 2 — The canvas

### 2.1 Constants

| Constant | Value | Note |
| :-- | :-- | :-- |
| `--ig-w` | `1080px` | §0 |
| `--ig-h` | `1350px` | 4:5 |
| Root font size | `20px` | Makes the SPEC rem scale land on whole pixels. Everything below is derived, not invented. |
| Page gutter | `50px` | `--space-l` |
| Content width | `980px` | `1080 − 2×50` |
| Column gap | `20px` | `--space-s` |
| Card radius | `14px` | Domain-layer decision, §10 |
| Chip radius | `8px` | |
| Hairline rule | `1px` `--border` | |
| Module card edge | `2px` `--data-n-border` | 2px, not 1px — see §4.4 |

### 2.2 Derived column widths

| Grid | Column width |
| :-- | :-- |
| 2 equal | `480px` |
| 3 equal | `313.33px` |
| Claim + receipt (60/40) | `576px` / `384px` |
| Stack + return channel | `810px` / `150px` |

Express these as `fr` units in CSS; the pixel values are here so you can sanity-check a render.

### 2.3 The vertical budget

1350px, allocated. Blow this and the graphic gets cramped at the footer, which is where every overrun lands.

| Zone | Height | Contents |
| :-- | :-- | :-- |
| Top margin | 50 | |
| Header | **148–277** | Eyebrow 24 · gap 10 · headline · gap 15 · subhead. Headline: 60 (1 line @ 57px), 76 (1 @ 72), 120 (2 @ 57), 151 (2 @ 72). Subhead: 38 (1 line @ 28px/1.35), 76 (2 lines). |
| Divider | 61 | 30 · 1px rule · 30 |
| **Body** | **751–880** | The modules. This is your whole working area. What is left after the other zones. |
| Footer | **161** | 30 · 1px rule · 20 · the 110px mark (§5.8) |
| Bottom margin | 50 | |

The body zone, then, depends on two wrapping decisions. Measured in Chromium with the §8.3 skeleton and the shipped fonts:

| Headline | Subhead 1 line | Subhead 2 lines |
| :-- | :-- | :-- |
| 1 line @ 57px | **880** | 843 |
| 1 line @ 72px | 865 | 827 |
| 2 lines @ 57px | 821 | 783 |
| 2 lines @ 72px | 789 | **751** |

**Headline and subhead wrapping are the only legitimate ways to buy vertical space.** Do not shrink the gutters, the mark, or the reading type.

**These figures replace an earlier budget that no render could meet** (corrected 2026-09-28). It gave the footer 80px — one 19px line — and so a fixed 833px body. The footer has carried the 110px long mark since the examples were built, and it measures 161. That 81px went unaccounted, and it came out of the body. The published examples measure 823–829, never 833. `policy-to-practice-loop` recorded the gap in its README but did not carry it back here. The first graphic another tool built from this document took the old §2.4 at its word: a two-line headline over four stacked modules. It clipped the signature off the bottom of the canvas.

### 2.4 Module heights, by count

Two numbers decide whether a count fits: the **share** each module gets, and the **minimum** its internals need.

**The share** is `(body − 20 × (n − 1)) / n`, with 20px gaps. At the two ends of the §2.3 table:

| Modules | Share at 821 (2-line 57px headline, 1-line subhead) | Share at 880 (1-line 57px headline, 1-line subhead) |
| :-- | :-- | :-- |
| 4 | 190 | 205 |
| 5 | 148 | 160 |
| 6 | 120 | 130 |
| 7 | 100 | 109 |
| 8 | 85 | 93 |

821 is the configuration of most published examples, which measure 823.

**The minimum** depends on the module internals (§5.2). These are measured with a one-line title and one-line bullets. A title that wraps adds 41px.

| Internals | Minimum height |
| :-- | :-- |
| **Stacked**, 20px padding | 171 with 1 bullet · 203 with 2 · 235 with 3 |
| **Horizontal**, 20px padding | 170 with 1–3 bullets. The chip-and-title column sets the height. |
| **Horizontal, no vertical padding**, content centered in a fixed row | ~88: chip 33 · gap 10 · title 41 · borders 4. This is what `policy-to-practice` does at 7 rows of 100px. |

Put together:

| Modules | Viable |
| :-- | :-- |
| 4 | Horizontal internals at any headline. Stacked with 2 bullets only at the 880 configuration. **A 2-line headline plus four stacked two-bullet modules overflows** by ~50px at 57px, and by ~80px at 72px. |
| 5 | Horizontal, no vertical padding. At 20px padding, even horizontal internals need 930px and no configuration gives that. |
| 6 | Horizontal, no vertical padding |
| 7 | Horizontal, no vertical padding. One or two lines of body each. |
| 8 | Horizontal, no vertical padding, and only with a 1-line headline. The 821 share (85) is under the 88 minimum. |

**These replace an earlier table** built on the 833 body of §2.3's superseded budget (corrected 2026-09-28). It called four modules "roomy — title + 3 bullets, stacked internals", but that needs 1,000px. It called five "comfortable" with two bullets, but that needs 1,095 stacked. No render bore either out.

**Eight is the hard maximum** and it is not an aesthetic limit — it is the number of categorical slots the system has (SPEC §4.1). A ninth module has no color to be. If you need nine, you need two graphics.

**Four is the practical minimum.** Below four, this format is doing less than a well-set text post.

---

## Part 3 — Type

Two families. No third, with one named exception: `--font-hand` (kwp Handwriting), for hand-drawn arrows and annotations only — see [handwriting-font.md](handwriting-font.md). Lora at **SemiBold 600** by default; another weight in its 400–700 range when there is a reason for it. Outside that range the renderer synthesizes the weight, and synthesized Lora looks subtly broken in a way nobody can name.

### 3.1 The ladder

The SPEC type scale (§3), taken at its large-screen end with a 20px root, plus one step extended at the top. Extending a scale at the ends is explicitly safe under SPEC §11.

| Step | px | Family / weight | Used for |
| :-- | :-- | :-- | :-- |
| `--ig-step-5` | **72** | Lora 600 | Headline, ≤6 words |
| `--ig-step-4` | **57** | Lora 600 | Headline, 7–10 words |
| `--ig-step-3` | **45** | Lora 600 | Rare. A single pull-quote or a 4-module title. |
| `--ig-step-2` | **36** | Lora 600 | Module titles |
| `--ig-step-1` | **28** | Hanken Grotesk 400 | Subhead |
| `--ig-step-0` | **23** | Hanken Grotesk 400/600 | Body, bullets — **the floor for anything read as a sentence** |
| `--ig-step--1` | **19** | Hanken Grotesk 600, caps, `0.10em` tracking | Chips, receipt captions, footer only |

### 3.2 Why 23px is the floor

At 1080px wide the image displays about 555px in a desktop LinkedIn feed. A 23px canvas pixel becomes ~11.8px on screen. A 19px one becomes ~9.8px — legible as a short uppercase letterspaced label, not as a sentence. That is the entire reason for the split: **step--1 is for labels, step-0 is the smallest thing anyone reads left-to-right.**

### 3.3 Leading and measure

| Context | Line height | Max measure |
| :-- | :-- | :-- |
| Headline (step-4/5) | 1.05 | ~35 chars/line |
| Subhead (step-1) | 1.35 | ~70 chars/line |
| Module title (step-2) | 1.15 | ~28 chars/line |
| Body / bullets (step-0) | 1.40 | ~52 chars/line |
| Chips (step--1) | 1.00 | ~18 chars |

Never justify. Never hyphenate. Never letterspace Lora.

### 3.4 Emphasis

Bold within a body line uses Hanken Grotesk 600, and never more than one phrase per module. Colored emphasis inside the headline uses `--accent` on a **word or short phrase**, never a whole clause — the reference graphics all do this and it is the cheapest way to give a headline a focal point.

**Italics in Lora titles are discouraged, not forbidden** (Kevin, 2026-10-16): an exception needs a reason. **Italics in Hanken Grotesk subtitle and body text are allowed** (Kevin, 2026-10-16); it ships a real italic.

---

## Part 4 — Color

### 4.1 Pick one register per graphic, and per series

Light and dark are authored separately and are not derivable from each other (SPEC §4.5). One canvas is one register. **Never mix a light-mode value into a dark canvas.**

Pick one register for a whole series and stay in it. Alternating light and dark across a run of posts reads as inconsistency, not variety.

### 4.2 The two registers

| Role | Light | Dark |
| :-- | :-- | :-- |
| Canvas | `#fbfaf8` | `#0a1420` |
| Card | `#ffffff` | `#10202f` |
| Text | `#1a1917` | `#e6ecf2` |
| Secondary text | `#5c5a57` | `#9aabbb` |
| Accent | `#0d5c58` | `#5fbdb4` |
| Rules and edges | `#e3e0da` | `#1e3245` |

### 4.3 Module colors — the categorical scale, in order

Take slots **in order**: three modules use 1, 2, 3. Not your three favorites. Consistent ordering is what makes two different graphics read as the same person's work.

**Light mode**

| Slot | Fill | Text | Edge |
| :-- | :-- | :-- | :-- |
| 1 | `#fbd3cf` | `#5f3531` | `#eaaba5` |
| 2 | `#f6d8c0` | `#5a3a1e` | `#e2b38d` |
| 3 | `#e2e0be` | `#474419` | `#c4c188` |
| 4 | `#c9e7ce` | `#284c30` | `#9ccca4` |
| 5 | `#bde6f2` | `#0d4a57` | `#84cadd` |
| 6 | `#d4ddfd` | `#384063` | `#aebbef` |
| 7 | `#e7d6f5` | `#4c395b` | `#cdb1e2` |
| 8 | `#f6d2e5` | `#5a344a` | `#e2abc9` |

**Dark mode**

| Slot | Fill | Text | Edge |
| :-- | :-- | :-- | :-- |
| 1 | `#4a2825` | `#f8c6c1` | `#784541` |
| 2 | `#462c16` | `#f2ccaf` | `#724b2b` |
| 3 | `#373412` | `#d9d7ab` | `#5b5726` |
| 4 | `#1e3a24` | `#bae0c0` | `#376040` |
| 5 | `#083944` | `#a9deed` | `#1a5f6e` |
| 6 | `#2b314d` | `#c8d2fb` | `#49527c` |
| 7 | `#3b2b47` | `#e0caf1` | `#614a72` |
| 8 | `#462839` | `#f1c6dd` | `#71455e` |

These slots carry **no meaning**. Slot 1 is not "the urgent one." It is the first slot.

### 4.4 The two card modes

**Neutral card — the default.** Card fill is `--surface-card`, edge is a **2px** `--data-n-border`, module title is `--data-n-fg`, body is `--fg`, secondary is `--fg-muted`. The chip carries the tint. This keeps the full three-level text hierarchy and keeps five pastel rectangles from turning the page into a swatch book.

**Tinted card.** Card fill is `--data-n-surface`, edge is `--data-n-border`, title is `--data-n-fg`, body is `--fg`. Use for bento layouts where the card *is* the module, or for one highlighted module among neutrals. Never more than three tinted cards on one canvas.

Edges are 2px rather than 1px because at feed scale a 1px hairline on a 1080px canvas resolves to half a screen pixel and disappears. This does not change what the border tokens claim: they are reinforcement on an element already identified by its label, not a WCAG 1.4.11 boundary (SPEC §7.2).

### 4.5 Measured contrast for the pairings this format introduces

The gated pairs in SPEC §7 cover `--data-n-fg` on its own surface and on the page. Neutral cards and tinted cards introduce four pairings outside that set. Measured with `tools/color.mjs` against the tokens at this commit:

| Pairing | Light | Dark |
| :-- | :-- | :-- |
| `--data-n-fg` on `--surface-card` | 9.69 – 10.37 | 10.90 – 11.43 |
| `--fg` on `--data-n-surface` | 12.77 – 13.22 | 10.47 – 10.88 |
| `--fg-muted` on `--data-n-surface` | 5.00 – 5.17 | 5.29 – 5.50 |
| `--accent` / `--fg-muted` on `--surface-card` | 7.81 / 6.87 | 7.42 / 7.02 |

All clear WCAG AA. **`--fg-muted` on a tinted card is the thin one at 5.00:1** — fine at step-0 and above, but do not put step--1 text in it. Prefer `--data-n-fg` for the smallest type on a tinted card.

These are not gated by `npm run verify`. **If any categorical value changes, remeasure this table.**

### 4.6 Status colors — outcomes only

For do/don't columns, before/after, right/wrong. Never for module identity, and never mapped onto a numbered slot in either direction (SPEC §5.1).

| | Light fill / text / edge | Dark fill / text / edge |
| :-- | :-- | :-- |
| Danger | `#fccac3` `#63322d` `#e29c94` | `#572d29` `#fbc1b9` `#8c5049` |
| Warning | `#eed3ae` `#583c0d` `#d1aa73` | `#4d3510` `#eccba0` `#7e5c28` |
| Success | `#bde3c4` `#224d2d` `#8ac195` | `#204329` `#b2deba` `#3e704a` |

There is no info color. Neutral informational callouts are `--accent` on a normal card.

### 4.7 The rule that outranks everything above

**Color is reinforcement, never the sole carrier of meaning.** Every color-coded module carries a text label. A green check with no word beside it is not acceptable output, however good it looks.

Practical consequence for this format: if you converted the graphic to grayscale, every distinction it makes must survive. Test it — it takes five seconds and catches the failure every time.

### 4.8 No gradients, no shadows, no glow

Flat fills, flat edges. A gradient has no token, cannot be verified, and drifts a color off its authored lightness — the same failure mode as gamut clipping (SPEC §4.7). Depth comes from the card fill sitting above the canvas fill, which is what the two surface tokens are for.

---

## Part 5 — Components

### 5.1 Header

```
EYEBROW              step--1, caps, 0.10em tracking, --accent
Headline             step-5 or step-4, Lora 600, --fg, one phrase in --accent
Subhead              step-1, Hanken Grotesk 400, --fg-muted, one sentence
──────────────────   1px --border, full content width
```

The eyebrow names the tension. The headline names the thing. The subhead names the payoff and contains a number.

### 5.2 Module card

```
┌─ 2px --data-n-border, radius 14, fill --surface-card ────┐
│  padding 20px                                            │
│  [CHIP]                     step--1 caps on data-n tint  │
│  Module title               step-2, Lora 600, data-n-fg  │
│  • bullet                   step-0, --fg                 │
│  • bullet                                                │
└──────────────────────────────────────────────────────────┘
```

**Chip:** fill `--data-n-surface`, text `--data-n-fg`, 1px `--data-n-border`, radius 8, padding `6px 14px`. Contains the ordinal and nothing else: `STEP 3`, `LAYER 5`, `PILLAR 2`. Three words maximum.

**Bullets:** a 6px round dot in `--data-n-border`, 14px from the text. Never a hyphen, never an emoji, never a checkmark unless the semantics are genuinely success/failure — in which case use the status tokens and a word.

From 5 modules up, and at 4 unless the headline and subhead both fit on one line, use **horizontal internals**: chip and title in a 300px left column, bullets in the remaining 660px. §2.4 has the measured reasons. At 5 or more, drop the module's vertical padding to 0 and center the content in a fixed row (`grid-template-rows: repeat(n, 1fr)` on the body). This is what makes the tighter counts survive, and the seven-row reference does exactly this.

### 5.3 Receipt panel

The credibility move from §1.1 #7. A card showing the concrete artifact behind the claim: a file, a snippet, a number, a real screenshot.

```
┌─ 1px --border, radius 14, fill --surface-card ───────────┐
│  ● ● ●   filename.md          title bar, --surface tint  │
├──────────────────────────────────────────────────────────┤
│  content — mono, step-0 or step--1, --fg                 │
└──────────────────────────────────────────────────────────┘
```

**The three dots are neutral** — all three in `--border`, or omitted. Not red/amber/green. Those hues mean "failed / needs attention / succeeded" in this system, and spending them on window decoration is how a status layer quietly turns into a palette (SPEC §5.6).

**Every receipt is real.** A screenshot of a thing that exists, a number you can source, a filename you actually use. Invented receipts are the fastest way to lose the credibility the panel exists to buy.

Caption below the panel: step--1, `--fg-muted`, one line, describing what the reader is looking at.

### 5.4 Comparison block

Two columns, `--success` left and `--danger` right, each with a heading word — "Track this" / "Ignore this". The heading word is mandatory. The color is the reinforcement.

### 5.5 Connectors

Dashed 2px lines in `--border`, with a solid arrowhead in the `--data-n-border` of the module being pointed *at*. **Only when there is a real sequence.** Peers get no arrows.

### 5.6 Return path

For a framework where the last step feeds back into the first — a feedback loop, a cycle, a reinforcing effect. It runs **alongside** the stack in its own channel, never as an extra row.

```
┌────────────────────────────┐  ┐
│  module (origin or target) │  │  ╭─────╮
└────────────────────────────┘  │  │     │
┌────────────────────────────┐  │  │  R  │
│  module                    │  │  │  E  │  ← label, two lines,
└────────────────────────────┘  │  │  T  │    vertically centered
┌────────────────────────────┐  │  │  U  │
│  module (target or origin) │  │  ╰──▶──╯
└────────────────────────────┘  ┘
   810px                          150px
```

**Geometry.** The channel takes 150px off the right of the content width, with the standard 20px gap, so modules narrow from 980px to **810px**. Horizontal internals still fit comfortably: a 280px chip-and-title column, 20px gap, a **466px** body column. Those are *interior* figures — 810px of module less its 2px borders and `--space-s` padding on each side leaves 766px to divide, not 810. Row heights and the §2.4 count table are unchanged — the channel is horizontal cost only.

**The arc.** Leaves the vertical center of the origin module's right edge, bows into the channel, and ends in a solid arrowhead at the vertical center of the target module's right edge.

**Styling deviates from §5.5 on purpose.** The arc is dashed 2px in **`--fg-muted`**, not `--border`. A §5.5 connector links two adjacent modules a reader can already see are adjacent; this one spans the whole graphic and carries a labeled concept of its own. `--border` at 1.19:1 against the page is reinforcement weight, and this is not reinforcement — it is one of the things the graphic is claiming. The arrowhead still follows §5.5: solid, in the target module's `--data-n-border`.

**The label** is required — §4.7 applies to an arc exactly as it does to a card. Set it at `--ig-step--1`, uppercase, `0.10em` tracking, `--fg-muted`, stacked on two or three short lines and vertically centered in the channel, with a small padded knockout in the canvas color so the arc does not run through the type. **Never rotate it.** Rotated 19px type is unreadable at feed scale, and the channel is sized so it does not need to be.

Keep the label to **two or three words**. At 19px with `0.10em` tracking the channel holds about **11 characters per line**, so a three-word label usually needs three lines — "FEEDBACK FOR REFINEMENT" does not fit on two, because `FEEDBACK FOR` alone measures 159px. Set the breaks yourself rather than letting it wrap. Any explanation of what the loop does belongs in the subhead or in the body line of the module the arc leaves from — the channel is too narrow for a sentence.

**One return path per graphic.** Two arcs in one channel is a wiring diagram, and this format is not one.

The arc is the one element a generator reliably gets wrong, so give it the geometry directly. The snippet below is drawn for a 150×833 channel. **Your channel is the height of your measured body zone (§2.3), not 833.** `policy-to-practice-loop` measured 823 and re-derived the `y` values from module centers in the render, and you should do the same. Bottom-up (arrowhead at the bottom, into step 1):

```html
<svg class="return" viewBox="0 0 150 833" width="150" height="833" aria-hidden="true">
  <!-- out of step 7's right edge, bow right, back into step 1's right edge -->
  <path d="M 0 50 C 110 50, 110 783, 8 783"
        fill="none" stroke="var(--fg-muted)" stroke-width="2" stroke-dasharray="8 7"/>
  <!-- solid arrowhead, in the TARGET module's data border -->
  <path d="M 14 776 L 0 783 L 14 790 Z" fill="var(--data-1-border)"/>
</svg>
```

```css
.return-channel{position:relative; display:grid; place-items:center;}
.return-channel .label{
  position:relative; z-index:1; text-align:center;
  background:var(--surface); padding:var(--space-2xs) 0;   /* knockout */
  font-size:var(--step--1); font-weight:600; letter-spacing:.10em;
  text-transform:uppercase; color:var(--fg-muted); line-height:1.25;
}
.return-channel svg{position:absolute; inset:0;}
```

Flip the two `y` values in the path for top-down.

### 5.7 No topic icons in v1

**A brand mark is not an icon, and this rule is only about icons.** `logos/` holds the kwp signature marks — those are identity, they appear once, in the footer, and §5.8 governs them. What this section forbids is a *topic glyph*: the little symbol that would sit inside a module card next to "Risk Assessment" or "Tool Stack," repeated once per module.

There is no kwp topic-glyph set. A generated one comes back inconsistent in stroke weight, optical size, and metaphor, and inconsistency in a repeated element is more visible than the absence of the element. The numbered chip and the type hierarchy do the wayfinding instead.

The failure mode that matters most is the partial set: icons on four of six modules looks broken in a way that no icons at all never does. **Optional is the dangerous state** — either every module has one from a fixed set, or none does.

If a future version adds them, they arrive as a fixed drawn set with a stated stroke weight and a stated icon box, not as per-graphic generation. The §2.4 module-height table would need rechecking at that point, because an icon box costs horizontal room at 4–5 modules and vertical room at 6–7.

**Never an emoji.** Not as a bullet, not as an icon, not in the headline.

### 5.8 Footer

```
──────────────────   1px --border, full content width
[mark]  kwp          mark ~110px tall, wordmark step--1, --fg
                                        |  footer tag, step--1, --fg-muted
```

**The footer tag comes from [infographic-footer-tags.md](infographic-footer-tags.md), never from the graphic's own copy.** Parent-brand graphics carry a topic line. Graphics made for a named surface, such as a YouTube channel, carry the surface and the topic on two lines. Each graphic's README records the tag's ID. A content area with no tag gets one proposed to Kevin, not invented in the build: the tag is a statement about his professional scope, and that is his to make.

`kwp` is **lowercase, always.** The monogram is traced from a handwritten signature and that is why.

**Never let a generator draw the signature mark.** Supply the file. A model asked to "make a signature logo" will invent one, and an invented signature is worse than no signature — see `logos/PROVENANCE.md`, which is the authority on these assets.

#### Which file

The mark is chosen by **register**, and the choice is not optional. The inverted marks are white strokes with a thin dark outline: the outline reads against a mid-tone photo, but on a near-white page only about 0.8% of the mark clears 3:1, against 12.3% for the dark mark. It reads as a ghost. Full measurements in `logos/PROVENANCE.md`.

| Register | Long mark (footer lockup) | Short mark (corner badge) |
| :-- | :-- | :-- |
| Light canvas | `logo_long_ring_teal.svg` | `logo_short_ring_teal.svg` |
| Dark canvas | `logo_long_ring_inv_teal.svg` | `logo_short_ring_inv_teal.svg` |

**The ringed mark is the default**, with the ring of the graphic's aspect, and teal when it has none, per [`docs/logo-usage.md`](logo-usage.md). The ringless files (`logo_long.svg`, `logo_short_inv.svg`, and their pairs) are the exception and need a stated reason — §1.1 of that document lists the two known-good ones. Every infographic in `examples/` carries the ringed teal mark — the four that predated this rule were re-marked on 2026-09-23.

All eight marks are **true vectors and transparent**, as of the 2026-08-30 rework. The two traps this section used to list — a file with no alpha that dropped a white box on a dark canvas, and an `.svg` that was really a base64 raster — are both gone with the raster set. `logos/PROVENANCE.md` keeps them on the record as superseded; do not reach for them.

There is now **a true vector of the long signature**, which there was not before. The old constraint — "the long mark softens past roughly 500px wide, so it is a footer element and never a hero element" — was a resolution limit and it is lifted. Keeping the long mark in the footer is now a *composition* decision, which is a better reason to keep it than the one it replaces.

One new trap, and it is the only one: **the `_ring` files ship with `stroke="#0026FF"`**, an upstream placeholder at chroma 0.300 — 3.3× the system's ceiling and the loudest value that has ever touched this design system. Set the ring deliberately or use a no-ring mark. Never place a `_ring` file at the hex it arrives with.

#### Ring color is not the register switch

Some variants carry a colored ring around the initials. The ring is intended to encode **channel or section identity**; the inverted/dark choice encodes **light or dark**. Those are two independent axes and the system forbids wiring them to one switch:

> Light/dark is user preference; channel or section identity is not. Never wire them to the same switch.

So a dark-register graphic for a green-ringed channel uses the *inverted* mark with the *green* ring — not "the dark-mode version of the green one." Four combinations, not two.

**The default ring is teal**, and it is a pair of hexes rather than one: `#0d5c58` (`--teal-700`) on a light canvas, `#5fbdb4` (`--teal-300`) on a dark one. Neither serves both — `#5fbdb4` measures 2.14:1 on paper and `#0d5c58` measures 2.37:1 on a dark canvas. [`docs/logo-usage.md`](logo-usage.md) §3 carries the measurements and the reasoning.

Which ring means which *channel* is still open beyond that default, and a graphic that has no channel of its own uses the default rather than waiting for the answer.

**Navy is retired as a default, 2026-09-06.** This section used to default a light canvas to the navy ring and send dark-canvas graphics to the quote-post format's §4.2 table instead. Navy was only ever the least-bad choice available while the default was undecided: it is under the chroma ceiling but it vanishes at 1.30:1 on a dark canvas, so it could never be the answer for both registers, and a default that only works on paper is half a default. Teal is under the ceiling in both registers and is the brand's own thread. Navy remains a legal ring color; it is no longer the one you get by not choosing.

---

## Part 6 — The three layouts

Pick one per graphic. Do not blend two.

### A. Stack — for frameworks and enumerated lists

4–7 full-width rows, one categorical slot each. The seven-layer reference is this layout.

Use when the modules are **peers**. No arrows. At 6–7 rows use horizontal internals (§5.2).

Body zone 751–880px, per §2.3. At the common 821: 4 rows at 190 · 5 at 148 · 6 at 120 · 7 at 100. §2.4 says which internals each count needs.

**A.2 — Stack with a return path.** Same stack, plus a 150px right-hand channel carrying one labeled arc from the last step back to the first (§5.6). Modules narrow to 810px; row heights and the count table above are unchanged.

Use when the steps are **ordered and the last one feeds the first** — a cycle, a feedback loop, a reinforcing effect. That is a different claim from A's peers-with-no-arrows, and it is the only thing that justifies the channel. If the loop is not real, do not reserve the space.

**Reading direction is a decision, not a default.** A stack reads top-down; a ladder climbs bottom-up. Pick one and make the arc agree with it:

| | Step 1 sits | Arc runs | Arrowhead at |
| :-- | :-- | :-- | :-- |
| **Top-down** | top | bottom → top | top, into step 1 |
| **Bottom-up** | bottom | top → bottom | bottom, into step 1 |

Top-down matches how a feed image is scanned and is the safer default. **Bottom-up wins when the framework is canonically drawn that way** and your audience knows it — a ladder of inference drawn top-down will read as wrong to anyone who has seen it before, and being right for the people who know the material beats being convenient for the people who don't. Numbered chips carry the order either way, so the cost of bottom-up is smaller than it looks.

### B. Ladder — for processes and sequences

4–5 pairs, alternating sides. Each pair is a **claim card (576px)** and a **receipt panel (384px)**. Step 1's claim goes left, step 2's goes right, and so on. Dashed connectors between steps.

Use when order matters. The five-step reference is this layout, and its alternation is what keeps a vertical list of five near-identical cards from reading as wallpaper.

Four pairs at ~190px (at an 821 body) is the comfortable version. Five at ~148px needs one-line claims. No ladder has been built yet, so render before trusting either figure.

### C. Bento — for toolkits and starter packs

3-column grid, cards spanning 1 or 2 columns, mixed heights. Tinted cards, categorical slots in reading order — left to right, top to bottom, no skipping.

Use when the modules are peers of **unequal weight** and the graphic is a reference rather than an argument. Hardest of the three to get right, and the least forgiving of overwriting — it is the one that turns into a wall of text.

Body zone per §2.3. At 821: three rows of 260, or two rows of 400.

---

## Part 7 — The content plan

The layout is the easy half. This is the half that decides whether anyone stops.

### 7.1 One graphic, one claim

Write the claim as a sentence before you open anything. If it takes two sentences, it is two graphics.

The headline states the **payoff**, not the topic. "7 Layers of Agentic AI Governance" is a topic and it works because the number promises completeness. "Design tokens" is a topic and does not. "One file that stops your AI from inventing colors" is a payoff.

### 7.2 The spine must be countable

4 to 8, and the number goes in the headline. The count sets the reader's expectation of effort before they commit to reading, which is the whole transaction. A graphic without a count reads as unbounded and gets scrolled past.

The ceiling of 8 is set by the categorical scale (§2.4).

### 7.3 Parallel structure, enforced

Every module has the same internal shape: chip, title, then the same number of body lines as every other module. If module 3 needs three bullets and the rest need two, either find a third for all of them or cut module 3's to two.

Titles are grammatically parallel too — all imperative verbs, or all noun phrases. Not a mix. The reference process graphic is all imperatives ("Steal a style you love," "Lock in the system"), and that consistency is doing more work than any color choice on the canvas.

### 7.4 Word budget

| Element | Budget |
| :-- | :-- |
| Eyebrow | ≤ 5 words |
| Headline | ≤ 10 words, 2 lines max |
| Subhead | one sentence, ≤ 16 words, contains a number |
| Module title | ≤ 5 words |
| Body line | ≤ 9 words |
| Footer | ≤ 8 words total |
| **Whole canvas** | **120–180 words. Hard cap 200.** |

The bento reference runs ~250. It gets away with it in a condensed sans at high chroma. Lora at our chroma ceiling does not — the same word count reads as dense rather than generous, and the stately register is the thing we are actually selling.

**Count the words before you build.** Cutting copy after the layout exists is how a graphic ends up with 19px body text.

### 7.5 Concrete beats abstract, every time

Real filenames over "your config file." Real numbers over "significantly." A screenshot of the actual thing over an illustration of the idea. Every receipt panel (§5.3) is an instance of this rule; the rule applies to body copy too.

### 7.6 The graphic must work with the caption removed

It gets reposted, screenshotted, and embedded. Nothing essential lives in the post text.

---

## Part 8 — Building one

### 8.1 The pipeline

Author a **standalone HTML file** at exactly 1080×1350, render it, export JPG at quality 92 (or PNG if it contains a screenshot with text in it). HTML because the values above are CSS values, the type is real type, and the whole thing is diffable and re-renderable when a token changes. A design tool would make each graphic a hand-placed one-off.

### 8.2 Fonts, in ChatGPT

The two woff2 files live in `fonts/` in this repo. Options, best first:

1. **Upload `lora-latin.woff2` and `hanken-grotesk-latin.woff2` alongside the HTML** and reference them relatively. Correct type, no network.
2. **Base64-embed them** into the HTML as data URIs. Self-contained, larger file.
3. **Accept the fallbacks** — Georgia for Lora, system-ui for Hanken Grotesk. The graphic will be structurally correct and typographically wrong. Fine for a layout check, not for publishing.

**Exceptions only:** a graphic that departs from the no-italics default (§8.4) also needs `hanken-grotesk-latin-italic.woff2` or `lora-latin-italic.woff2`, uploaded the same way. Leave them out otherwise. A face that is declared but never used costs nothing, and an italic that is used without its file is synthesized.

If you copy the font files anywhere, `OFL-NOTICE.txt` goes with them.

### 8.3 Skeleton

```html
<meta charset="utf-8">
<style>
  @font-face { font-family:'Lora'; src:url('lora-latin.woff2') format('woff2');
               font-weight:400 700; font-style:normal; }
  @font-face { font-family:'Hanken Grotesk'; src:url('hanken-grotesk-latin.woff2') format('woff2');
               font-weight:100 900; font-style:normal; }
  /* Exceptions only — add when a graphic opts into italics (§8.4). Leave out otherwise.
  @font-face { font-family:'Lora'; src:url('lora-latin-italic.woff2') format('woff2');
               font-weight:400 700; font-style:italic; }
  @font-face { font-family:'Hanken Grotesk'; src:url('hanken-grotesk-latin-italic.woff2') format('woff2');
               font-weight:100 900; font-style:italic; }
  */

  :root{
    /* ---- LIGHT REGISTER. Swap this block for dark; never mix. ---- */
    --surface:#fbfaf8; --surface-card:#ffffff;
    --fg:#1a1917; --fg-muted:#5c5a57;
    --accent:#0d5c58; --border:#e3e0da;

    --data-1-surface:#fbd3cf; --data-1-fg:#5f3531; --data-1-border:#eaaba5;
    --data-2-surface:#f6d8c0; --data-2-fg:#5a3a1e; --data-2-border:#e2b38d;
    --data-3-surface:#e2e0be; --data-3-fg:#474419; --data-3-border:#c4c188;
    --data-4-surface:#c9e7ce; --data-4-fg:#284c30; --data-4-border:#9ccca4;
    --data-5-surface:#bde6f2; --data-5-fg:#0d4a57; --data-5-border:#84cadd;
    --data-6-surface:#d4ddfd; --data-6-fg:#384063; --data-6-border:#aebbef;
    --data-7-surface:#e7d6f5; --data-7-fg:#4c395b; --data-7-border:#cdb1e2;
    --data-8-surface:#f6d2e5; --data-8-fg:#5a344a; --data-8-border:#e2abc9;

    --font-display:'Lora',Georgia,'Iowan Old Style',Palatino,serif;
    --font-body:'Hanken Grotesk',system-ui,-apple-system,'Segoe UI',Roboto,Helvetica,Arial,sans-serif;
    --font-mono:ui-monospace,SFMono-Regular,Menlo,Consolas,'Liberation Mono',monospace;

    --step--1:19px; --step-0:23px; --step-1:28px;
    --step-2:36px;  --step-3:45px; --step-4:57px; --step-5:72px;

    --space-2xs:10px; --space-xs:15px; --space-s:20px;
    --space-m:30px;   --space-l:50px; --space-xl:80px;

    --radius-card:14px; --radius-chip:8px;
  }

  *{box-sizing:border-box; margin:0;}
  body{margin:0; background:#555;}

  .canvas{
    width:1080px; height:1350px;
    padding:var(--space-l);
    background:var(--surface); color:var(--fg);
    font-family:var(--font-body); font-size:var(--step-0);
    display:flex; flex-direction:column;
    overflow:hidden;                      /* nothing may spill — see §9 */
  }

  .eyebrow{font-size:var(--step--1); font-weight:600; letter-spacing:.10em;
           text-transform:uppercase; color:var(--accent);}
  h1{font-family:var(--font-display); font-weight:600;
     font-size:var(--step-5); line-height:1.05; margin-top:var(--space-2xs);}
  h1 em{font-style:normal; color:var(--accent);}   /* emphasis is color, not italic */
  .subhead{font-size:var(--step-1); line-height:1.35;
           color:var(--fg-muted); margin-top:var(--space-xs);}
  hr{border:0; border-top:1px solid var(--border); margin:var(--space-m) 0;}

  .body{flex:1; display:grid; gap:var(--space-s); align-content:start;}

  .module{background:var(--surface-card); border:2px solid var(--edge);
          border-radius:var(--radius-card); padding:var(--space-s);}
  .chip{display:inline-block; background:var(--tint); color:var(--ink);
        border:1px solid var(--edge); border-radius:var(--radius-chip);
        padding:6px 14px; font-size:var(--step--1); font-weight:600;
        letter-spacing:.10em; text-transform:uppercase; line-height:1;}
  .module h2{font-family:var(--font-display); font-weight:600;
             font-size:var(--step-2); line-height:1.15; color:var(--ink);
             margin-top:var(--space-2xs);}
  .module ul{list-style:none; margin-top:var(--space-2xs);}
  .module li{line-height:1.40; padding-left:20px; position:relative;}
  .module li::before{content:''; position:absolute; left:0; top:.55em;
                     width:6px; height:6px; border-radius:50%; background:var(--edge);}

  /* One slot per module. Slots taken in order — see §4.3. */
  .s1{--tint:var(--data-1-surface); --ink:var(--data-1-fg); --edge:var(--data-1-border);}
  .s2{--tint:var(--data-2-surface); --ink:var(--data-2-fg); --edge:var(--data-2-border);}
  .s3{--tint:var(--data-3-surface); --ink:var(--data-3-fg); --edge:var(--data-3-border);}
  .s4{--tint:var(--data-4-surface); --ink:var(--data-4-fg); --edge:var(--data-4-border);}
  .s5{--tint:var(--data-5-surface); --ink:var(--data-5-fg); --edge:var(--data-5-border);}

  .receipt{background:var(--surface-card); border:1px solid var(--border);
           border-radius:var(--radius-card); overflow:hidden;}
  .receipt .bar{background:var(--surface); border-bottom:1px solid var(--border);
                padding:var(--space-2xs) var(--space-xs);
                font-family:var(--font-mono); font-size:var(--step--1);
                color:var(--fg-muted);}
  .receipt .dot{display:inline-block; width:9px; height:9px; border-radius:50%;
                background:var(--border); margin-right:5px;}  /* neutral — §5.3 */
  .receipt .content{padding:var(--space-xs); font-family:var(--font-mono);
                    font-size:var(--step--1); line-height:1.5;}

  footer{border-top:1px solid var(--border); margin-top:var(--space-m);
         padding-top:var(--space-s); display:flex; justify-content:space-between;
         font-size:var(--step--1);}
  footer .who{color:var(--fg-muted);}
</style>

<div class="canvas">
  <div class="eyebrow">Eyebrow, five words max</div>
  <h1>Headline with <em>one phrase</em> in accent</h1>
  <div class="subhead">One sentence naming the payoff, containing a number.</div>
  <hr>

  <div class="body">
    <article class="module s1">
      <span class="chip">Step 1</span>
      <h2>Imperative verb phrase</h2>
      <ul><li>Nine words or fewer.</li><li>Nine words or fewer.</li></ul>
    </article>
    <!-- modules 2..n, slots s2..sn, in order -->
  </div>

  <footer><span>kwp</span><span class="who">Topic line from infographic-footer-tags.md</span></footer>
</div>
```

For the dark register, swap the `:root` color block for the dark column of §4.2 and the dark table of §4.3. Change nothing else.

### 8.4 Handing this to ChatGPT

Paste this file, then say roughly:

> Build a 1080×1350 infographic following the attached spec exactly. Topic: **[topic]**. Layout: **[A stack / B ladder / C bento]**. **[N]** modules. Light register.
>
> Use exactly the hex values in the spec and do not substitute, adjust, or "improve" them. Headings in **Lora SemiBold 600**, no other weight. Body in Hanken Grotesk 400, with 600 for bold. **No italics anywhere.** No topic icons, no emoji, no gradients, no shadows. The footer mark is the file I uploaded — place it as-is, do not redraw or recreate it. Output one standalone HTML file, then render it to JPG at exactly 1080×1350.
>
> Before you build, show me the copy as plain text with a word count, and stop for my approval.

Upload three files with it: the two woff2 faces (§8.2) and the footer mark for your register (§5.8).

Four things go wrong if you do not say them out loud — the first two are the same failures documented in [PALETTE.md](PALETTE.md):

1. **Generators saturate.** If the output comes back brighter than the tables in §4, it substituted its own palette. Say "do not adjust these colors."
2. **Name the Lora weight, and say no italics.** Leave the weight unsaid and the generator picks its own, usually the browser's bold. Say 600. Leave italics unsaid and it adds them, and without the italic file loaded they are synthesized.
3. **Generators add icons and emoji unprompted.** Say no icons and no emoji explicitly, every time.
4. **Generators will happily redraw your signature.** Asked for a logo they do not have, they invent one rather than leave a gap. Upload the file and say "place it as-is."

The "show me the copy first" step is the highest-value line in that prompt. It catches the word-budget overrun while it is still cheap to fix.

#### When a graphic needs an exception

The prompt states the default and does not list what §3.4 allows. Naming an allowance invites the generator to use it where nobody asked. To use one, edit the prompt for that graphic only. For italic Hanken in the subhead, or an italic Lora title with a reason, also upload `hanken-grotesk-latin-italic.woff2` or `lora-latin-italic.woff2`, add the matching `@font-face` with `font-style: italic` (§8.3), and record the departure in the graphic's README per *Departing from this document in one graphic*. The prompt grants the exception; the skeleton does not. Reasoning: [infographic-prompt-decision.md](infographic-prompt-decision.md).

---

## Part 9 — Preflight

Run this before every export. It is ordered by how often each one actually fails.

1. **Word count is 120–180.** Count it. Do not estimate.
2. **Nothing overflows the canvas.** `overflow:hidden` hides the failure rather than fixing it — check the render, not the DOM.
3. **No reading text below 23px.** Chips and captions at 19px are the only exceptions.
4. **Categorical slots are in order** from 1, with no gaps and no repeats.
5. **Grayscale test.** Desaturate the render. Every distinction still readable? Every module still identifiable by its label?
6. **Every module has a text label**, not only a color.
7. **Status colors appear only on outcomes**, never as module identity, and never as window chrome.
8. **If there is a return path**, its label is present, unrotated, and its arrowhead points at step 1.
9. **Module titles are grammatically parallel.**
10. **Every receipt is real.** No invented numbers, filenames, or screenshots.
11. **`kwp` is lowercase, the mark matches the register, and it is ringed** — dark mark on a light canvas, inverted on dark; the ring of the graphic's aspect from `docs/logo-usage.md` §4, or teal (`#0d5c58` light, `#5fbdb4` dark) when it has none. A ringless mark needs a reason from `docs/logo-usage.md` §1.1. No generated signature mark. No superseded raster from `logos/`, and no `_ring` file left at the `#0026FF` it ships with.
12. **One register.** No light values on a dark canvas.
13. **Squint at it at 400px wide.** The headline and the module count should survive. If they don't, nothing else on the canvas matters.
14. Exported at exactly **1080×1350**.

---

## Part 10 — Deviations from the design system, declared

SPEC §10 permits a consumer to add what it needs, provided the deviation is justified by function, additive, and lives outside `tokens/`. Three apply here. All are additive; none redefines a shipped token.

| Deviation | Why | Status |
| :-- | :-- | :-- |
| `--ig-step-5` at 72px | The scale tops out at 57px, which is a web headline, not a 1080px-canvas headline. Continues the existing ~1.26 ratio. | Extending a scale at the ends is safe under SPEC §11. |
| `--font-mono` | Receipt panels show real file content, and proportional type makes a filename look like prose. The system ships no mono. | System stack only — no new font file, no new dependency. If a brand mono is ever chosen, this points at it and nothing else changes. |
| Fixed px instead of `clamp()` | The canvas is one fixed size. Fluid type has nothing to be fluid against. | The px values are the large end of the shipped scale at a 20px root, not a new scale. |

Also declared, though not deviations: card radius and the 2px module edge are layout decisions with no token behind them, which is correct — they are this consumer's business, not the system's.

### Departing from this document in one graphic

This document is guidance, not a gate. Under SPEC §10 as extended on 2026-09-23 (Kevin, as product owner), one graphic may depart from a rule here when **both** hold:

1. **It makes sense for what that graphic is** — the departure follows from the content, not from preference.
2. **The graphic's README records it** — what was done, why, and why it beat the obvious alternative.

Worked example: `examples/in-vs-about/` runs three modules against §2.4's practical minimum of four. The work it depicts ran in three lanes, and a fourth module would have been invented to fill the count; a closing note carries the weight a fourth would. Its README says so.

**Four constraints are not open to this,** because a stated reason cannot restore what each one protects:

- **Eight modules maximum.** A ninth has no categorical color to be (§2.4).
- **23px for anything read as a sentence.** Below it, text is unreadable at feed scale (§3.2).
- **The 200-word hard cap.** The 120–180 range may flex with a reason; the cap does not (§7.4).
- **No topic icons, no emoji** (§5.7).

Changing any of those four is still a conversation about this document, as *Changing this document* below says — not a note in one graphic's README.

**Nothing here belongs in `tokens/`.** The design system must never learn what an "infographic" is, for the same reason it must never learn what a "meal type" is.

---

## Part 11 — Never

- Never use a hue outside the categorical scale for a module.
- Never map a status onto a numbered slot, or a slot onto a status.
- Never exceed 8 modules.
- Never let color be the only difference between two things.
- Never mix light and dark values on one canvas.
- Never synthesize a Lora weight (anything outside 400–700). Italic Lora only with a reason; italic Hanken in subtitles and body text is fine.
- Never use an emoji.
- Never invent a receipt.
- Never write `KWP`.
- Never let a model draw, retrace, or "clean up" the signature mark. Recolor only.
- Never put an inverted mark on a light canvas, or a dark mark on a dark one.

---

## Changing this document

Edit → rebuild one graphic in each of the three layouts → confirm nothing overflows and preflight passes → commit.

If a change touches a **value** rather than an arrangement, it belongs in `tokens/` and [SPEC.md](SPEC.md) first, and this file follows. If a categorical or semantic value moves, **remeasure §4.5** in the same commit.

The module ceiling of 8, the 23px reading floor, the word budget, and the no-icons rule are the load-bearing constraints. Changing any of them is a conversation, not an edit.
