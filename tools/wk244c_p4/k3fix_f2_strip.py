"""WK-244c F2: cut the 120 consecutive Movie Maker frames of the scripted window out of tools/out/rec/WK-244c_F2_shimmer/raw/
(f########.png, every frame of the run) into frames/ (f000.png .. f119.png = the 120 drawn frames from t = 0, 2.0 s), drop the pre-roll, and build
strip_x5.png: 5x NEAREST crops of every 4th frame around the CANDY goat (IMP; located per frame by its RED rim ink #FF4B6A), labelled
with the frame, t, facing and pose from driver.json. Frame alignment: the driver logs Engine.get_frames_drawn() per physics tick
(physics 120 Hz under the 60 fps movie: two ticks per drawn frame) and quits on its last tick, so movie index = drawn - (last drawn - last movie index)."""
import json, os, glob, shutil, sys
import numpy as np
from PIL import Image, ImageDraw
R = 'D:/Projects/GottaBounce/tools/out/rec/WK-244c_F2_shimmer'
raw = sorted(glob.glob(R + '/raw/f*.png'))
dj = json.load(open(R + '/driver.json'))
log = dj['frames']
last_movie = int(os.path.basename(raw[-1])[1:-4])
off = log[-1][0] - last_movie
print('raw frames', len(raw), 'last movie idx', last_movie, 'driver last drawn', log[-1][0], 'offset', off, 't0 drawn', dj['t0_frame'])
# physics runs at 120 Hz under the 60 fps movie: two driver ticks per drawn frame -> keep the LAST tick of each drawn frame (the
# state that frame shows); the window = the 120 drawn frames from the first one at t >= 0
byf = {}
for r in log:
    byf[r[0]] = r
d0 = min(byf)
win = [byf[f] for f in range(d0, d0 + 120)]
assert len(win) == 120 and win[-1][0] - off <= last_movie, len(win)
os.makedirs(R + '/frames', exist_ok=True)
rows = []
for k, r in enumerate(win):
    src = '%s/raw/f%08d.png' % (R, r[0] - off)
    shutil.copyfile(src, '%s/frames/f%03d.png' % (R, k))
    rows.append([k, r[0] - off] + r)
json.dump({'offset': off, 'frames': rows, 'cols': ['k', 'movie_idx', 'drawn', 't', 'x', 'y', 'facing', 'pose', 'body_rot']}, open(R + '/frames/index.json', 'w'), indent=0)
ink = np.array([0xFF, 0x4B, 0x6A], float)
tiles = []
cx = cy = None
for k in range(0, 120, 4):
    im = Image.open('%s/frames/f%03d.png' % (R, k)).convert('RGB')
    a = np.asarray(im).astype(float)
    sub = a[150:950, 220:1700]
    m = np.abs(sub - ink).sum(-1) < 60
    ys, xs = np.nonzero(m)
    if len(xs) > 20:
        cx, cy = int(np.median(xs)) + 220, int(np.median(ys)) + 150
    c = im.crop((cx - 75, cy - 60, cx + 75, cy + 55)).resize((750, 575), Image.NEAREST)
    r = rows[k]
    ImageDraw.Draw(c).rectangle([0, 0, 520, 18], fill=(20, 16, 14))
    ImageDraw.Draw(c).text((4, 4), 'f%03d (movie %d) t %.3f  facing %s  pose %s  rot %.2f' % (k, r[1], r[3], r[6], r[7], r[8]), fill=(255, 240, 120))
    tiles.append(c)
cols = 5
sheet = Image.new('RGB', (cols * 760, ((len(tiles) + cols - 1) // cols) * 585), (0, 0, 0))
for i, t in enumerate(tiles):
    sheet.paste(t, ((i % cols) * 760, (i // cols) * 585))
sheet.save(R + '/strip_x5.png')
print('frames ->', R + '/frames', '| strip ->', R + '/strip_x5.png', sheet.size)
if '--drop-raw' in sys.argv:
    shutil.rmtree(R + '/raw')
    print('raw removed')
