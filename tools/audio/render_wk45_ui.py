"""WK-45 distinct UI sounds (CC-9.1): render the UI set into assets/sfx from two Kenney CC0 packs, then measure it.

Sources (both Creative Commons Zero 1.0, downloaded 2026-11-20 from the official pack pages; see assets/sfx/LICENSES.md):
  Interface Sounds (1.0)  https://kenney.nl/assets/interface-sounds   -> pass its `Audio/` folder as --ui
  Music Jingles           https://kenney.nl/assets/music-jingles      -> pass its `Audio/` folder as --jingles
  + the in-repo Kenney Impact Sounds file kenney_impactPunch_medium_001.ogg (already listed in LICENSES.md) for the stamp body.
The packs are NOT committed (zip downloads); only the rendered files are. No synthesis: every sample comes from those files.

Processing (identical for every file, deterministic): decode mono 44.1 kHz -> cut leading samples under -45 dBFS (1 ms kept,
2 ms raised-cosine fade-in when anything was cut) and trailing samples under -60 dBFS (8 ms fade-out) -> peak-normalise to
-1.0 dBFS -> Vorbis q6. The Kenney oggs decode up to +3.6 dBFS (drop / error / pluck / steel), hence the re-normalise.

  role (AudioManager key)   output file                        source
  ui_move                   kenney_ui_select_002.ogg           select_002     soft woody "tock" (~600 Hz, 40 ms)
  ui_confirm                kenney_ui_drop_002.ogg             drop_002       water-drop "pop" (775 -> 1030 Hz glide, 90 ms)
  ui_back                   kenney_ui_back_002.ogg             back_002       low "boop" (215 Hz body, 60 ms)
  ui_deny                   kenney_ui_error_007.ogg            error_007      noisy 86 Hz "bzzt" buzz (180 ms)
  ui_join                   kenney_ui_confirmation_001.ogg     confirmation_001 rising 4-note chime (390 -> 1550 Hz, 0.27 s)
  ui_hold_tick              kenney_ui_pluck_001.ogg            pluck_001      short tonal pluck (1.34 kHz, 70 ms) - pitched per tick
  ui_value                  kenney_ui_toggle_001.ogg           toggle_001     toggle click (1.4 kHz, 90 ms) - steppers / toggles
  ui_card_flip (open)       kenney_ui_open_002.ogg             open_002       noise swoosh rising (0.3 s) - RULES flip over
  ui_card_flip (close)      kenney_ui_close_002.ogg            close_002      noise swoosh falling (0.3 s) - flip back
  ui_pause                  kenney_ui_maximize_009.ogg         maximize_009   tonal glide up (1.08 -> 1.8 kHz, 0.2 s)
  ui_resume                 kenney_ui_minimize_009.ogg         minimize_009   tonal glide down (mirror)
  ui_all_ready              kenney_jingles_STEEL09.ogg         jingles_STEEL09 rising steel-drum sting (0.56 s)
  ui_ready                  ui_ready_stamp.ogg                 DERIVED: kenney_impactPunch_medium_001 x1.12 (onset-aligned, 0.22 s,
                                                               cosine fade 0.14-0.22 s) + toggle_001 click at -8 dB on the onset
                                                               = a rubber-stamp "ka-THUNK"; AudioManager layers the goat's bleat

Measure (always runs): sample peak, active RMS, and BS.1770 K-weighted loudness maxima (50 ms "blip" window and 400 ms
momentary) of every rendered file AND of the placeholders it replaces (btnClick_Start = old ui_click, pickup_bubble = old join,
game_start = old all-ready "go"). AudioManager.UI_SFX's volume_db is set from these numbers (see that table).

Usage: python tools/audio/render_wk45_ui.py --ui <Interface Sounds/Audio> --jingles <Music Jingles/Audio>
       python tools/audio/render_wk45_ui.py --measure-only
"""
import argparse
import glob
import os
import subprocess
import tempfile
import wave

import numpy as np
from scipy.signal import lfilter

SR = 44100
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SFX = os.path.join(ROOT, "assets", "sfx")
PEAK_DBFS = -1.0

UI_FILES = ["select_002", "drop_002", "back_002", "error_007", "confirmation_001", "pluck_001", "toggle_001",
            "open_002", "close_002", "maximize_009", "minimize_009"]
JINGLES = ["jingles_STEEL09"]


def decode(path, sr=SR):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-f", "f32le", "-ac", "1", "-ar", str(sr), "-"],
                         capture_output=True, check=True).stdout
    return np.frombuffer(raw, dtype=np.float32).astype(np.float64)


def db(v):
    return 20.0 * np.log10(max(v, 1e-12))


def trim(x):
    a = np.abs(x)
    on = np.where(a > 10 ** (-45 / 20))[0]
    off = np.where(a > 10 ** (-60 / 20))[0]
    start = max(0, int(on[0]) - int(0.001 * SR)) if len(on) else 0
    end = int(off[-1]) + 1 if len(off) else len(x)
    y = x[start:end].copy()
    if start > 0:
        n = int(0.002 * SR)
        y[:n] *= 0.5 - 0.5 * np.cos(np.linspace(0, np.pi, n))
    n = min(int(0.008 * SR), len(y))
    y[-n:] *= 0.5 + 0.5 * np.cos(np.linspace(0, np.pi, n))
    return y


def normalise(x):
    return x * (10 ** (PEAK_DBFS / 20) / max(np.max(np.abs(x)), 1e-9))


def write_ogg(x, name):
    path = os.path.join(SFX, name)
    with tempfile.TemporaryDirectory() as td:
        wav = os.path.join(td, "t.wav")
        pcm = np.clip(x * 32767.0, -32768, 32767).astype(np.int16)
        with wave.open(wav, "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(SR)
            w.writeframes(pcm.tobytes())
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", wav, "-c:a", "libvorbis", "-q:a", "6", path], check=True)
    return path


def resample_pitch(x, ratio):
    """Plain resampling pitch shift (x ratio up = shorter + higher), like AudioStreamPlayer.pitch_scale."""
    n = int(len(x) / ratio)
    return np.interp(np.arange(n) * ratio, np.arange(len(x)), x)


def stamp(ui_dir):
    body = decode(os.path.join(SFX, "kenney_impactPunch_medium_001.ogg"))
    on = int(np.where(np.abs(body) > np.max(np.abs(body)) * 0.05)[0][0])
    body = resample_pitch(body[max(0, on - int(0.001 * SR)):], 1.12)[: int(0.22 * SR)]
    t = np.arange(len(body)) / SR
    fade = np.where(t < 0.14, 1.0, 0.5 + 0.5 * np.cos(np.pi * np.clip((t - 0.14) / 0.08, 0, 1)))
    body *= fade
    click = trim(decode(os.path.join(ui_dir, "toggle_001.ogg")))
    click = click / max(np.max(np.abs(click)), 1e-9) * np.max(np.abs(body)) * 10 ** (-8 / 20)
    out = body.copy()
    m = min(len(click), len(out))
    out[:m] += click[:m]
    return normalise(out)


# ---- BS.1770 K-weighting (48 kHz coefficients; measurement decodes at 48 kHz) ----
KB1 = [1.53512485958697, -2.69169618940638, 1.19839281085285]
KA1 = [1.0, -1.69065929318241, 0.73248077421585]
KB2 = [1.0, -2.0, 1.0]
KA2 = [1.0, -1.99004745483398, 0.99007225036621]


def k_loud_max(x48, win_s):
    y = lfilter(KB2, KA2, lfilter(KB1, KA1, x48))
    w = int(win_s * 48000)
    if len(y) < w:
        y = np.pad(y, (0, w - len(y)))
    ms = np.convolve(y * y, np.ones(w) / w, "valid")
    return -0.691 + 10 * np.log10(max(float(np.max(ms)), 1e-12))


def active_rms_db(x):
    n = int(0.010 * SR)
    blocks = [x[i:i + n] for i in range(0, max(len(x) - n, 1), n)]
    rms = np.array([np.sqrt(np.mean(b * b)) for b in blocks])
    keep = rms[rms > np.max(np.abs(x)) * 10 ** (-40 / 20)]
    return db(float(np.sqrt(np.mean(keep * keep)))) if len(keep) else -120.0


def measure(paths):
    print("%-34s %6s %6s %7s %7s %7s" % ("file", "dur s", "peak", "actRMS", "LKblip", "LKmom"))
    for p in paths:
        x = decode(p)
        x48 = decode(p, 48000)
        print("%-34s %6.3f %6.1f %7.1f %7.1f %7.1f" % (os.path.basename(p), len(x) / SR, db(float(np.max(np.abs(x)))),
              active_rms_db(x), k_loud_max(x48, 0.05), k_loud_max(x48, 0.4)))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--ui", help="Kenney Interface Sounds Audio/ folder")
    ap.add_argument("--jingles", help="Kenney Music Jingles Audio/ folder (searched recursively)")
    ap.add_argument("--measure-only", action="store_true")
    a = ap.parse_args()
    if not a.measure_only:
        for name in UI_FILES:
            write_ogg(normalise(trim(decode(os.path.join(a.ui, name + ".ogg")))), "kenney_ui_%s.ogg" % name)
        for name in JINGLES:
            src = glob.glob(os.path.join(a.jingles, "**", name + ".ogg"), recursive=True)[0]
            write_ogg(normalise(trim(decode(src))), "kenney_%s.ogg" % name)
        write_ogg(stamp(a.ui), "ui_ready_stamp.ogg")
    new = ["kenney_ui_%s.ogg" % n for n in UI_FILES] + ["kenney_%s.ogg" % n for n in JINGLES] + ["ui_ready_stamp.ogg"]
    old = ["btnClick_Start.mp3", "pickup_bubble.mp3", "game_start.mp3", "explosion_boss.mp3", "bleat_billy.ogg"]
    print("== rendered WK-45 UI files")
    measure([os.path.join(SFX, n) for n in new])
    print("== placeholders they replace / reference")
    measure([os.path.join(SFX, n) for n in old])


if __name__ == "__main__":
    main()
