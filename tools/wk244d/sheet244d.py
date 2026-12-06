"""WK-244d review sheets. usage: python sheet244d.py <base-name-without-_on/_off> [x]
-> <base>_sheet_tags_x4.png (every visible tag: OFF | ON at 1080 x4, and the ON at 960 x4 normal + grey)
-> <base>_sheet_960.png (the ON frame at 960x540 LANCZOS, normal over grey)"""
import sys, os, json
import numpy as np
from PIL import Image

OUT = 'D:/Projects/GottaBounce/tools/out/wk/WK-244d'


def grey(im):
    a = np.asarray(im.convert('RGB')).astype(float) / 255.0
    l = np.where(a <= 0.04045, a / 12.92, ((a + 0.055) / 1.055) ** 2.4)
    y = 0.2126 * l[..., 0] + 0.7152 * l[..., 1] + 0.0722 * l[..., 2]
    s = np.where(y <= 0.0031308, y * 12.92, 1.055 * y ** (1 / 2.4) - 0.055)
    g = (np.clip(s, 0, 1) * 255).astype(np.uint8)
    return Image.fromarray(np.dstack([g, g, g]))


def main(base, zoom=4):
    p = os.path.join(OUT, base)
    js = json.load(open(p + '.json'))
    on = Image.open(p + '_on.png').convert('RGB')
    off = Image.open(p + '_off.png').convert('RGB')
    on960 = on.resize((960, 540), Image.LANCZOS)
    g960 = grey(on960)
    sh = Image.new('RGB', (960, 1080))
    sh.paste(on960, (0, 0))
    sh.paste(g960, (0, 540))
    sh.save(p + '_sheet_960.png')
    tiles = []
    for r in js['on']['rows']:
        if not r['vis'] or 'mark' not in r:
            continue
        rx, ry, rw, rh = r['mark']['rim']
        box = (int(rx) - 12, int(ry) - 14, int(rx + rw) + 12, int(ry + rh) + 30)
        a = off.crop(box).resize(((box[2] - box[0]) * zoom, (box[3] - box[1]) * zoom), Image.NEAREST)
        b = on.crop(box).resize(a.size, Image.NEAREST)
        b2 = (box[0] // 2, box[1] // 2, box[2] // 2 + 1, box[3] // 2 + 1)
        c = on960.crop(b2).resize(((b2[2] - b2[0]) * zoom, (b2[3] - b2[1]) * zoom), Image.NEAREST)
        d = g960.crop(b2).resize(c.size, Image.NEAREST)
        tiles.append((a, b, c, d))
    if not tiles:
        return
    W = max(t[0].width + t[1].width for t in tiles) + 10
    W2 = max(t[2].width + t[3].width for t in tiles) + 10
    H = sum(max(t[0].height, t[2].height) + 6 for t in tiles)
    s = Image.new('RGB', (W + W2, H), (30, 30, 30))
    y = 0
    for a, b, c, d in tiles:
        s.paste(a, (0, y))
        s.paste(b, (a.width + 4, y))
        s.paste(c, (W, y))
        s.paste(d, (W + c.width + 4, y))
        y += max(a.height, c.height) + 6
    s.save(p + '_sheet_tags_x%d.png' % zoom)


if __name__ == '__main__':
    main(sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 4)
