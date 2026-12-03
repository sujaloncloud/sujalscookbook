#!/usr/bin/env python3
"""Split a strip screenshot (slides side by side, each 1080 px wide) into slide JPEGs.
Usage: split_strip.py <strip.png> <slide count> <out dir> [--heights 1350,1350,1920,...]
Writes '<out dir>/Slide 1.jpg' ... Story frames (1920 tall) need --heights."""
import os, sys
from PIL import Image

args = [a for a in sys.argv[1:] if not a.startswith("--heights")]
if len(args) < 3:
    sys.exit(__doc__)
strip, n, out = args[0], int(args[1]), args[2]
heights = None
for i, a in enumerate(sys.argv):
    if a.startswith("--heights"):
        val = a.split("=", 1)[1] if "=" in a else sys.argv[i + 1]
        heights = [int(x) for x in val.split(",")]
im = Image.open(strip).convert("RGB")
if im.width != n * 1080:
    sys.exit(f"strip is {im.width}px wide, expected {n} x 1080 = {n*1080}. Screenshot at full size (maxDimension = strip width).")
os.makedirs(out, exist_ok=True)
for i in range(n):
    h = heights[i] if heights else min(1350, im.height)
    p = os.path.join(out, f"Slide {i+1}.jpg")
    im.crop((i * 1080, 0, (i + 1) * 1080, h)).save(p, quality=94, subsampling=0)
    print(p)
