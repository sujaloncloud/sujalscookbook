# Sources and photos

## Reading the source

| Source | How to read it | Fallback |
|---|---|---|
| YouTube (`youtu.be/<id>`, `youtube.com/watch?v=<id>`) | `vidiq_video_transcript` with the video ID. Save the full text to `transcript.txt`. | The `web-fetch` agent on `https://www.youtube.com/watch?v=<id>` for the title, description and chapters. Tell the user the transcript was unavailable. |
| Blog or article | The `web-fetch` agent (or WebFetch). Ask for the title, author, every section heading with its key point, and every brand, number and example named. | Claude in Chrome: open the page, then `get_page_text`. |
| Instagram post | Claude in Chrome: open the post, read the caption, and screenshot each slide (`?img_index=N`). | Ask the user to paste the caption and screenshots. |

For a long transcript, pipe it to the local model if it is available (`cat transcript.txt | ask-qwen "List every claim, number, brand and example in order:"`). Spot-check what it returns against the transcript, because it is a small model.

Find a specific quote or number in the saved file with `grep -n`. Don't rely on memory.

## Finding photos

Priority for a slide about a brand:
1. **The user's photo**, if one was attached for that slide.
2. **The client's own photos**, for slides about the client or its products: the frames or folders in `client.md` → "Photo library" (recipe D2), or images from their past carousels, website or Instagram.
3. **The brand's own image**: the `og:image` on its website or product page:
   ```bash
   curl -sL -A "Mozilla/5.0" https://brand.com | grep -oE '<meta[^>]+og:image[^>]+>' | head -1
   ```
4. **Wikimedia Commons**, for stores, products and logos in use:
   ```bash
   bash ${CLAUDE_PLUGIN_ROOT}/scripts/commons_search.sh "Haldiram's store" 8
   ```
5. **Stock-style photos**, only for slides that name no brand.

Rules:
- One brand per photo slot, and it must be the brand the slide names.
- Open every downloaded photo with Read before you upload it, to confirm it shows what the slide says.
- Prepare each photo before upload: `python3 ${CLAUDE_PLUGIN_ROOT}/scripts/prep_photo.py in.jpg out.jpg` (converts to RGB JPEG and caps the size at 2000 px).
- Put each download in its own new folder, and never run anything from inside that folder.

## Pins

`scripts/pin_images.sh` follows `pin.it` short links, reads `og:image` for single pins, and reads `carousel_slots` for carousel pins. It tries the `originals/` size first and falls back to `736x/`.

If it finds nothing (Pinterest sometimes serves a login wall), use Claude in Chrome: open the pin and run this in `javascript_tool`:
```js
const h=document.documentElement.innerHTML;
[...new Set(h.match(/https:\/\/i\.pinimg\.com\/originals\/[^"\\ ]+\.(jpg|png|webp)/g)||[])].slice(0,12)
```
The first result is usually the pin itself. Others may be related pins, so confirm by looking at each one.
