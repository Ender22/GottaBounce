#!/bin/bash
# WK-241h goat framing captures. Measures where each goat's drawn ball sits vs its hitbox (rendered, not texture math).
#
#   powershell -File tools/run_game.ps1 res://scenes/Arena.tscn -Port <P> -Resolution 1920x1080 -Position 0,0
#   bash tools/framing/shoot.sh <P> <outdir> [--old] <art...>        e.g.  bash tools/framing/shoot.sh 9102 tools/out/wk/x pink aqua
#   python tools/framing/measure.py <outdir> <art>_idle_wall_fR ...   (front/back/top/bottom profiles, world px, facing frame)
#   powershell -File tools/stop_game.ps1 -Port <P>
#
# Per art and facing (fR / fL) it saves: idle/charge/squash at the wall (overlay still + goat-on/goat-off pair for the
# silhouette diff) and idle/squash on the floor. Zoom 6 (1 world px = 6 screen px at 1920x1080).
# Reading a goat (what PlayerIdentity.SKIN_FRAMING holds): from the profiles + the overlay still, pick
#   F  = front edge of the BALL at its widest row (skip nubs/ears/beards that stick out of the ball),
#   Bo = belly bottom between the feet, T = ball top (between horns; read on the still where horns cover it).
# Round-ball assumption (the back of every ball is hidden by the strap/arm): h = (Bo - T) / 2, ball centre offset
#   dx = F - h, dy = (Bo + T) / 2  (world px vs the hitbox, + = forward / down), and in texture fractions
#   ball_center = framing_used + (dx / (W * s), dy / (H * s)),  s = 2.2 * 44 / (W * ball_frac)  (W, H = idle texture px).
# Capture with --old (pre-WK-241h framing) or with the art's current row; framing_used must match.
set -e
P="$1"; OUT="$2"; shift 2
OLD=false
if [ "$1" = "--old" ]; then OLD=true; shift; fi
cd "$(dirname "$0")/../.."
mkdir -p "$OUT"
PROBE="$(pwd -W 2>/dev/null || pwd)/tools/framing/probe.gd"   # Godot needs a Windows path (Git Bash pwd -W)
G="python tools/gbplay.py --port $P"
$G eval "get_tree().paused = true
var sc = get_tree().current_scene
if sc.has_node('WK241hProbe'):
	var o = sc.get_node('WK241hProbe')
	o.name = 'old_probe'
	o.queue_free()
sc._load_stage('res://levels/the_ascent.json')
await get_tree().process_frame
await get_tree().process_frame
var s = GDScript.new()
s.source_code = FileAccess.get_file_as_string('$PROBE')
if s.reload() != OK:
	return 'probe compile error'
var m = Node2D.new()
m.set_script(s)
m.name = 'WK241hProbe'
sc.add_child(m)
m.force_old = $OLD
return m.setup(6.0)"
# WK-241i: GB_FRAMING_R="pink=40.48 blue=47.52" frames those arts against that collider radius (44 x size_scale); else the player's own.
for sk in "$@"; do
  RO=-1.0
  for kv in $GB_FRAMING_R; do [ "${kv%%=*}" = "$sk" ] && RO="${kv#*=}"; done
  $G eval "return get_tree().current_scene.get_node('WK241hProbe').set_skin('$sk', '', $RO)" > /dev/null
  for pose in idle charge squash; do
    for f in 1 -1; do
      for where in wall floor; do
        if [ "$pose" = charge ] && [ "$where" = floor ]; then continue; fi
        tag="${sk}_${pose}_${where}_f$( [ $f = 1 ] && echo R || echo L )"
        $G eval "var n = get_tree().current_scene.get_node('WK241hProbe')
if n.pose('$where', $f, '$pose') != 'ok':
	return 'pose failed'
n.overlay(true)
n.goat_visible(true)
await get_tree().process_frame
await get_tree().process_frame
return n.info()" > "$OUT/$tag.json"
        $G screenshot "$OUT/$tag.png" > /dev/null
        if [ "$where" = wall ]; then
          $G eval "var n = get_tree().current_scene.get_node('WK241hProbe')
n.overlay(false)
await get_tree().process_frame
await get_tree().process_frame
return 1" > /dev/null
          $G screenshot "$OUT/${tag}_on.png" > /dev/null
          $G eval "var n = get_tree().current_scene.get_node('WK241hProbe')
n.goat_visible(false)
await get_tree().process_frame
await get_tree().process_frame
return 1" > /dev/null
          $G screenshot "$OUT/${tag}_off.png" > /dev/null
        fi
      done
    done
  done
done
echo "done: $OUT"
