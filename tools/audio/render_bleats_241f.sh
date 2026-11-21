#!/bin/bash
# WK-241f: bleats for the four new goats (MOPE / IMP / GRIT / CHIVO), normal + ghost. args: RAW_DIR OUT_DIR
# Sibling of render_bleats.sh (WK-53) with the SAME chain: cut one bleat, high-pass, 8 ms fade-in / 80 ms fade-out,
# loudness-match to -16 dBFS active RMS (bleat_active_rms.py), alimiter 0.84 (peak <= -1.5 dBFS before Vorbis), mono 44.1 kHz
# Vorbis q6; ghost = band-limit 280 Hz-2.6 kHz + 5.5 Hz vibrato + 4-tap echo tail, matched to -17. AudioManager adds the ghost +3 st.
# Differences from WK-53 (sources are ElevenLabs 48 kHz stereo WAVs, not freesound previews): explicit mono downmix
# (pan 0.5/0.5), soxr resample to 44.1 kHz, and an optional plain-resampling pitch shift (asetrate; GRIT -5 st = deeper AND
# 1.33x longer, formants move down with it). RAW_DIR = tools/out/audio_raw/bleats_241f (gitignored); see assets/sfx/LICENSES.md
# (ElevenLabs section, WK-241f rows) for prompts and takes. Needs ffmpeg (libvorbis, soxr) + python numpy/scipy.
S="$1"; O="$2"; mkdir -p "$O/tmp"; H="$(dirname "$0")"
norm() { # in target_rms_db out
  local rms=$(python -I "$H/bleat_active_rms.py" "$1")
  local g=$(python -c "print(round($2 - ($rms), 2))")
  ffmpeg -nostdin -hide_banner -loglevel error -y -i "$1" -af "volume=${g}dB,alimiter=limit=0.84:attack=1:release=40:level=disabled" -ar 44100 -ac 1 -c:a libvorbis -q:a 6 "$3"
  echo "$3 rms_in=$rms gain=$g"
}
one() { # name raw ss to semitones hp
  local n=$1 src=$2 ss=$3 to=$4 st=$5 hp=$6
  local r=$(python -c "print(round(48000*2**($st/12.0)))")
  local d=$(python -c "print(round(($to-$ss)*48000/$r,3))"); local fo=$(python -c "print(round($d-0.08,3))")
  ffmpeg -nostdin -hide_banner -loglevel error -y -ss $ss -t $(python -c "print(round($to-$ss,3))") -i "$S/$src" \
    -af "pan=mono|c0=0.5*c0+0.5*c1,asetrate=$r,aresample=44100:resampler=soxr:precision=28,highpass=f=$hp,highpass=f=$hp,afade=t=in:st=0:d=0.008,afade=t=out:st=$fo:d=0.08" \
    -ar 44100 -ac 1 -c:a pcm_s16le "$O/tmp/$n.wav"
  norm "$O/tmp/$n.wav" -16 "$O/bleat_$n.ogg"
  # ghost variant: thinner (band-limited), wobbly, echoing; +3 semitones is applied at runtime
  ffmpeg -nostdin -hide_banner -loglevel error -y -i "$O/tmp/$n.wav" \
    -af "apad=pad_dur=0.45,highpass=f=280,lowpass=f=2600,lowpass=f=2600,vibrato=f=5.5:d=0.18,aecho=0.85:0.7:65|130|210|320:0.45|0.3|0.18|0.1,afade=t=out:st=$(python -c "print(round($d+0.15,3))"):d=0.3" \
    -c:a pcm_s16le "$O/tmp/${n}_g.wav"
  norm "$O/tmp/${n}_g.wav" -17 "$O/bleat_ghost_$n.ogg"
}
#   name  raw take (generation #variant)                           ss    to    st  hp
one mope  "mope_g2_A_young_female_goat__#1-1795249895370.wav"   0.38  1.27   0  160   # flat "meh." monotone, cracks up at the end
one imp   "imp_g1_A_mischievous_cackli_#1-1795249219256.wav"    0.21  1.20   0  110   # "meh-heh" + three staccato "heh"s
one grit  "grit_g1_A_deep_gruff_old_mou_#1-1795249377526.wav"   0.68  1.29  -5   80   # gravel "BAH", resampled 5 st down
one chivo "chivo_g1_A_loud_excited_heroi_#1-1795249514569.wav"  0.23  1.24   0  160   # shouted "MAAAH!", shallow tremolo
