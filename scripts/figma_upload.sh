#!/usr/bin/env bash
# Post one image to a Figma MCP upload URL (from the upload_assets tool).
# Usage: figma_upload.sh "<submitUrl>" <image file>
# Prints the imageHash. URLs are single-use and expire after 10 minutes.
set -euo pipefail
URL="${1:?usage: $0 <submitUrl> <file>}"; F="${2:?missing file}"
case "$(printf %s "$F" | tr A-Z a-z)" in *.png) T=image/png;; *.webp) T=image/webp;; *.gif) T=image/gif;; *) T=image/jpeg;; esac
R=$(curl -sf -X POST -F "file=@$F;type=$T" "$URL") || { echo "upload failed for $F" >&2; exit 1; }
printf '%s' "$R" | grep -oE '"imageHash"[^,}]*' | head -1 | sed -E 's/.*"([0-9a-f]{40})".*/\1/'
