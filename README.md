# sujalscookbook

Instagram carousels for any client, built in Figma by Claude through the Figma MCP.

```
/sujalscookbook:carousel Haldiram's https://youtu.be/xxxx https://pin.it/xxxx
```

- **Client** (words before the links): who the carousel is for.
- **First link: the source.** A YouTube video, blog post, article or Instagram post. The content comes only from here.
- **Second link: the pin.** The Pinterest design whose layout to copy.
- **Optional notes** after the links, such as `use this picture on slide 1` (attach it), `no texture` or `8 slides`.

## How it works

Claude always starts by asking two questions:
1. **Who are we making this carousel for?** (skipped if you named the client)
2. **What have we made for them before?** Figma links, a Drive folder, their Instagram, their website, a brand guide, or "nothing yet".

It then studies that past work and writes the client's design language into a `DESIGN.md`, using the format from [Open Design](https://github.com/nexu-io/open-design). It also checks Open Design's library of about 150 brand design systems for a match. Every colour, font and size is measured from the real work, not guessed. The profile is saved, so the next carousel for the same client skips straight to building.

After that, Claude:
1. Reads the source and lists every fact and brand in it.
2. Reads the pin and copies its layout, with the client's colours, fonts, logo and voice instead of the pin's.
3. Writes the copy: a hook that matches the topic, one idea per slide with a real example, no jargon.
4. Finds a real photo for every brand it mentions.
5. Builds the slides in the client's Figma file as a new row, with frames named `K01 Cover`, `K02 …`.
6. Screenshots every slide and fixes overflow, overlaps, off-brand colours and page numbers.
7. Predicts the comment Yogesh would leave on each slide and fixes it first.
8. Sends a Figma link, a preview strip and a slide table, then asks before exporting to Google Drive.

## What you need

| Need | Why | How |
|---|---|---|
| Claude Code (desktop app or CLI) | Runs the workflow | claude.com/claude-code |
| **Figma** connector, with edit access to the client's file | Studies past work, builds the slides | Settings → Connectors → Figma |
| **Google Drive** connector | Past work in Drive, export (optional) | Settings → Connectors → Google Drive |
| **vidIQ** connector | YouTube transcripts (optional) | Settings → Connectors |
| **Claude in Chrome** | Instagram, websites, pins that block downloads (optional) | Chrome extension |
| `python3` with Pillow, and `curl` | Helper scripts | `pip3 install pillow` |

Open Design itself does not need to be installed. The plugin reads its library from GitHub and writes profiles in its `DESIGN.md` format. If you do use Open Design, you can drop any client's `DESIGN.md` into its `design-systems/<client>/` folder.

## Install

From the folder that contains this repo:

```
/plugin marketplace add ./sujalscookbook
/plugin install sujalscookbook@sujalscookbook
```

If the repo is on GitHub, use `/plugin marketplace add <owner>/<repo>` instead. Restart Claude Code after installing. You can also skip the command and say "make a carousel for <client> from <source> using <pin>".

## Client profiles

```
clients/<client>/DESIGN.md   design language (Open Design format)
clients/<client>/client.md   Figma file, Drive folder, name and logo rule, banned items, reviewer notes
```

Claude saves new profiles to `~/.claude/sujalscookbook/clients/` on the computer that made the carousel. To share a profile with the team, copy its folder into this repo's `clients/` and commit it. Claude reads the local copy first, then the repo's.

## Repo layout

```
.claude-plugin/          plugin.json and marketplace.json
commands/carousel.md     the /sujalscookbook:carousel command
clients/                 shared client profiles, plus _template/
skills/carousel/
  SKILL.md               the full workflow (steps 0–9)
  references/
    client-study.md          measuring past work into DESIGN.md
    design-rules.md          what comes from the client vs the pin, texture, fonts
    style-spec.md            template for reading a pin
    copy-rules.md            slide structure, writing rules, AI-tell check
    sources-and-photos.md    reading sources, finding photos
    figma-recipes.md         tested Figma Plugin API code (build, edit, photos, strips, measuring)
    review-checklist.md      layout checks and Yogesh's review patterns
    export-drive.md          Drive export and update
scripts/
  od_design_system.sh    find and download a brand from Open Design's library
  pin_images.sh          download a pin's image(s)
  commons_search.sh      search Wikimedia Commons for brand photos
  prep_photo.py          resize and convert a photo for upload
  figma_upload.sh        post a photo to a Figma upload URL
  split_strip.py         cut a full-size strip screenshot into slide JPEGs
  changed_slides.py      list slides that changed between two exports
```

## Changing the rules

- New feedback that applies to every client: add it to `references/review-checklist.md`, and to `references/copy-rules.md` if it is a writing rule.
- Feedback for one client: add it to that client's `client.md` → "Reviewer notes".
- Bump `version` in `.claude-plugin/plugin.json` after a change, then run `/plugin update sujalscookbook@sujalscookbook` on each machine.
