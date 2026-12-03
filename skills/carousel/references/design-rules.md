# Design rules

## Who decides what

| Decision | Comes from |
|---|---|
| Colours, fonts, logo, name rule, photo treatment, voice | The client's `DESIGN.md` and `client.md` |
| Layout, grid, composition, where text and photos sit, decorations, page-counter position | The pin |
| Texture | The pin (see below), unless `DESIGN.md` says the client never uses texture |
| Content | The source |

When the pin and the client clash, map the pin's colour roles onto the client's: the pin's accent becomes the client's accent, its background becomes the client's background, its text colour becomes the client's ink. Swap the pin's fonts for the client's display and body fonts at the pin's sizes and weights.

## Texture

- Use texture **only if the pin is textured** (paper grain, collage, scans). If the pin is clean and flat, keep the slides flat with solid fills.
- When you do use texture, make it look natural: soft paper grain, no hard outlines or visible edges around cut-outs.

## Fonts

Use the fonts in `DESIGN.md`. Check exact style names with `figma.listAvailableFontsAsync()` before using them ("Semi Bold" vs "SemiBold"). If the profile names no font for a role, pick from what is installed in Figma:

| Pin looks like | Try |
|---|---|
| Clean grotesk sans | Inter, Instrument Sans, Space Grotesk, Jost |
| Editorial serif | Instrument Serif, Playfair Display |
| Mono / typewriter | IBM Plex Mono, Space Mono |
| Handwriting / marker | Caveat Brush, Gochi Hand, Permanent Marker |
| Elegant script | Mrs Saint Delafield, Pinyon Script |

## Slide furniture

- The client's name or logo follows `client.md` → "Name and logo rule". Default: once per carousel, on the cover or the close, never both. Never stack the name, a tagline and a handle on the same slide.
- Page counter on every slide except the cover, in the style from `DESIGN.md` or the pin (`02 / 08`, `02 OF 08`). Update every counter when you add or remove a slide.
- A small swipe cue on the cover only, unless the pin repeats it.
- Body text is at least 30 px. Headlines are at least 64 px.
