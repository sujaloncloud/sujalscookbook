---
name: yg-carousel
description: Build a SimplePlan Media Instagram carousel in the YG Carousels Figma file from a source link (YouTube video, blog post, article or Instagram post) and a Pinterest pin to copy the design from. Use when someone gives a "reference" or "source" plus a "pin" and wants a carousel, or asks to make, rebuild, review or export YG / SimplePlan carousels.
---

# YG Carousel

You turn two links into a finished carousel in Figma:
- **Source**: what the carousel says. Use only facts and examples from it.
- **Pin**: how the carousel looks. Copy its layout, type and mood, then apply the SimplePlan brand.

Work through steps 1 to 8 in order without stopping for approval. Stop only when an input is missing, a connector is missing, or a rule below says to ask.

## Settings

| Setting | Value |
|---|---|
| Figma file | `YavCS50xyQkbElj2DyTlTI` (YG Carousels), page `0:1` |
| Slide size | 1080 × 1350 (Instagram portrait) |
| Slide gap in a row | 40 px (next slide x = previous x + 1120) |
| Row gap | Put the new row 300 px below the lowest existing row |
| Drive export folder | `1t_mZQemdr2k7LijC-4xfsIdZaYvU3HkK` ("YG Carousels"), with one folder per carousel ("Carousel N") |
| Our brand photos | Named images on Figma frame `44:2` ("07 Brands We Built"), plus four on `96:102` ("D08 Our Work"). Reuse them with recipe D2; never re-upload. |

## Tools you need

- **Figma MCP**: `create_session`, `use_figma`, `get_screenshot`, `upload_assets`. Load the `figma-use` skill before the first `use_figma` call, and pass `skillNames: "figma-use,figma-generate-design"` on every call that changes the file.
- **Source readers**: `vidiq_video_transcript` for YouTube; the `web-fetch` agent or WebFetch for blogs; Claude in Chrome for Instagram.
- **Google Drive** connector (step 8 only).
- **Shell** with `python3`, Pillow and `curl` for the scripts in `${CLAUDE_PLUGIN_ROOT}/scripts`.

If the Figma MCP is not connected, say so and stop. If another reader is missing, use the fallback in `references/sources-and-photos.md`.

Keep all scratch files (transcripts, pin images, photos, exports) in your scratchpad directory, one folder per carousel.

## Step 1: Read the source

Follow `references/sources-and-photos.md` → "Reading the source". Write `source-notes.md` with:
1. The single main idea, in one sentence.
2. Every claim with its number, date and place (for example "46% of **US** Gen Z adults").
3. Every brand, person and example named, each with what the source says about it.
4. Anything you could not read or check.

Every fact on a slide must trace back to this file. If the source gives no real example for a point, find a real one in step 4 or cut the point. Never invent a brand, number or quote.

## Step 2: Read the pin

1. Run `bash ${CLAUDE_PLUGIN_ROOT}/scripts/pin_images.sh <pin link> <folder>`. It downloads the pin image, and every slide image if the pin is a carousel.
2. Open each image with Read and look at it closely.
3. Fill in `references/style-spec.md` as `style-spec.md`, covering: background, colour roles, fonts, text sizes, grid and margins, photo treatment, decorations, texture yes/no, and what recurs on every slide.
4. Apply the brand rules in `references/brand.md`. Brand colour, name and texture rules win over the pin.

## Step 3: Write the copy

Follow `references/copy-rules.md`. Write `copy.md` with one block per slide: the frame name, the headline, the body, and the photo needed.
- Slide 1 is the hook. It must match the topic exactly.
- Then 4 to 9 body slides with one idea each, a real example, and at most 3 short lines of body text.
- The last slide is the close and call to action. "SimplePlan Media" appears once in the whole carousel.

Then run the copy check in `references/copy-rules.md` ("AI-tell check"). If the `copy-editing` skill is installed, run it in point-edit mode on the copy as well.

## Step 4: Get the photos

Follow `references/sources-and-photos.md` → "Finding photos". Each brand on a slide gets a photo of that brand (its product, store or ad). Use stock photos only for slides that name no brand. Notes such as "use this picture on slide 1" or "use our brand pictures" override this.

## Step 5: Build in Figma

Follow `references/figma-recipes.md`:
1. Call `create_session` once and reuse the `sessionId` on every call.
2. List the existing rows and pick the next free y and the next unused frame letter (recipe A).
3. Build the slides, two or three per `use_figma` call, returning every node ID (recipes B and C).
4. Upload photos and place them (recipe D).

Name each frame `<Letter><NN> <Short name>`, for example `K01 Cover` or `K04 Haldiram's`.

## Step 6: Check every slide

Screenshot each slide (`get_screenshot`, `maxDimension` 1350) and fix everything in `references/review-checklist.md` → "Layout". The most common problems are text overflowing its box, text overlapping a photo or another line, a wrong page number, and the brand name used more than once.

## Step 7: Review it as Yogesh would

Go through `references/review-checklist.md` → "Yogesh review" one slide at a time. For each slide, write the comment Yogesh would most likely leave, then fix it. Screenshot again after the fixes. Repeat until no slide gets a comment.

## Step 8: Report back

Reply with:
1. A link to the first frame: `https://www.figma.com/design/YavCS50xyQkbElj2DyTlTI/YG-Carousels?node-id=<id with - instead of :>`.
2. A small strip image of all the slides (recipe E), sent to the user.
3. A table with one row per slide: the frame, the headline, and where its fact or photo came from.
4. The predicted Yogesh comments you fixed, and anything you could not fix or verify.

Then ask whether to export to Google Drive. Export only on a yes, following `references/export-drive.md`.

## Editing an existing carousel

When the user asks to change, review or re-export carousels that already exist, skip steps 1 to 4. Read the frames (recipe A), make the change, and run steps 6 to 8 on the slides you touched. When you apply feedback to one carousel, also predict the same comments on the other carousels and fix them there.
