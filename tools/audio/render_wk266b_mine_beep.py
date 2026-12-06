"""WK-266b: render the short mine-warning blips (assets/sfx/mine_beep.ogg + el_mine_beep.ogg) from EXISTING sources.

The Bomb.gd telegraph beep used the "countdown" key (countdown_beep.mp3, 0.45 s file, ~0.39 s to -40 dB; el_countdown.ogg
0.25 s). Played at pitch 1.4 -> 2.0 while the rate ramps 4 -> 14 Hz, one mine overlapped 3-4 copies of itself at the fast end.
These are the SAME sounds cut to their first 90 ms (fade-out 50-90 ms, raised cosine). Played at pitch p the blip lasts
0.09 / p s (64 ms at 1.4, 45 ms at 2.0), always shorter than the beep interval (250 ms at 4 Hz, 71 ms at 14 Hz), so a
mine never overlaps itself and each beep is followed by silence.

  mine_beep.ogg     <- assets/sfx/countdown_beep.mp3 (owner library, CLASSIC set). Stereo kept (the file is a wide
                       stereo square-ish tone, L/R correlation 0.40), level unchanged (no gain), Vorbis q6.
  el_mine_beep.ogg  <- the raw ElevenLabs take behind el_countdown.ogg (NEW set), the el_countdown chain from
                       assets/sfx/LICENSES.md with the length 0.25 -> 0.09 s and the tail fade 0.17+0.08 -> 0.05+0.04.

Usage: python tools/audio/render_wk266b_mine_beep.py   (needs ffmpeg on PATH; raw take in tools/out/audio_raw/sfx_b1/)
"""
import os
import subprocess
import sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SFX = os.path.join(REPO, "assets", "sfx")
RAW = os.path.join(REPO, "tools", "out", "audio_raw", "sfx_b1", "beep_g1_Single_bright_glocke_#2-1795239201797.wav")

LEN_S = 0.09
FADE_ST = 0.05
FADE_D = LEN_S - FADE_ST

JOBS = [
    (os.path.join(SFX, "countdown_beep.mp3"), os.path.join(SFX, "mine_beep.ogg"),
     "aresample=44100:resampler=soxr:precision=28,afade=t=in:st=0:d=0.002:curve=hsin,"
     f"atrim=end={LEN_S},afade=t=out:st={FADE_ST}:d={FADE_D}:curve=hsin"),
    (RAW, os.path.join(SFX, "el_mine_beep.ogg"),
     "atrim=start_sample=0,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,"
     "highpass=f=300:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,"
     f"atrim=end={LEN_S},afade=t=out:st={FADE_ST}:d={FADE_D}:curve=hsin,volume=39.57dB"),
]


def main() -> int:
    for src, dst, af in JOBS:
        if not os.path.exists(src):
            print("missing source:", src)
            return 1
        cmd = ["ffmpeg", "-y", "-v", "error", "-i", src, "-af", af, "-c:a", "libvorbis", "-q:a", "6", dst]
        subprocess.run(cmd, check=True)
        print("wrote", dst)
    return 0


if __name__ == "__main__":
    sys.exit(main())
