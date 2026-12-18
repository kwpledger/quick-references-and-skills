#!/usr/bin/env python3
"""Render a kwp infographic HTML file to a 1080x1350 JPG and run the preflight.

    python scripts/render.py my-graphic.html --name my-graphic
    python scripts/render.py my-graphic.html --name my-graphic --pdf      # + US Letter handout PDF
    python scripts/render.py my-graphic.html --name my-graphic --png      # PNG instead of JPG (screenshots with text)

What it does, in order:
  1. Stages assets next to the HTML: fonts/ and logo.svg. The mark is chosen by the <html> attributes
     data-register (light|dark) and data-ring (teal|olive|copper|rose|plum|violet|slate|ocean). Only the ring
     circle's stroke is ever recoloured; the glyph is never touched.
  2. Renders with Playwright/Chromium at device scale 1 and exports the .canvas element (JPG q92 by default).
  3. Runs the preflight (references/infographic-design-system.md Part 9) on the rendered page.
  4. Verifies the exported file is exactly 1080x1350 and writes a grayscale copy and a 400px-wide copy to
     <out>/_check/ for the grayscale test and the squint test. LOOK AT THEM.

Exit code 0 = no hard failures. Nonzero = do not deliver. The files are still written so you can look at them.
Playwright is preferred; without it the script falls back to a bare Chromium screenshot with NO checks.
"""
import argparse, json, re, shutil, subprocess, sys, tempfile
from pathlib import Path

SKILL = Path(__file__).resolve().parent.parent
W, H = 1080, 1350

# ---- Ring colours: docs/logo-usage.md section 4. Teal is the only light/dark pair; the rest are one hex. ----
RINGS = {
    "teal":   ("#0d5c58", "#5fbdb4"),
    "olive":  ("#797d39", "#797d39"),
    "copper": ("#a66a47", "#a66a47"),
    "rose":   ("#a96475", "#a96475"),
    "plum":   ("#9a6896", "#9a6896"),
    "violet": ("#7f6faa", "#7f6faa"),
    "slate":  ("#5b79af", "#5b79af"),
    "ocean":  ("#3182a1", "#3182a1"),
}

# ---- Palette: infographic-design-system.md sections 4.2, 4.3, 4.6. The check compares what actually rendered. ----
_BASE = {
    "light": ["#fbfaf8", "#ffffff", "#1a1917", "#5c5a57", "#0d5c58", "#e3e0da"],
    "dark":  ["#0a1420", "#10202f", "#e6ecf2", "#9aabbb", "#5fbdb4", "#1e3245"],
}
_SLOTS = {
    "light": ["#fbd3cf #5f3531 #eaaba5", "#f6d8c0 #5a3a1e #e2b38d", "#e2e0be #474419 #c4c188",
              "#c9e7ce #284c30 #9ccca4", "#bde6f2 #0d4a57 #84cadd", "#d4ddfd #384063 #aebbef",
              "#e7d6f5 #4c395b #cdb1e2", "#f6d2e5 #5a344a #e2abc9"],
    "dark":  ["#4a2825 #f8c6c1 #784541", "#462c16 #f2ccaf #724b2b", "#373412 #d9d7ab #5b5726",
              "#1e3a24 #bae0c0 #376040", "#083944 #a9deed #1a5f6e", "#2b314d #c8d2fb #49527c",
              "#3b2b47 #e0caf1 #614a72", "#462839 #f1c6dd #71455e"],
}
_STATUS = {
    "light": ["#fccac3 #63322d #e29c94", "#eed3ae #583c0d #d1aa73", "#bde3c4 #224d2d #8ac195"],
    "dark":  ["#572d29 #fbc1b9 #8c5049", "#4d3510 #eccba0 #7e5c28", "#204329 #b2deba #3e704a"],
}
def palette(reg):
    hexes = set(_BASE[reg])
    for row in _SLOTS[reg] + _STATUS[reg]:
        hexes.update(row.split())
    return sorted(hexes)

# ---------------------------------------------------------------- staging
def read_attrs(html):
    html = re.sub(r"<!--.*?-->", "", html, flags=re.S)   # instructions in comments must not be parsed
    m = re.search(r"<html[^>]*>", html, re.I)
    tag = m.group(0) if m else ""
    reg = (re.search(r'data-register="(\w+)"', tag) or [None, "light"])[1]
    ring = (re.search(r'data-ring="(\w+)"', tag) or [None, "teal"])[1]
    return reg, ring

def stage(html_path, reg, ring):
    if reg not in ("light", "dark"):
        sys.exit(f'data-register must be "light" or "dark", got "{reg}"')
    if ring not in RINGS:
        sys.exit(f'data-ring "{ring}" unknown. Choose: {", ".join(RINGS)}')
    d = html_path.parent
    if d == SKILL or SKILL in d.parents:
        sys.exit("Copy the skeleton OUT of the skill folder (e.g. cp assets/skeleton.html ./my-graphic.html) and render that copy.")
    (d / "fonts").mkdir(exist_ok=True)
    for f in (SKILL / "assets/fonts").iterdir():
        shutil.copy(f, d / "fonts" / f.name)
    src = SKILL / "assets/logos" / ("logo_long_ring_teal.svg" if reg == "light" else "logo_long_ring_inv_teal.svg")
    svg = src.read_text()
    new = RINGS[ring][0 if reg == "light" else 1]
    svg, n = re.subn(r'(<circle[^>]*?stroke=")#[0-9a-fA-F]{6}(")', rf"\g<1>{new}\g<2>", svg, flags=re.S)
    if n != 1:
        sys.exit("Could not find the ring circle in the logo file; refusing to guess.")
    (d / "logo.svg").write_text(svg)

def footer_tags():
    """Parse the tag table from references/infographic-footer-tags.md -> set of 'surface|topic' (lowercased)."""
    out = set()
    for line in (SKILL / "references/infographic-footer-tags.md").read_text().splitlines():
        m = re.match(r"^\|\s*`([^`]+)`\s*\|\s*(.*?)\s*\|\s*(.*?)\s*\|", line)
        if m:
            surface = "" if m.group(2) in ("—", "-", "") else m.group(2)
            out.add(f"{surface}|{m.group(3)}".lower())
    return out

# ---------------------------------------------------------------- in-page measurements
JS = r"""
async (allowed) => {
  await document.fonts.ready;
  const c = document.querySelector('.canvas');
  if (!c) return {fatal: 'No .canvas element.'};
  const cr = c.getBoundingClientRect();
  const o = {};
  o.canvas = [Math.round(cr.width), Math.round(cr.height)];
  o.overflow = [c.scrollWidth - c.clientWidth, c.scrollHeight - c.clientHeight];
  o.register = document.documentElement.dataset.register || 'light';
  const hex = s => { const m = s.match(/rgba?\(([^)]+)\)/); if (!m) return null;
    const p = m[1].split(',').map(x => parseFloat(x));
    if (p.length === 4 && p[3] === 0) return null;
    return '#' + p.slice(0,3).map(v => Math.round(v).toString(16).padStart(2,'0')).join(''); };
  const allow = new Set(allowed);
  const outside = [], offpal = new Set(), fx = [];
  const els = [c, ...c.querySelectorAll('*')];
  const label = el => el.tagName.toLowerCase() + (el.className && typeof el.className === 'string' ? '.' + el.className.split(' ')[0] : '');
  for (const el of els) {
    const cs = getComputedStyle(el), r = el.getBoundingClientRect();
    if (el !== c && (r.width || r.height) &&
        (r.right > cr.right - 49 || r.bottom > cr.bottom - 49 || r.left < cr.left + 49 || r.top < cr.top + 49))
      outside.push(label(el) + ' ' + [r.left - cr.left, r.top - cr.top, r.right - cr.left, r.bottom - cr.top].map(Math.round).join(','));
    const hasText = [...el.childNodes].some(n => n.nodeType === 3 && n.textContent.trim());
    const cols = [cs.backgroundColor];
    if (hasText) cols.push(cs.color);          // UA defaults (e.g. hr's gray) only matter on elements that show text
    if (parseFloat(cs.borderTopWidth) > 0 && cs.borderTopStyle !== 'none') cols.push(cs.borderTopColor);
    if (el instanceof SVGElement) { if (cs.fill !== 'none') cols.push(cs.fill); if (cs.stroke !== 'none') cols.push(cs.stroke); }
    for (const col of cols) { const h = hex(col); if (h && !allow.has(h)) offpal.add(h + ' on ' + label(el)); }
    if (cs.boxShadow !== 'none') fx.push('box-shadow on ' + label(el));
    if (cs.textShadow !== 'none') fx.push('text-shadow on ' + label(el));
    if (cs.backgroundImage.includes('gradient')) fx.push('gradient on ' + label(el));
    if (cs.filter !== 'none') fx.push('filter on ' + label(el));
  }
  o.outside = outside.slice(0, 8); o.offPalette = [...offpal].slice(0, 8); o.effects = fx.slice(0, 8);

  const tiny = [], small = [], italic = [], badHead = [], handBad = [], monoBad = [];
  let monoCount = 0;
  let handCount = 0;
  const tw = document.createTreeWalker(c, NodeFilter.SHOW_TEXT);
  while (tw.nextNode()) {
    const t = tw.currentNode, txt = t.textContent.trim(); if (!txt) continue;
    const cs = getComputedStyle(t.parentElement), px = parseFloat(cs.fontSize);
    const snip = txt.slice(0, 28);
    if (px < 18.5) tiny.push(px + 'px "' + snip + '"');
    else if (px < 22.5 && cs.textTransform !== 'uppercase' && !cs.fontFamily.toLowerCase().includes('mono')) small.push(px + 'px "' + snip + '"');
    if (cs.fontFamily.includes('kwp Handwriting')) {
      handCount++;
      if (t.parentElement.closest('h1,h2,.chip,.eyebrow,.subhead,li,footer')) handBad.push('in ' + label(t.parentElement) + ' "' + snip + '"');
      const hw = parseInt(cs.fontWeight);
      if (hw !== 400 && hw !== 700) handBad.push('weight ' + hw + ' "' + snip + '"');
    }
    if (cs.fontFamily.includes('IBM Plex Mono')) {
      monoCount++;
      if (parseInt(cs.fontWeight) !== 400) monoBad.push('weight ' + cs.fontWeight + ' "' + snip + '"');
    }
    if (cs.fontStyle === 'italic' || cs.fontStyle === 'oblique') italic.push('"' + snip + '"');
  }
  c.querySelectorAll('h1,h2').forEach(h => {
    const cs = getComputedStyle(h), wgt = parseInt(cs.fontWeight);
    if (!cs.fontFamily.includes('Lora') || wgt < 400 || wgt > 700) badHead.push(h.tagName + ' ' + cs.fontFamily.split(',')[0] + ' ' + wgt);
  });
  o.hand = {count: handCount, bad: handBad.slice(0, 6)};
  o.mono = {count: monoCount, bad: monoBad.slice(0, 6)};
  o.tiny = tiny.slice(0, 6); o.small = small.slice(0, 6); o.italic = italic.slice(0, 6); o.badHeadings = badHead;

  o.fonts = [...document.fonts].map(f => f.family.replace(/['"]/g, '') + ' ' + f.status);
  o.heading600 = document.fonts.check('600 20px Lora');

  const text = c.textContent, inner = c.innerText;
  o.words = inner.split(/\s+/).filter(w => /[\p{L}\p{N}]/u.test(w)).length;
  o.emoji = (text.match(/\p{Extended_Pictographic}/gu) || []).slice(0, 5);
  o.upperKWP = /\bKWP\b/.test(text);

  const mods = [...c.querySelectorAll('.module')];
  o.slots = mods.map(m => { const k = [...m.classList].find(x => /^s[1-8]$/.test(x)); return k ? +k.slice(1) : null; });
  const body = c.querySelector('.body');
  o.nVar = body ? getComputedStyle(body).getPropertyValue('--n').trim() : null;
  o.bullets = mods.map(m => m.querySelectorAll('li').length);
  o.noChip = mods.filter(m => !m.querySelector('.chip') || !m.querySelector('.chip').textContent.trim()).length;
  o.noTitle = mods.filter(m => !m.querySelector('h2')).length;

  const who = c.querySelector('footer .who');
  if (who) {
    const s = who.querySelector('.surface');
    const surface = s ? s.textContent.trim() : '';
    const topic = [...who.childNodes].filter(n => n !== s).map(n => n.textContent).join('').trim();
    o.tag = {surface, topic, raw: who.textContent.trim()};
  } else o.tag = null;
  const mark = c.querySelector('footer img.mark');
  o.mark = mark ? {ok: mark.complete && mark.naturalWidth > 0, src: mark.getAttribute('src'), h: Math.round(mark.getBoundingClientRect().height)} : null;
  o.otherImgs = [...c.querySelectorAll('img')].filter(i => !i.classList.contains('mark')).length;
  o.footerBottom = c.querySelector('footer') ? Math.round(c.querySelector('footer').getBoundingClientRect().bottom - cr.top) : null;
  return o;
}
"""

def evaluate(o, tag_ok, tags):
    fail, warn = [], []
    if o.get("fatal"):
        return [o["fatal"]], []
    if o["canvas"] != [W, H]:
        fail.append(f".canvas measures {o['canvas']}, must be [{W}, {H}]")
    if o["overflow"][0] > 0 or o["overflow"][1] > 0:
        fail.append(f"content overflows the canvas by {o['overflow']} px (x, y). Cut copy; do not shrink type or gutters.")
    if o["outside"]:
        fail.append("elements leave the 50px margin or bottom edge: " + "; ".join(o["outside"]))
    if not any("Lora loaded" in f for f in o["fonts"]) or not any("Hanken Grotesk loaded" in f for f in o["fonts"]):
        fail.append("Lora and/or Hanken Grotesk did not load (fell back to system fonts): " + ", ".join(o["fonts"]))
    if o["hand"]["count"] and not any("kwp Handwriting loaded" in f for f in o["fonts"]):
        fail.append("kwp Handwriting is in use but did not load (fell back to cursive): " + ", ".join(o["fonts"]))
    if o["hand"]["bad"]:
        fail.append("kwp Handwriting is for arrows and short annotations only, at weight 400 or 700, never in headings, "
                    "chips, bullets, or the footer: " + "; ".join(o["hand"]["bad"]))
    if o["mono"]["count"] and not any("IBM Plex Mono loaded" in f for f in o["fonts"]):
        fail.append("IBM Plex Mono is in use but did not load (fell back to a system monospace): " + ", ".join(o["fonts"]))
    if o["mono"]["bad"]:
        fail.append("IBM Plex Mono ships Regular 400 only; other weights are faked by the browser: " + "; ".join(o["mono"]["bad"]))
    if o["badHeadings"]:
        fail.append("headings must be Lora, weight 400-700 (600 default): " + "; ".join(o["badHeadings"]))
    if o["tiny"]:
        fail.append("text below 19px: " + "; ".join(o["tiny"]))
    if o["small"]:
        warn.append("sentence-like text under 23px (only chips, captions, footer, receipts may be 19px): " + "; ".join(o["small"]))
    if o["italic"]:
        fail.append("italics are off by default (an exception needs the italic font file and a recorded reason): " + "; ".join(o["italic"]))
    if o["offPalette"]:
        fail.append(f"colours not in the {o['register']} palette: " + "; ".join(o["offPalette"]))
    if o["effects"]:
        fail.append("no gradients, shadows, glow or filters: " + "; ".join(o["effects"]))
    if o["emoji"]:
        fail.append("emoji found: " + " ".join(o["emoji"]))
    if o["upperKWP"]:
        fail.append("'KWP' in the source text. The initials are lowercase: kwp.")
    n = len(o["slots"])
    if not 4 <= n <= 8:
        fail.append(f"{n} modules; the format takes 4 to 8")
    if o["slots"] != list(range(1, n + 1)):
        fail.append(f"categorical slots must run s1..s{n} in order with no gaps or repeats; found {o['slots']}")
    if o["nVar"] not in (str(n), None):
        fail.append(f"--n is {o['nVar']} but there are {n} modules")
    if o["noChip"] or o["noTitle"]:
        fail.append("every module needs a text chip and an h2 title (color is never the only label)")
    if len(set(o["bullets"])) > 1:
        warn.append(f"modules have unequal bullet counts {o['bullets']}; parallel structure says equalize")
    if n >= 5 and "horiz" not in (o.get("bodyClass") or "horiz"):
        warn.append("5+ modules need horizontal internals (class 'horiz')")
    w = o["words"]
    if w > 200:
        fail.append(f"{w} words; hard cap is 200")
    elif not 120 <= w <= 180:
        warn.append(f"{w} words; budget is 120-180")
    if not o["mark"] or not o["mark"]["ok"]:
        fail.append("footer signature mark missing or failed to load: use <img class=\"mark\" src=\"logo.svg\"> in the footer")
    elif o["mark"]["src"] != "logo.svg":
        fail.append(f"footer mark src is '{o['mark']['src']}'; it must be logo.svg (the supplied file, never redrawn)")
    if o["otherImgs"]:
        warn.append(f"{o['otherImgs']} other <img> on the canvas: receipts must be real, and topic icons are not allowed")
    t = o["tag"]
    if not t or not t["topic"]:
        fail.append("footer needs a tag from references/infographic-footer-tags.md in <span class=\"who\">")
    else:
        key = f"{t['surface']}|{t['topic']}".lower()
        if key not in tags and not tag_ok:
            fail.append(f"footer tag {t['raw']!r} is not in infographic-footer-tags.md. Use a listed tag, or ask the user to approve a new one, then pass --tag-approved.")
    return fail, warn

# ---------------------------------------------------------------- image helpers
def image_size(p):
    try:
        from PIL import Image
        with Image.open(p) as im:
            return im.size
    except ImportError:
        b = Path(p).read_bytes()
        if b[:8] == b"\x89PNG\r\n\x1a\n":
            return int.from_bytes(b[16:20], "big"), int.from_bytes(b[20:24], "big")
        i = 2
        while i < len(b):
            if b[i] != 0xFF:
                i += 1; continue
            m = b[i + 1]
            if m in range(0xC0, 0xD0) and m not in (0xC4, 0xC8, 0xCC):
                return int.from_bytes(b[i + 7:i + 9], "big"), int.from_bytes(b[i + 5:i + 7], "big")
            i += 2 + int.from_bytes(b[i + 2:i + 4], "big")
    return None

def check_copies(img, outdir, name):
    try:
        from PIL import Image
    except ImportError:
        return []
    d = outdir / "_check"; d.mkdir(exist_ok=True)
    im = Image.open(img).convert("RGB")
    g = d / f"{name}-gray.jpg"; im.convert("L").save(g, quality=90)
    s = d / f"{name}-400w.jpg"; im.resize((400, round(400 * H / W)), Image.LANCZOS).save(s, quality=90)
    return [g, s]

# ---------------------------------------------------------------- rendering
def render_playwright(html, reg, out, png, pdf, tag_ok, tags):
    from playwright.sync_api import sync_playwright
    with sync_playwright() as p:
        b = p.chromium.launch(args=["--no-sandbox"])
        pg = b.new_page(viewport={"width": W, "height": H}, device_scale_factor=1)
        pg.goto(html.as_uri()); pg.wait_for_load_state("load")
        o = pg.evaluate(JS, palette(reg))
        if not o.get("fatal"):
            o["bodyClass"] = pg.evaluate("document.querySelector('.body') ? document.querySelector('.body').className : ''")
        canvas = pg.locator(".canvas")
        img = out["png"] if png else out["jpg"]
        kw = {"type": "png"} if png else {"type": "jpeg", "quality": 92}
        canvas.screenshot(path=str(img), **kw)
        pdfp = None
        if pdf:
            pdfp = out["pdf"]
            pg.pdf(path=str(pdfp), width="8.5in", height="11in", scale=0.66, print_background=True,
                   margin={"top": "0.84in", "bottom": "0.84in", "left": "0.53in", "right": "0.53in"})
        b.close()
    fail, warn = evaluate(o, tag_ok, tags)
    return img, pdfp, o, fail, warn

def render_chrome_fallback(html, out, png):
    exe = next((shutil.which(n) for n in ("chromium", "chromium-browser", "google-chrome", "chrome") if shutil.which(n)), None)
    if not exe:
        for g in Path("/opt/pw-browsers").glob("chromium*/chrome-linux*/chrome"):
            exe = str(g); break
    if not exe:
        sys.exit("No Playwright and no Chromium/Chrome found. Deliver the HTML and say a render was not possible.")
    from PIL import Image  # needed to crop
    tmp = Path(tempfile.mkdtemp()) / "raw.png"
    # Chrome's --screenshot viewport is ~87px shorter than --window-size, so ask for extra height and crop.
    subprocess.run([exe, "--headless", "--no-sandbox", "--disable-gpu", "--hide-scrollbars",
                    f"--screenshot={tmp}", f"--window-size={W},{H + 100}", html.as_uri()],
                   check=True, capture_output=True, timeout=120)
    im = Image.open(tmp).convert("RGB").crop((0, 0, W, H))
    img = out["png"] if png else out["jpg"]
    im.save(img, **({} if png else {"quality": 92}))
    return img

# ---------------------------------------------------------------- main
def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("html")
    ap.add_argument("--name", help="output file stem (default: html file stem)")
    ap.add_argument("--out", help="output directory (default: next to the html)")
    ap.add_argument("--png", action="store_true", help="export PNG instead of JPG q92")
    ap.add_argument("--pdf", action="store_true", help="also export a one-page US Letter PDF handout")
    ap.add_argument("--tag-approved", action="store_true", help="the user approved a footer tag that is not in the list")
    a = ap.parse_args()

    html = Path(a.html).resolve()
    if not html.exists():
        sys.exit(f"{html} not found")
    reg, ring = read_attrs(html.read_text())
    stage(html, reg, ring)
    name = a.name or html.stem
    outdir = Path(a.out).resolve() if a.out else html.parent
    outdir.mkdir(parents=True, exist_ok=True)
    out = {"jpg": outdir / f"{name}.jpg", "png": outdir / f"{name}.png", "pdf": outdir / f"{name}-letter.pdf"}

    fail, warn, o, pdfp = [], [], {}, None
    try:
        img, pdfp, o, fail, warn = render_playwright(html, reg, out, a.png, a.pdf, a.tag_approved, footer_tags())
    except Exception as e:  # no Playwright, or no browser it can launch
        warn.append(f"Playwright unavailable ({type(e).__name__}: {str(e)[:120]}). Rendered with a bare Chromium "
                    "screenshot and NO preflight checks.")
        if a.pdf:
            warn.append("--pdf needs Playwright; no PDF was made.")
        img = render_chrome_fallback(html, out, a.png)

    size = image_size(img)
    if size != (W, H):
        fail.append(f"exported file is {size}, must be ({W}, {H})")
    copies = check_copies(img, outdir, name)

    print(f"register={reg} ring={ring} -> {img}  size={size}")
    if pdfp:
        print(f"letter PDF -> {pdfp}")
    if o and not o.get("fatal"):
        print(f"words={o['words']}  modules={len(o['slots'])}  bullets/module={o['bullets']}  footer bottom={o['footerBottom']}px")
    for c in copies:
        print("check copy ->", c)
    for w in warn:
        print("WARN :", w)
    for f in fail:
        print("FAIL :", f)
    print("\nStill to do by eye: grayscale copy (every module still identifiable by its label?), 400px copy (headline and"
          "\ncount survive?), titles grammatically parallel, every receipt real, one claim answerable without the caption.")
    if fail:
        print("\nNOT READY: fix the FAIL lines and re-render."); sys.exit(1)
    print("\nNo hard failures.")

if __name__ == "__main__":
    main()
