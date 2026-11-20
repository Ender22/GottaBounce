"""WK-204 art Fix #1: derive a solid "sticker rim" sprite from a tintable FX sprite's alpha.
usage: python tools/fx_rim_derive.py IN OUT [--r 34] [--color FFF6EC]
OUT = IN's alpha dilated R source px (true Euclidean, antialiased 1 px edge), filled with COLOR at alpha 1, on a canvas
padded by R + 2 px on every side (symmetric, so a centred Sprite2D at the same scale lines up with IN pixel for pixel).
Used for assets/fx/word_burst_rim.png (the cream rim behind the super-aim "!" bubble; NOT used by the BAAA! words).
"""
import argparse
import numpy as np
from PIL import Image
from scipy import ndimage

ap = argparse.ArgumentParser()
ap.add_argument("inp")
ap.add_argument("out")
ap.add_argument("--r", type=float, default=34)
ap.add_argument("--color", default="FFF6EC")
args = ap.parse_args()

src = Image.open(args.inp).convert("RGBA")
pad = int(np.ceil(args.r)) + 2
A = np.asarray(src)[..., 3].astype(np.float32) / 255.0
A = np.pad(A, pad, constant_values=0.0)
body = A >= 0.5
D = ndimage.distance_transform_edt(~body)   # 0 inside, px distance outside
alpha = np.clip(args.r + 0.5 - D, 0.0, 1.0)
c = tuple(int(args.color[i:i + 2], 16) for i in (0, 2, 4))
out = np.zeros(A.shape + (4,), dtype=np.uint8)
out[..., 0], out[..., 1], out[..., 2] = c
out[..., 3] = np.round(alpha * 255).astype(np.uint8)
Image.fromarray(out, "RGBA").save(args.out)
print(f"{args.out}: {out.shape[1]}x{out.shape[0]} (src {src.size[0]}x{src.size[1]}, pad {pad}), rim {args.r} px #{args.color}")
