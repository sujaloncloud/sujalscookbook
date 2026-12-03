# YG Carousel

Give Claude two links and get a finished SimplePlan Media Instagram carousel in the **YG Carousels** Figma file:

```
/yg-carousel:carousel https://youtu.be/xxxx https://pin.it/xxxx
```

- **First link: the source.** A YouTube video, blog post, article or Instagram post. The carousel's content comes only from here.
- **Second link: the pin.** The Pinterest design to copy. Claude copies its layout, fonts and mood, then switches to the SimplePlan brand.
- **Optional notes**, in plain words after the links:
  - `use this picture on slide 1` (attach the image)
  - `use our brand examples`
  - `no texture`
  - `8 slides`
  - `add slides if needed`

Claude then reads the source, studies the pin, writes the copy, finds real brand photos, and builds the slides in Figma. It checks every slide against the team's review rules and sends you a link, a preview strip and a slide-by-slide summary. It asks before exporting to Google Drive.

## What you need

| Need | Why | How |
|---|---|---|
| Claude Code (desktop app or CLI) | Runs the workflow | claude.com/claude-code |
| **Figma** connector, with edit access to the YG Carousels file | Builds the slides | Settings → Connectors → Figma, signed in with an account that can edit the file |
| **Google Drive** connector | Export (optional) | Settings → Connectors → Google Drive |
| **vidIQ** connector | YouTube transcripts (optional; falls back to the page text) | Settings → Connectors |
| **Claude in Chrome** | Instagram sources, and pins that block plain downloads (optional) | Chrome extension |
| `python3` with Pillow, and `curl` | Helper scripts | `pip3 install pillow` |

## Install

From the folder that contains this repo:

```
/plugin marketplace add ./yg-carousel
/plugin install yg-carousel@simpleplan
```

If the repo is on GitHub, use `/plugin marketplace add <owner>/<repo>` instead. Restart Claude Code after installing. The `/yg-carousel:carousel` command and the `yg-carousel` skill are then available. You can also skip the command and just say "make a carousel from <source> using <pin>".

## What happens, step by step

1. **Read the source.** Claude saves a transcript or notes and lists every claim, number and brand. Nothing goes on a slide unless it is in the source or comes from research on a real brand.
2. **Read the pin.** `scripts/pin_images.sh` downloads the pin image, or every slide of a carousel pin. Claude writes a style spec covering colours, fonts, grid, photo style and texture.
3. **Write the copy.** Slide 1 is the hook, then one idea per slide with a real example, then the close. No jargon, no paragraph walls, no AI-sounding phrases.
4. **Get the photos.** Every brand mentioned gets a photo of that brand. Photos come from the brand's site, Wikimedia Commons, or our own brand photos in the file.
5. **Build in Figma.** A new row below the existing carousels, with frames named `K01 Cover`, `K02 …`.
6. **Check the layout.** Claude screenshots every slide and fixes overflow, overlaps and page numbers.
7. **Review it as Yogesh would.** Claude predicts the comment Yogesh would leave on each slide and fixes it first.
8. **Report back.** You get a Figma link, a preview strip and a slide table, and Claude asks before exporting to Drive.

## Repo layout

```
.claude-plugin/        plugin.json and marketplace.json (install metadata)
commands/carousel.md   the /yg-carousel:carousel command
skills/yg-carousel/
  SKILL.md             the full workflow (steps 1–8) and file settings
  references/
    brand.md               colours, name rule, texture rule, fonts
    style-spec.md          template for reading a pin
    copy-rules.md          slide structure, writing rules, AI-tell check
    sources-and-photos.md  reading sources, finding photos, pin fallback
    figma-recipes.md       tested Figma Plugin API code (build, edit, photos, strips)
    review-checklist.md    layout checks and Yogesh's review patterns
    export-drive.md        Drive export and update
scripts/
  pin_images.sh        download a pin's image(s)
  commons_search.sh    search Wikimedia Commons for brand photos
  prep_photo.py        resize and convert a photo for upload
  figma_upload.sh      post a photo to a Figma upload URL
  split_strip.py       cut a full-size strip screenshot into slide JPEGs
  changed_slides.py    list slides that changed between two exports
```

## Changing the rules

- New review feedback: add the pattern to `references/review-checklist.md` and, if it is a writing rule, to `references/copy-rules.md`.
- New brand colour or font: edit `references/brand.md`.
- Different Figma file or Drive folder: edit the Settings table at the top of `skills/yg-carousel/SKILL.md`.

Bump `version` in `.claude-plugin/plugin.json` after a change, then run `/plugin update yg-carousel@simpleplan` on each machine.
