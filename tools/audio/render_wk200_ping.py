"""WK-200 lobby "that's me" ping: a derived render of the in-repo WK-45 join chime (no new downloads, no synthesis).

Source: assets/sfx/kenney_ui_confirmation_001.ogg (Kenney Interface Sounds 1.0, CC0; already rendered by render_wk45_ui.py and
listed in assets/sfx/LICENSES.md). That file is a rising 4-note chime (~400 / 600 / 800 / 1150-1550 Hz, notes at ~0 / 57 / 125 /
188 ms). The ping is its FIRST NOTE alone (the seat's root): 0 .. NOTE_END s, raised-cosine fade-out over the last FADE s, peak
-1 dBFS, Vorbis q6 -> assets/sfx/ui_ping_note.ogg. AudioManager plays it as `ui_ping` at that seat's UI_JOIN_PITCH, so the
"that's me" blip is the first note of the chime that seat joined with: same key, one note instead of the four-note rise.

Usage: python tools/audio/render_wk200_ping.py            (render + measure)
       python tools/audio/render_wk200_ping.py --measure-only
"""
import argparse
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import render_wk45_ui as wk45  # noqa: E402  (decode / normalise / write_ogg / measure)

SRC = "kenney_ui_confirmation_001.ogg"
OUT = "ui_ping_note.ogg"
NOTE_END = 0.054   # s: the 2nd note (600 Hz) enters at ~57 ms
FADE = 0.016       # s: cosine fade-out ending at NOTE_END (no click, no 2nd-note bleed)


def render():
    x = wk45.decode(os.path.join(wk45.SFX, SRC))
    y = x[: int(NOTE_END * wk45.SR)].copy()
    n = int(FADE * wk45.SR)
    y[-n:] *= 0.5 + 0.5 * np.cos(np.linspace(0, np.pi, n))
    return wk45.normalise(y)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--measure-only", action="store_true")
    a = ap.parse_args()
    if not a.measure_only:
        wk45.write_ogg(render(), OUT)
    wk45.measure([os.path.join(wk45.SFX, f) for f in [OUT, SRC, "kenney_ui_select_002.ogg", "kenney_ui_toggle_001.ogg"]])


if __name__ == "__main__":
    main()
