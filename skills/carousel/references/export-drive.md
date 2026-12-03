# Export to Google Drive

Only export after the user says yes.

## Layout in Drive

```
<Client> Carousels/           folder ID in client.md → "Drive export folder"
  Carousel 1/  Slide 1.jpg, Slide 2.jpg, …
  Carousel 2/
  …
```

Each carousel gets its own folder. Slides are 1080 × 1350 JPEGs; story frames are 1080 × 1920.

If `client.md` has no Drive folder, ask the user for one. If they want a new one, create `<Client> Carousels` with `create_file` (`contentMimeType: application/vnd.google-apps.folder`) where they say, and save its ID in `client.md`.

## New carousel

1. Make a full-size strip (recipe E) and split it into slides:
   `python3 ${CLAUDE_PLUGIN_ROOT}/scripts/split_strip.py strip.png <n> out/c<N>`
   This writes `out/c<N>/Slide 1.jpg` and so on.
2. Find the highest "Carousel N" folder: `search_files` with `parentId = '<client folder ID>' and mimeType = 'application/vnd.google-apps.folder'`.
3. Create "Carousel N+1" with `create_file` (`contentMimeType: application/vnd.google-apps.folder`, `parentId` set to the client folder).
4. Upload each slide with `create_file`:
   - `title: "Slide K.jpg"`, `contentMimeType: image/jpeg`, `disableConversionToGoogleType: true`
   - `base64Content: "sha256:<sha256 of the file>:<absolute path>"` (get the hash with `shasum -a 256`)

## Updating carousels already in Drive

Drive can't swap the content of an existing file, so replace only the slides that changed:
1. Export the new slides (step 1 above) into `new/`.
2. Run `python3 ${CLAUDE_PLUGIN_ROOT}/scripts/changed_slides.py old/ new/` to list the slides that look different. It also prints each file's SHA-256 for upload. If you don't have the old files, treat every slide as changed.
3. Upload each changed slide with the same title, then move the old file to Drive's trash with `trash_file`. Trash can be undone; never delete permanently.
4. Check: list the folder again and confirm there is exactly one `Slide K.jpg` for each K, with nothing missing.

Tell the user that the folder links stay the same, but links to single old images now point to trashed files.
