#!/usr/bin/env bash
# Download a Pinterest pin's image, or every slide of a carousel pin.
# Usage: pin_images.sh <pin.it or pinterest.com/pin link> <output folder>
# Writes pin-1.jpg, pin-2.jpg, ... and prints each saved path.
set -euo pipefail
[ $# -eq 2 ] || { echo "usage: $0 <pin link> <out dir>" >&2; exit 2; }
LINK="$1"; OUT="$2"; mkdir -p "$OUT"
UA="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130 Safari/537.36"
URL=$(curl -sIL -A "$UA" -o /dev/null -w '%{url_effective}' "$LINK")
PIN_ID=$(printf '%s' "$URL" | grep -oE '/pin/[0-9]+' | head -1 | cut -d/ -f3 || true)
[ -n "$PIN_ID" ] || { echo "Could not resolve a pin ID from $LINK (got $URL)" >&2; exit 1; }
PARSE='
import sys, re, json
h = sys.stdin.read()
m = re.search(r"<meta content=\"([^\"]+)\"[^>]*property=\"og:image\"", h) or \
    re.search(r"property=\"og:image\"[^>]*content=\"([^\"]+)\"", h)
og = m.group(1) if m else ""
og_key = og.rsplit("/", 1)[-1]
def biggest(images):
    return max(images.values(), key=lambda v: (v.get("width") or 0))["url"]
out = []
key = "\"carousel_slots\":"
for m2 in re.finditer(re.escape(key), h):
    try:
        slots, _ = json.JSONDecoder().raw_decode(h[m2.end():])
    except Exception:
        continue
    urls = [biggest(s["images"]) for s in (slots or []) if s.get("images")]
    # The pin page also embeds related pins; keep the carousel that holds this pin image.
    if urls and (not og_key or any(u.endswith(og_key) for u in urls)):
        out = urls
        break
if not out and og:
    out = [og]
print("\n".join(out))
'
# Pinterest leaves the carousel data out of some responses, so fetch 3 times and keep the longest result.
URLS=""
for attempt in 1 2 3; do
  got=$(curl -sL -A "$UA" "https://www.pinterest.com/pin/$PIN_ID/" | python3 -c "$PARSE" || true)
  if [ "$(printf '%s' "$got" | grep -c .)" -gt "$(printf '%s' "$URLS" | grep -c .)" ]; then URLS="$got"; fi
done
[ -n "$URLS" ] || { echo "No image found (Pinterest may be showing a login wall). Use the Chrome fallback in sources-and-photos.md." >&2; exit 1; }
n=0
while IFS= read -r u; do
  n=$((n+1)); ext="${u##*.}"; f="$OUT/pin-$n.$ext"
  orig=$(printf '%s' "$u" | sed -E 's#/[0-9]+x[0-9]*/#/originals/#')
  curl -sfL -A "$UA" -o "$f" "$orig" || curl -sfL -A "$UA" -o "$f" "$u"
  echo "$f"
done <<< "$URLS"
