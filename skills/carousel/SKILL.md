---
name: carousel
description: Build an Instagram carousel in Figma for a client. First ask who it is for and what has been made for them before, study that work into an Open Design DESIGN.md (the client's design language), then build the carousel from a source link (YouTube, blog, article or Instagram post) and a Pinterest pin. Use when someone wants a carousel for a brand or client, gives a "reference"/"source" plus a "pin", or asks to rebuild, review or export carousels.
---

# Carousel

Three inputs make one carousel:
- **Client**: who it is for. Their design language (colours, type, logo, voice) comes from what we made for them before, saved as a `DESIGN.md`.
- **Source**: what the carousel says. Use only facts and examples from it.
- **Pin**: how the slides are laid out. Copy its composition, grid and decorations; dress it in the client's design language.

Work through steps 0 to 9 in order. Step 0 always asks the user two questions. After that, run without stopping for approval; stop only when an input or connector is missing or a rule below says to ask.

## Settings

| Setting | Value |
|---|---|
| Slide size | 1080 × 1350 (Instagram portrait) |
| Slide gap in a row | 40 px (next slide x = previous x + 1120) |
| Row gap | New row 300 px below the lowest existing row on the page |
| Client profiles (read) | `~/.claude/sujalscookbook/clients/<slug>/` first, then `${CLAUDE_PLUGIN_ROOT}/clients/<slug>/` |
| Client profiles (write) | `~/.claude/sujalscookbook/clients/<slug>/` |
| Open Design library | `https://github.com/nexu-io/open-design`, folder `design-systems/` |

`<slug>` is the client name in lowercase with hyphens: "Haldiram's" → `haldirams`.

## Tools you need

- **Figma MCP**: `create_session`, `use_figma`, `get_screenshot`, `upload_assets`, `create_new_file`. Load the `figma-use` skill before the first `use_figma` call, and pass `skillNames: "figma-use,figma-generate-design"` on every call that changes the file.
- **Source readers**: `vidiq_video_transcript` for YouTube; the `web-fetch` agent or WebFetch for blogs; Claude in Chrome for Instagram and for measuring websites.
- **Google Drive** connector (past work in Drive, and export).
- **Shell** with `python3`, Pillow and `curl` for the scripts in `${CLAUDE_PLUGIN_ROOT}/scripts`.

If the Figma MCP is not connected, say so and stop. If another reader is missing, use the fallback in `references/sources-and-photos.md`.

Keep scratch files (transcripts, pin images, photos, exports) in your scratchpad directory, one folder per carousel.

## Step 0: Client intake (always ask)

Ask both questions in one message, plus any missing source or pin:
1. **Who are we making this carousel for?** Skip only if the command already named the client.
2. **What have we made for them before?** Ask for links: Figma files or frames, a Drive folder, their Instagram handle, their website, a brand guide. "Nothing yet" is a valid answer.

Then look for an existing profile (`DESIGN.md` and `client.md`) in the two client folders from Settings.
- **Profile found**: load it. If the user gave past work that the profile's "Studied from" list doesn't include, run step 1 on just the new work and update the profile.
- **No profile**: run step 1 in full.

## Step 1: Study the client's design language

Follow `references/client-study.md`. In short:
1. **Check the Open Design library** for the brand: `bash ${CLAUDE_PLUGIN_ROOT}/scripts/od_design_system.sh find "<client>"`. A match is a starting point only; our own past work for the client wins.
2. **Measure our past work**, never guess:
   - Figma: recipe G in `references/figma-recipes.md` (colour, font and size frequencies), plus screenshots of 3 to 6 slides.
   - Instagram, website, Drive or PDF: screenshots and the measuring snippet in `references/client-study.md`.
3. **Write the profile** into `~/.claude/sujalscookbook/clients/<slug>/`:
   - `DESIGN.md` in Open Design format (template: `${CLAUDE_PLUGIN_ROOT}/clients/_template/DESIGN.md`).
   - `client.md` with the working details: Figma file and page, Drive folder, logo and name rule, photo library, banned brands, reviewer notes (template: `${CLAUDE_PLUGIN_ROOT}/clients/_template/client.md`).
4. **No past work at all**: build the profile from their website or brand guide. If there is nothing, propose 2 or 3 colours and fonts that fit the pin and the brand, and ask the user to confirm before step 5.

Show the user a 5-line summary of the design language (main colours with hex, fonts, logo rule, photo style, voice) before you start building. Don't wait for a reply unless the profile was built with no past work.

## Step 2: Read the source

Follow `references/sources-and-photos.md` → "Reading the source". Write `source-notes.md` with:
1. The single main idea, in one sentence.
2. Every claim with its number, date and place (for example "46% of **US** Gen Z adults").
3. Every brand, person and example named, each with what the source says about it.
4. Anything you could not read or check.

Every fact on a slide must trace back to this file. If the source gives no real example for a point, find a real one in step 5 or cut the point. Never invent a brand, number or quote.

## Step 3: Read the pin

1. Run `bash ${CLAUDE_PLUGIN_ROOT}/scripts/pin_images.sh <pin link> <folder>`. It downloads the pin image, and every slide image if the pin is a carousel.
2. Open each image with Read and look at it closely.
3. Fill in `references/style-spec.md` as `style-spec.md`.
4. Merge pin and client with the precedence table in `references/design-rules.md`: the client's `DESIGN.md` decides colour, type, logo and voice; the pin decides layout, composition, decorations and texture.

## Step 4: Write the copy

Follow `references/copy-rules.md`, in the voice from the client's `DESIGN.md`. Write `copy.md` with one block per slide: the frame name, the headline, the body, and the photo needed.
- Slide 1 is the hook. It must match the topic exactly.
- Then 4 to 9 body slides with one idea each, a real example, and at most 3 short lines of body text.
- The last slide is the close and call to action. Follow the name and logo rule in `client.md`.

Then run the "AI-tell check" in `references/copy-rules.md`. If the `copy-editing` skill is installed, run it in point-edit mode on the copy as well.

## Step 5: Get the photos

Follow `references/sources-and-photos.md` → "Finding photos". Each brand on a slide gets a photo of that brand. Use stock photos only for slides that name no brand. Notes such as "use this picture on slide 1" override this.

## Step 6: Build in Figma

Follow `references/figma-recipes.md`:
1. Pick the file from `client.md`. If there is none, ask the user for a Figma file link, or create one named `<Client> Carousels` with `create_new_file` and save its key in `client.md`.
2. Call `create_session` once and reuse the `sessionId` on every call.
3. Find the next free row and frame letter on the page (recipe A).
4. Build the slides, two or three per `use_figma` call, returning every node ID (recipes B and C).
5. Upload photos and place them (recipe D).

Name each frame `<Letter><NN> <Short name>`, for example `K01 Cover` or `K04 Haldiram's`.

## Step 7: Check every slide

Screenshot each slide (`get_screenshot`, `maxDimension` 1350) and fix everything in `references/review-checklist.md` → "Layout", including the client checks against `DESIGN.md` and `client.md`.

## Step 8: Review it as Yogesh would

Go through `references/review-checklist.md` → "Yogesh review" one slide at a time. Write the comment Yogesh would most likely leave on each slide, then fix it. Screenshot again after the fixes. Repeat until no slide gets a comment.

## Step 9: Report back

Reply with:
1. A link to the first frame: `https://www.figma.com/design/<fileKey>/<file name>?node-id=<id with - instead of :>`.
2. A small strip image of all the slides (recipe E), sent to the user.
3. A table with one row per slide: the frame, the headline, and where its fact or photo came from.
4. The predicted Yogesh comments you fixed, and anything you could not fix or verify.
5. If you created or changed a client profile: its path, and a note that it is only on this computer until someone adds the folder to the repo's `clients/` and commits it.

Then ask whether to export to Google Drive. Export only on a yes, following `references/export-drive.md`.

## Editing an existing carousel

When the user asks to change, review or re-export carousels that already exist, still ask step 0's first question if the client isn't clear, and load the profile. Skip steps 2 to 5. Read the frames (recipe A), make the change, and run steps 7 to 9 on the slides you touched. When you apply feedback to one carousel, also predict the same comments on the client's other carousels and fix them there. If the feedback is about the client's look or voice, add it to their `client.md` reviewer notes.
