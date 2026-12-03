# Figma recipes

Tested on a live carousel file. Each block is the `code` for one `use_figma` call: plain JS with top-level `await` and `return`.

Rules that prevent most failures:
- Load the `figma-use` skill first. Pass `skillNames: "figma-use,figma-generate-design"` on every call that changes the file.
- One error rolls back the whole call. Keep calls small (2 or 3 slides each) and return every node ID you create or change.
- Load fonts before touching text: `await figma.loadFontAsync({family, style})`. When editing existing text, load the fonts it already uses (recipe C).
- Colours are 0–1, not 0–255. `fills` is read-only: clone it, change the clone, then assign it back.
- No state survives between calls, so paste IDs from earlier results as string literals.
- `figma.notify`, `createImageAsync` and `loadAllPagesAsync` are not available. Upload images with recipe D.

## A. Find where the new carousel goes

```js
const frames = figma.currentPage.children.filter(n => n.type === 'FRAME' && n.x > -20000);
const rows = {};
for (const f of frames) { (rows[Math.round(f.y)] ||= []).push(f.name); }
const bottom = Math.max(...frames.map(f => f.y + f.height));
const used = new Set(frames.map(f => (f.name.match(/^([A-Z])\d\d /) || [])[1]).filter(Boolean));
const free = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('').filter(l => !used.has(l));
return { newRowY: Math.ceil((bottom + 300) / 50) * 50, nextLetter: free[0],
  rows: Object.entries(rows).map(([y, n]) => `${y}: ${n[0]} … (${n.length})`) };
```

## B. Build slides

Pass an array of slide objects. Each slide gets a frame with its background and its texts. Add shapes and photo slots in the same call with the helpers.

```js
const ROW_Y = 20000, LETTER = 'K';                 // from recipe A
// Client colours from DESIGN.md, as 0–1 values (hex / 255). Example values:
const ACCENT = {r:0.878,g:0.086,b:0.118}, INK = {r:0.071,g:0.071,b:0.071}, BG = {r:0.953,g:0.922,b:0.796};

async function text(parent, s, x, y, w, size, family, style, color, opts = {}) {
  await figma.loadFontAsync({family, style});
  const t = figma.createText();
  t.fontName = {family, style}; t.characters = s; t.fontSize = size;
  t.fills = [{type:'SOLID', color}];
  if (opts.lh) t.lineHeight = {unit:'PERCENT', value: opts.lh};
  if (opts.ls) t.letterSpacing = {unit:'PERCENT', value: opts.ls};
  if (opts.align) t.textAlignHorizontal = opts.align;
  if (opts.upper) t.textCase = 'UPPER';
  parent.appendChild(t); t.x = x; t.y = y;
  t.resize(w, t.height); t.textAutoResize = 'HEIGHT';   // wrap at width w, grow down
  return t;
}
function rect(parent, x, y, w, h, color, name = 'shape', radius = 0) {
  const r = figma.createRectangle(); parent.appendChild(r);
  r.x = x; r.y = y; r.resize(w, h); r.cornerRadius = radius; r.name = name;
  r.fills = color ? [{type:'SOLID', color}] : [];
  return r;
}
// Photo slot: grey placeholder, filled later with recipe D.
const photo = (p, x, y, w, h, name) => rect(p, x, y, w, h, {r:0.85,g:0.85,b:0.85}, 'photo: ' + name);

const out = [];
const slides = [
  { n: 1, name: 'Cover', bg: ACCENT },
  { n: 2, name: 'The Setup', bg: BG },
];
for (const s of slides) {
  const f = figma.createFrame();
  f.name = `${LETTER}${String(s.n).padStart(2,'0')} ${s.name}`;
  f.resize(1080, 1350); f.x = (s.n - 1) * 1120; f.y = ROW_Y;
  f.fills = [{type:'SOLID', color: s.bg}]; f.clipsContent = true;
  out.push(f.id);
}
// Then, per slide, for example:
// const f = await figma.getNodeByIdAsync(out[0]);
// await text(f, 'EVERY BRAND YOU LOVE IS GETTING WORSE.', 72, 140, 936, 120, 'Inter', 'Black', BG, {lh: 92}   // use the client's display font);
// photo(f, 72, 760, 936, 520, 'Amazon box');
return { frames: out };
```

Positions inside a frame are relative to the frame. Keep 64 to 80 px margins, matching the pin.

## C. Edit text that already exists

```js
async function set(id, txt, boldPhrases = []) {
  const n = await figma.getNodeByIdAsync(id);
  const segs = n.getStyledTextSegments(['fontName']);
  for (const s of segs) await figma.loadFontAsync(s.fontName);
  const base = segs[0].fontName;
  n.characters = txt;
  n.setRangeFontName(0, txt.length, base);
  if (boldPhrases.length) {
    // Not every family has "Bold" (Instrument Serif has only Regular and Italic), so pick what exists.
    const styles = (await figma.listAvailableFontsAsync())
      .filter(f => f.fontName.family === base.family).map(f => f.fontName.style);
    const style = ['Bold', 'SemiBold', 'Semi Bold', 'Black', 'Italic'].find(s => styles.includes(s));
    if (style) {
      const bold = {family: base.family, style};
      await figma.loadFontAsync(bold);
      for (const p of boldPhrases) { const i = txt.indexOf(p); if (i >= 0) n.setRangeFontName(i, i + p.length, bold); }
    }
  }
  return id;
}
return [await set('129:38', '#5. TRIED IT ALL')];
```

To find text IDs on a slide, return `frame.findAll(n => n.type === 'TEXT').map(t => [t.id, t.characters.slice(0, 40)])`.

## D. Photos

### D1. Upload a local photo into a photo slot

1. Make sure the slot is a rectangle (recipe B's `photo()`). Up to 10 slots can go in one upload call.
2. Call the `upload_assets` MCP tool with `fileKey`, `sessionId`, `nodeIds: [slot IDs]`, `count` (the same as the number of IDs), `scaleMode: "FILL"` and `currentPageId: "0:1"`. It returns one `submitUrl` per slot, in the same order. Each URL works once and expires after 10 minutes, so post right away.
3. Post each file:
   ```bash
   bash ${CLAUDE_PLUGIN_ROOT}/scripts/figma_upload.sh "<submitUrl>" /path/photo.jpg
   ```
   Figma fills the slot with the photo (scaled to fill) and the script prints its `imageHash`. Save the hash if you want to reuse the photo.
4. Optional styling, applied as a filter on the image fill:
   ```js
   const n = await figma.getNodeByIdAsync('SLOT_ID');
   const f = JSON.parse(JSON.stringify(n.fills));
   const img = f.find(p => p.type === 'IMAGE');
   img.filters = {...(img.filters || {}), saturation: -1, exposure: 0.25};  // b&w and lighter
   n.fills = f; return n.id;
   ```

To swap the photo in an existing slot for an image already in the file, keep its filters and change only the hash:
```js
async function swap(id, hash) {
  const n = await figma.getNodeByIdAsync(id);
  const f = JSON.parse(JSON.stringify(n.fills));
  f.find(p => p.type === 'IMAGE').imageHash = hash; n.fills = f; return id;
}
```

When an image has no slot yet, create one first inside a temporary frame named `tmp-upload` at x = -4000. Read the hash, apply it with `swap()`, and delete `tmp-upload` at the end.

### D2. Reuse the client's own photos

When `client.md` → "Photo library" names a frame with the client's images, list them and reuse their hashes instead of uploading again:

```js
const src = await figma.getNodeByIdAsync('FRAME_ID');   // from client.md
const imgs = src.findAll(n => 'fills' in n && Array.isArray(n.fills) && n.fills.some(p => p.type === 'IMAGE'));
return imgs.map(n => ({ id: n.id, name: n.name, parent: n.parent.name,
  hash: n.fills.find(p => p.type === 'IMAGE').imageHash }));
```
Then use `swap(slotId, hash)`. Check what each image shows with a screenshot before using it. Never use anything under "Banned" in `client.md`.

## E. Strip image of all slides (for review or export)

Clone the slides side by side into one temporary frame, screenshot it once, then delete it.

```js
const ids = ['K01_ID', 'K02_ID'];                    // slide IDs in order
const srcs = []; for (const id of ids) srcs.push(await figma.getNodeByIdAsync(id));
const w = figma.createFrame(); w.name = 'tmp-strip'; w.clipsContent = true;
w.fills = [{type:'SOLID', color:{r:1,g:1,b:1}}];
w.resize(1080 * srcs.length, Math.max(...srcs.map(s => s.height)));
w.x = -60000; w.y = 0;
srcs.forEach((s, i) => { const c = s.clone(); w.appendChild(c); c.x = i * 1080; c.y = 0; });
return { strip: w.id, width: w.width };
```

- **Review:** call `get_screenshot` with `maxDimension: 2400`, then download it with the curl command in the result.
- **Export:** set `maxDimension` to the strip width (full size), download it, then run `python3 ${CLAUDE_PLUGIN_ROOT}/scripts/split_strip.py strip.png <slide count> <out folder>`.

Delete the strip afterwards:
```js
const n = await figma.getNodeByIdAsync('STRIP_ID'); if (n && n.name.startsWith('tmp-')) n.remove(); return 'ok';
```

## G. Measure past work (client study)

Counts colours, fonts and text sizes across the client's existing slides. Put the client's frame IDs in `IDS`, or leave it empty and set `NAME` to a frame-name prefix (for example `'K'` for the K row). Read-only.

```js
const IDS = [];            // e.g. ['129:2', '129:40']
const NAME = '';           // or a frame-name prefix
let frames = [];
if (IDS.length) { for (const id of IDS) frames.push(await figma.getNodeByIdAsync(id)); }
else frames = figma.currentPage.children.filter(n => n.type === 'FRAME' && n.name.startsWith(NAME) && /^[A-Z]\d\d /.test(n.name));
const hex = c => '#' + [c.r,c.g,c.b].map(v => Math.round(v*255).toString(16).padStart(2,'0')).join('').toUpperCase();
const bg = {}, fill = {}, textCol = {}, fonts = {}, sizes = {};
const add = (o, k, w = 1) => { o[k] = (o[k] || 0) + w; };
for (const f of frames) {
  for (const p of (f.fills || [])) if (p.type === 'SOLID' && p.visible !== false) add(bg, hex(p.color));
  for (const n of f.findAll(() => true)) {
    if (n.type === 'TEXT') {
      for (const s of n.getStyledTextSegments(['fontName','fontSize','fills'])) {
        const len = s.end - s.start;
        add(fonts, s.fontName.family + ' ' + s.fontName.style, len);
        add(sizes, Math.round(s.fontSize), len);
        for (const p of s.fills) if (p.type === 'SOLID') add(textCol, hex(p.color), len);
      }
    } else if ('fills' in n && Array.isArray(n.fills)) {
      for (const p of n.fills) if (p.type === 'SOLID' && p.visible !== false) add(fill, hex(p.color), n.width * n.height / 1e4);
    }
  }
}
const top = (o, k = 10) => Object.entries(o).sort((a,b) => b[1]-a[1]).slice(0, k).map(([a,b]) => `${a} ×${Math.round(b)}`);
return { slides: frames.length, background: top(bg), shapeFills: top(fill), textColours: top(textCol), fonts: top(fonts, 14), textSizes: top(sizes, 14) };
```

Numbers are weighted: text by character count, shapes by area. Read them with `client-study.md` → "Reading the numbers", then confirm with screenshots.

## F. Clean up before you finish

```js
const tmp = figma.currentPage.children.filter(n => n.name.startsWith('tmp-'));
tmp.forEach(n => n.remove()); return tmp.length;
```
