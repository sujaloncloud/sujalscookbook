# Studying a client (step 1)

Goal: a `DESIGN.md` that describes how this client's carousels look and sound, built from **measured** values, in the Open Design format. Rule borrowed from Open Design's brand-extract skill: every value must trace to something you measured. Left alone, a model drifts to Inter, an indigo accent and a purple gradient, which is off-brand for everyone.

## 1. Open Design library

```bash
bash ${CLAUDE_PLUGIN_ROOT}/scripts/od_design_system.sh find "<client>"
bash ${CLAUDE_PLUGIN_ROOT}/scripts/od_design_system.sh get <slug> <scratch>/od
```
The library (github.com/nexu-io/open-design, `design-systems/`) has about 150 DESIGN.md files, mostly big tech and consumer brands. A match describes the brand's product UI, not our carousels for it. Use it for colours, fonts and voice, then let our past work override it. Most clients won't match; that's normal.

## 2. Measure past work

Do every source the user gave. Note each one in the "Studied from" list in `client.md`.

| Past work | How to measure |
|---|---|
| Figma frames or file | Recipe G in `figma-recipes.md`, limited to the client's frames. Then `get_screenshot` on 3 to 6 typical slides (cover, body, close) and look at them. |
| Instagram profile | Claude in Chrome: open the profile, screenshot the grid, then open 3 to 6 carousels and screenshot cover and body slides. |
| Website | Claude in Chrome: run the snippet below on the home page and one product page. Save the og:image and the logo. |
| Drive folder | `search_files` in the folder, `download_file_content` 3 to 6 slides, open each with Read. |
| Brand guide (PDF) | Read the pages on colour, type, logo and voice. Official values here beat measured ones. |

Screenshot-only sources give approximate colours. Mark those values `(approx. from screenshot)` and prefer exact values from Figma, CSS or the brand guide.

### Website measuring snippet (Claude in Chrome, `javascript_tool`)

```js
const tally = {}, fonts = {};
const add = (o, k, w) => { if (k) o[k] = (o[k] || 0) + w; };
const hex = c => { const m = c.match(/\d+(\.\d+)?/g); if (!m || (m[3] !== undefined && +m[3] === 0)) return null;
  return '#' + m.slice(0, 3).map(v => (+v).toString(16).padStart(2, '0')).join('').toUpperCase(); };
for (const el of document.querySelectorAll('body *')) {
  const r = el.getBoundingClientRect(); if (!r.width || !r.height) continue;
  const s = getComputedStyle(el), area = Math.min(r.width * r.height, 2e5) / 1e3;
  add(tally, 'bg ' + hex(s.backgroundColor), area);
  if (el.childNodes[0]?.nodeType === 3 && el.textContent.trim()) {
    add(tally, 'text ' + hex(s.color), el.textContent.length);
    add(fonts, s.fontFamily.split(',')[0].replace(/"/g, '') + ' ' + s.fontWeight + ' ' + Math.round(parseFloat(s.fontSize)) + 'px', el.textContent.length);
  }
}
const top = (o, n) => Object.entries(o).filter(([k]) => !k.endsWith('null')).sort((a, b) => b[1] - a[1]).slice(0, n).map(([k, v]) => k + ' ×' + Math.round(v));
({ colours: top(tally, 14), fonts: top(fonts, 10), title: document.title,
   ogImage: document.querySelector('meta[property="og:image"]')?.content })
```

### Reading the numbers

- The most-used light colour is the background; the most-used dark text colour is the ink.
- The most-used saturated colour is the accent. A second saturated colour that shows up often is the secondary accent.
- Fonts: the family with the biggest text at the top of slides is the display font; the most-used small family is body.
- Sizes: work out the usual headline and body sizes on a 1080 px slide.
- Look at the screenshots for what numbers miss: photo treatment, logo placement, recurring shapes, texture, how the name appears, page-counter style.

## 3. Write the profile

Copy both templates from `${CLAUDE_PLUGIN_ROOT}/clients/_template/` to `~/.claude/sujalscookbook/clients/<slug>/` and fill them in:
- `DESIGN.md`: Open Design format, so it can also be dropped into an Open Design install as `design-systems/<slug>/DESIGN.md`. Keep every section heading; write "Not seen in past work" where you have nothing.
- `client.md`: where things live (Figma file, Drive folder, Instagram), the name and logo rule, photo library, banned brands, reviewer notes.

Fonts: check that each font exists in Figma with `figma.listAvailableFontsAsync()`. If the client's font isn't available, pick the closest one that is and write both down in `DESIGN.md` → "Note on Font Substitutes".

## 4. Updating a profile

When a profile exists and the user mentions new work, measure only the new work. Update values only when the new work clearly differs (for example a rebrand), and add a dated line to `client.md` → "Changes".
