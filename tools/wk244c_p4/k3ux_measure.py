"""WK-244c UX U2 check on the burst PNGs themselves (the eval probe runs after each screenshot, so it brackets a frame): per frame,
the TEAM knob's colour + centre x (red / blue knob pixels in the P1 TEAM track band), the panel frame colour (left border sample) and
the bar token dress colour; flags any frame where a RED knob sits right of the track centre or a BLUE knob left of it, or where the
knob and the frame disagree. Track centre = midpoint of the two rest knob centres."""
import sys, glob, json
import numpy as np
from PIL import Image
OUT = 'D:/Projects/GottaBounce/tools/out/wk/WK-244c/k3ux'


def knob(a):
    band = a[678:716, 180:490].astype(int)
    r, g, b = band[..., 0], band[..., 1], band[..., 2]
    red = (r > 200) & (g < 120) & (b < 140)
    blue = (b > 200) & (r < 110) & (g > 110) & (g < 200)
    if red.sum() > blue.sum() and red.sum() > 80:
        return 'R', float(np.nonzero(red)[1].mean() + 180)
    if blue.sum() > 80:
        return 'B', float(np.nonzero(blue)[1].mean() + 180)
    return '?', -1


def frame_col(a):
    px = a[400:600, 72:80].reshape(-1, 3).astype(int)
    m = px.mean(0)
    return 'R' if m[0] > m[2] + 40 else ('B' if m[2] > m[0] + 40 else '?')


res = {}
for tag in sys.argv[1:]:
    fs = sorted(glob.glob('%s/%s_[0-9][0-9].png' % (OUT, tag)))
    rows = []
    for f in fs:
        a = np.asarray(Image.open(f).convert('RGB'))
        k, x = knob(a)
        rows.append([f[-6:-4], k, round(x, 1), frame_col(a)])
    res[tag] = rows
xs_r = [r[2] for t in res for r in res[t] if r[1] == 'R']
xs_b = [r[2] for t in res for r in res[t] if r[1] == 'B']
centre = (min(xs_r) + max(xs_b)) * 0.5 if xs_r and xs_b else 0
print('track centre (px)', round(centre, 1))
bad = []
for t, rows in res.items():
    for r in rows:
        wrong = (r[1] == 'R' and r[2] > centre) or (r[1] == 'B' and r[2] < centre) or (r[1] != r[3])
        print(t, r, 'BAD' if wrong else '')
        if wrong:
            bad.append((t, r))
print('BAD frames:', bad)
json.dump({'centre': centre, 'frames': res, 'bad': bad}, open(OUT + '/u2_image_check.json', 'w'), indent=0)
