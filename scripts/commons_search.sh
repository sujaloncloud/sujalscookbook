#!/usr/bin/env bash
# Search Wikimedia Commons for photos.
# Usage: commons_search.sh "<query>" [max results]
# Prints: width x height <tab> title <tab> direct image URL
set -euo pipefail
Q="${1:?usage: $0 \"query\" [n]}"; N="${2:-8}"
curl -sG "https://commons.wikimedia.org/w/api.php" -A "carousel-tool/1.0" \
  --data-urlencode "action=query" --data-urlencode "format=json" \
  --data-urlencode "generator=search" --data-urlencode "gsrnamespace=6" \
  --data-urlencode "gsrlimit=$N" --data-urlencode "gsrsearch=$Q" \
  --data-urlencode "prop=imageinfo" --data-urlencode "iiprop=url|size" |
python3 -c '
import sys, json
d = json.load(sys.stdin).get("query", {}).get("pages", {})
for p in sorted(d.values(), key=lambda p: p.get("index", 0)):
    i = (p.get("imageinfo") or [{}])[0]
    w, h, u = i.get("width"), i.get("height"), i.get("url")
    print(str(w) + "x" + str(h) + "\t" + p["title"] + "\t" + str(u))
'
