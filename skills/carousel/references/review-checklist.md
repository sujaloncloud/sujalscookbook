# Review checklist

Run "Layout" in step 7 and "Yogesh review" in step 8. Check every slide; don't sample.

## Layout (from the screenshot)

- [ ] No text overflows its box or the slide. For text set to auto-height, check `node.y + node.height` against what sits below it.
- [ ] No text overlaps a photo, a shape or another text box.
- [ ] Headlines that should fit on one line do. If one wraps into the body, shorten it before you shrink the font.
- [ ] Text inside circles or ovals stays inside the shape.
- [ ] Page counters run 01 to N in order, with the right total.
- [ ] Every colour on the slides is in the client's `DESIGN.md` palette (or a photo). No stray accent from the pin.
- [ ] Fonts are the client's display and body fonts (or the substitutes noted in `DESIGN.md`).
- [ ] The client's name and logo follow `client.md` → "Name and logo rule".
- [ ] Nothing from `client.md` → "Banned" appears.
- [ ] A cover next to one of the client's past covers looks like it belongs to the same account.
- [ ] Texture is used only if the pin is textured.
- [ ] Photos are cropped on the subject (no cut-off faces or logos) and are not stretched.
- [ ] Text on a photo is readable. If not, add a dark overlay at 45–60% opacity or lower the photo's saturation.

## Yogesh review

Yogesh Gangotia reviews carousels in Figma comments. Predict his comment for each slide, then fix it. These are his real comments, grouped by pattern:

| Pattern | His words (paraphrased) | Fix |
|---|---|---|
| Hook doesn't match the topic | "This is about brands, why does it say apps?" | Rewrite the hook around the exact topic |
| Unexplained term | "What are dark patterns?" | Explain it in plain words on that slide, or cut it |
| No example | "Shrinkflation had an example, this doesn't" | Add a real, named example from the source or research |
| Fake or weak brand | "This brand does not work", "That's a fake brand" | Swap in a real, well-known brand |
| Brand named but not shown | "A case study with no brand photos is not well thought" | Add a photo of that brand on its slide |
| Unrelated image | "Why is this brand here?" | Remove it, or replace it with the brand being discussed |
| Vague who or where | "What shop are we talking about?" | Name the shop, the country, the platform |
| Paragraph wall | "Too much text" | Cut to at most 3 short lines, or split the slide |
| Confusing logic | "What does 'earning and trust' mean?" | Rewrite as one plain sentence that follows from the slide before |
| Censored word | "Write it properly" | Write "en-shit-ification", not "en-sh*t" |

Also predict these comments, which follow from the same pattern:
- "Which algorithm?" or "What data?": name the source.
- "Which country?": label every statistic with its place and year.
- "Formula is confusing": add a worked example with real numbers.
- "Stock photo, show the brand": use the brand's own image.

Also check the client's `client.md` → "Reviewer notes" and predict those comments too.

Write the predicted comments and their fixes in your step 9 report. When a real review adds a new client-specific comment, add it to that client's "Reviewer notes".
