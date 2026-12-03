#!/usr/bin/env python3
"""Make a photo upload-ready: RGB JPEG, longest side at most MAX px.
Usage: prep_photo.py <in> <out.jpg> [max px, default 2000]"""
import sys
from PIL import Image, ImageOps

if len(sys.argv) < 3:
    sys.exit(__doc__)
src, dst = sys.argv[1], sys.argv[2]
cap = int(sys.argv[3]) if len(sys.argv) > 3 else 2000
im = ImageOps.exif_transpose(Image.open(src)).convert("RGB")
im.thumbnail((cap, cap), Image.LANCZOS)
im.save(dst, "JPEG", quality=92)
print(f"{dst} {im.width}x{im.height}")
