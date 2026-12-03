#!/usr/bin/env bash
# Look up a brand in the Open Design design-system library (github.com/nexu-io/open-design).
#   od_design_system.sh list                  list every design system (slug)
#   od_design_system.sh find "<brand name>"   list slugs that match the name
#   od_design_system.sh get <slug> <out dir>  download DESIGN.md (and tokens.css if present)
set -euo pipefail
REPO="nexu-io/open-design"
RAW="https://raw.githubusercontent.com/$REPO/main/design-systems"
API="https://api.github.com/repos/$REPO/contents/design-systems"
UA="carousel-tool/1.0"

list() {
  curl -sfL -A "$UA" "$API" | python3 -I -c '
import json, sys
for e in json.load(sys.stdin):
    if e.get("type") == "dir" and not e["name"].startswith("_"):
        print(e["name"])'
}

case "${1:-}" in
  list) list ;;
  find)
    [ -n "${2:-}" ] || { echo "usage: $0 find \"<brand>\"" >&2; exit 2; }
    list | python3 -I -c '
import re, sys
norm = lambda t: re.sub(r"[^a-z0-9]", "", t.lower())
q = norm(sys.argv[1])
hits = [s.strip() for s in sys.stdin if s.strip() and (q in norm(s) or (len(norm(s)) >= 4 and norm(s) in q))]
print("\n".join(hits) if hits else "NO MATCH for \"%s\" in Open Design library" % sys.argv[1])' "$2" ;;
  get)
    [ -n "${2:-}" ] && [ -n "${3:-}" ] || { echo "usage: $0 get <slug> <out dir>" >&2; exit 2; }
    mkdir -p "$3"
    curl -sfL -A "$UA" "$RAW/$2/DESIGN.md" -o "$3/DESIGN.md" || { echo "no DESIGN.md for $2" >&2; exit 1; }
    curl -sfL -A "$UA" "$RAW/$2/tokens.css" -o "$3/tokens.css" 2>/dev/null || rm -f "$3/tokens.css"
    ls "$3" ;;
  *) sed -n '2,5p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
esac
