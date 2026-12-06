"""WK-244c F3: COBALT / CANDY pack colour at dmg0 / 1 / 2 (IMP + BUTCH on BLUE, k2 frames; IMP + BUTCH on RED, k1 frames), measured
the same way on the pre-fix p2_dmg frames and the post-fix k3fix/F3_dmg frames. Pack px = the goat crop with sat >= 0.35 and hue 212-300 deg (COBALT; the BLUE rim #3FA9FF is hue 207) or the crimson band hue 330-20 deg (CANDY). Median RGB -> hex, hue,
CIELAB L*."""
import sys, colorsys, glob, os
import numpy as np
from PIL import Image
W = 'D:/Projects/GottaBounce/tools/out/wk/WK-244c'


def lab_l(rgb):
    c = np.array(rgb) / 255.0
    c = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    y = 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]
    return 116 * (y ** (1 / 3) if y > 0.008856 else 7.787 * y + 16 / 116) - 16


def meas(path, x, y, blue):
    im = np.asarray(Image.open(path).convert('RGB')).astype(float)
    c = im[y - 45:y + 35, x - 75:x + 75]   # the whole goat (staged facings vary): IMP's body is red, so only its pack is blue
    r, g, b = c[..., 0] / 255, c[..., 1] / 255, c[..., 2] / 255
    hsv = np.vectorize(colorsys.rgb_to_hsv)(r, g, b)
    h, s, v = hsv[0] * 360, hsv[1], hsv[2]
    sel = (s >= 0.35) & (((h >= 212) & (h <= 300)) if blue else ((h >= 330) | (h <= 20))) & (v >= 0.2)
    if sel.sum() < 10:
        return None
    med = np.median(c[sel], axis=0)
    hh = colorsys.rgb_to_hsv(*(med / 255))[0] * 360
    return '#%02X%02X%02X' % tuple(int(round(t)) for t in med), round(hh), round(lab_l(med), 1), int(sel.sum())


rows = []
for label, d, tagb, tagr in (('before (p2_dmg, mix 0.45)', W + '/p2_dmg', 'k2_PUFFR_CHIVOR_IMPB_BUTCHB_idle_r', 'k1_IMPR_BUTCHR_POGOB_BILLYB_idle_r'),
                             ('after (k3fix/F3_dmg, BLUE 0.20)', W + '/k3fix/F3_dmg', 'k2_PUFFR_CHIVOR_IMPB_BUTCHB_idle_r', 'k1_IMPR_BUTCHR_POGOB_BILLYB_idle_r'),
                             ('after NIGHT (MINEFIELD 0.68)', W + '/k3fix/F3_dmg_night', 'k2_PUFFR_CHIVOR_IMPB_BUTCHB_idle_r', 'k1_IMPR_BUTCHR_POGOB_BILLYB_idle_r')):
    for dmg in (0, 1, 2):
        fb = '%s/%s_dmg%d.png' % (d, tagb, dmg)
        fr = '%s/%s_dmg%d.png' % (d, tagr, dmg)
        if not os.path.exists(fb):
            continue
        rows.append('%-34s dmg%d  COBALT IMP %s  BUTCH %s | CANDY IMP %s  BUTCH %s' % (
            label, dmg, meas(fb, 1059, 503, True), meas(fb, 1258, 503, True), meas(fr, 662, 503, False), meas(fr, 861, 503, False)))
print('\n'.join(rows))
open(W + '/k3fix/F3_dmg/measure.txt', 'w').write('\n'.join(rows) + '\n')
