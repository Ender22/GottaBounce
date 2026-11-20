"""WK-48 dry-tank jetpack SPUTTER, derived ONLY from owner-library audio already in assets/sfx/ (no downloads, no synthesis).

  jet_sputter.ogg   "pt-pt-pfff": three short chopped bursts of coke_blast.mp3 (the live jetpack thrust loop, owner library), so
                    it reads as THIS jetpack choking, not a new object. Bursts start at 0 / 68 / 150 ms, last 34 / 28 / 85 ms,
                    at 0 / -4 / -2 dB; each gets a 2 ms attack and an exponential decay (tau = length / 2.5) so it coughs
                    rather than buzzes. Pitched down x0.85 (resample) for a tired engine. Band-limited 260 Hz - 1.1 kHz
                    (2nd-order Butterworth both sides) so it keeps OUT of the WK-183 / WK-175c refuel ding's 1-2 kHz core
                    and the WK-175c wall tok's < 250 Hz knock: the cues it shares a moment with stay unmasked.
                    Peak -1 dBFS, mono 44.1 kHz, 0.26 s.

Usage: python tools/audio/render_wk48_sputter.py      (writes assets/sfx/jet_sputter.ogg; deterministic)
"""
import os
import subprocess
import tempfile
import wave

import numpy as np
from scipy.signal import butter, sosfilt

SR = 44100
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SFX = os.path.join(ROOT, "assets", "sfx")

BURSTS = [   # (onset s, length s, gain dB, source offset s into the thrust loop)
    (0.000, 0.034, 0.0, 0.40),
    (0.068, 0.028, -4.0, 1.25),
    (0.150, 0.085, -2.0, 2.10),
]
PITCH = 0.85
BAND = (260.0, 1100.0)
TOTAL_S = 0.26


def decode(path):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-f", "s16le", "-ac", "1", "-ar", str(SR), "-"],
                         capture_output=True, check=True).stdout
    return np.frombuffer(raw, dtype=np.int16).astype(np.float64) / 32768.0


def speed(x, ratio):
    n = int(len(x) / ratio)
    return np.interp(np.arange(n) * ratio, np.arange(len(x)), x)


def band(x, lo, hi):
    y = sosfilt(butter(2, lo, btype="high", fs=SR, output="sos"), x)
    return sosfilt(butter(2, hi, btype="low", fs=SR, output="sos"), y)


def burst(src, off_s, length_s):
    a = int(off_s * SR)
    n = int(length_s * SR)
    seg = src[a:a + n].copy()
    t = np.arange(len(seg)) / SR
    att = np.clip(t / 0.002, 0.0, 1.0)
    dec = np.exp(-t / (length_s / 2.5))
    return seg * att * dec


def norm(x, peak_db=-1.0):
    p = np.max(np.abs(x))
    return x * (10.0 ** (peak_db / 20.0) / p) if p > 0 else x


def write_ogg(x, name):
    path = os.path.join(SFX, name)
    with tempfile.TemporaryDirectory() as td:
        wav = os.path.join(td, "t.wav")
        with wave.open(wav, "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(SR)
            w.writeframes((np.clip(x, -1.0, 1.0) * 32767.0).astype(np.int16).tobytes())
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", wav, "-c:a", "libvorbis", "-q:a", "6", path], check=True)
    print("wrote", path, "%.3f s" % (len(x) / SR))


def main():
    thrust = speed(decode(os.path.join(SFX, "coke_blast.mp3")), PITCH)
    out = np.zeros(int(TOTAL_S * SR))
    for onset, length, gain_db, off in BURSTS:
        b = burst(thrust, off, length) * (10.0 ** (gain_db / 20.0))
        i = int(onset * SR)
        n = min(len(b), len(out) - i)
        out[i:i + n] += b[:n]
    out = band(out, *BAND)
    tail = int(0.02 * SR)   # 20 ms cosine tail so the filter ring never clicks off
    out[-tail:] *= 0.5 * (1.0 + np.cos(np.linspace(0.0, np.pi, tail)))
    write_ogg(norm(out), "jet_sputter.ogg")


if __name__ == "__main__":
    main()
