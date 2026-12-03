#!/usr/bin/env python3
"""List slides that look different between two export folders, with the SHA-256 for upload.
Usage: changed_slides.py <old dir> <new dir>
Compares 'Slide K.jpg' files by pixels (small JPEG noise is ignored)."""
import hashlib, os, re, sys
from PIL import Image, ImageChops

if len(sys.argv) != 3:
    sys.exit(__doc__)
old, new = sys.argv[1], sys.argv[2]
files = sorted((f for f in os.listdir(new) if re.match(r"Slide \d+\.jpg$", f)),
               key=lambda f: int(re.findall(r"\d+", f)[0]))
changed = 0
for f in files:
    np_, op = os.path.join(new, f), os.path.join(old, f)
    diff = True
    if os.path.exists(op):
        a = Image.open(np_).convert("L").resize((270, 338))
        b = Image.open(op).convert("L").resize((270, 338))
        diff = sum(ImageChops.difference(a, b).histogram()[20:]) > 200
    if diff:
        changed += 1
        sha = hashlib.sha256(open(np_, "rb").read()).hexdigest()
        print(f"CHANGED\t{f}\t{sha}\t{os.path.abspath(np_)}")
print(f"{changed} of {len(files)} slides changed", file=sys.stderr)
