#!/usr/bin/env python3
"""safe_area_audit - WK-216 / CC-8.6 TV safe-margin audit of the RUNNING game (rendered, via the gbplay server).

Walks every visible, non-transparent readable Control in the live tree (Label / RichTextLabel / Button with text,
PadGlyph, PlayerCard, the WK-37 ghost puff ring (its drawn circle), small TextureRects; the ghost "SHH" stamp is a Label)
plus the WK-36 off-screen bubbles, measures each one's on-screen rect
(Labels: the text ink, not the box), and flags anything that reaches into the outer `--frac` (default
Tuning.tv_safe_hud = 4 %) of the screen. Saves the screenshot, a copy with the safe box + flagged rects drawn
(<name>_guide.png), and prints a table of offenders with their px intrusion (design px, 1920x1080 space).

Usage:
  python tools/safe_area_audit.py --port 9102 tools/out/wk/WK-216_brawl4p
  python tools/safe_area_audit.py --port 9102 tools/out/wk/WK-216_x --frac 0.04 --all   # list every element

Decorative art may bleed (CC-8.6): TextureRects (busts, rays) are listed as kind "Tex" so a reviewer can judge them;
they are not automatically failures. Exit code 0 always (it is a measuring tool, not a gate).
"""
import argparse
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gbplay  # noqa: E402

AUDIT_GD = r"""
var tree: SceneTree = Engine.get_main_loop()
var vp: Vector2 = tree.root.get_visible_rect().size
var frac: float = __FRAC__
if frac <= 0.0:
	frac = float(Tuning.tv_safe_hud)
var m: Vector2 = vp * frac
var out: Array = []
var stack: Array = [tree.root]
while stack.size() > 0:
	var n: Node = stack.pop_back()
	for ch in n.get_children():
		stack.append(ch)
	if n.get_script() != null and str(n.get_script().resource_path).get_file() == "EdgeIndicators.gd" and n.has_method("debug_state"):
		for b in n.debug_state():
			var bc: Array = b["centre"]
			var br: float = float(b["radius"])
			out.append(["Bubble", "bubble P%d" % int(b["player"]), "", bc[0] - br, bc[1] - br, bc[0] + br, bc[1] + br])
		continue
	var c := n as Control
	if c == null or not c.is_visible_in_tree():
		continue
	var kind := ""
	var txt := ""
	var sf: String = str(c.get_script().resource_path).get_file() if c.get_script() != null else ""
	if c is Label:
		kind = "Label"
		txt = (c as Label).text
	elif c is RichTextLabel:
		kind = "Rich"
		txt = (c as RichTextLabel).get_parsed_text()
	elif c is Button:
		kind = "Button"
		txt = (c as Button).text
	elif sf == "GhostRing.gd":
		kind = "GhostRing"
	elif sf in ["PadGlyph.gd", "PlayerCard.gd", "PlayerPip.gd", "KOCreditChip.gd", "LegendChip.gd", "CountdownRing.gd", "FuelIcon.gd", "DrainRing.gd"]:
		kind = sf.get_basename()
	elif c is TextureRect and (c as TextureRect).texture != null and c.size.x <= 400.0 and c.size.y <= 400.0:
		kind = "Tex"
	else:
		continue
	if kind in ["Label", "Rich", "Button"] and txt.strip_edges() == "" and not (c is Button and (c as Button).icon != null):
		continue
	var a: float = c.self_modulate.a
	var p: Node = c
	var hidden_layer := false
	while p != null:
		if p is CanvasItem:
			a *= (p as CanvasItem).modulate.a
		elif p is CanvasLayer and not (p as CanvasLayer).visible:
			hidden_layer = true
		p = p.get_parent()
	if a < 0.05 or hidden_layer:
		continue
	var r := Rect2(Vector2.ZERO, c.size)
	if kind == "GhostRing":
		var gr: float = maxf(c.size.x, c.size.y) * 0.5 + 6.0 + 4.0
		r = Rect2(c.size * 0.5 - Vector2(gr, gr), Vector2(gr, gr) * 2.0)
	if c is Label:
		var lb := c as Label
		var f: Font = lb.get_theme_font("font")
		var fs: int = lb.get_theme_font_size("font_size")
		var shown: String = lb.text.to_upper() if lb.uppercase else lb.text
		var wrap_w: float = c.size.x if lb.autowrap_mode != TextServer.AUTOWRAP_OFF else -1.0
		var ts: Vector2 = f.get_multiline_string_size(shown, HORIZONTAL_ALIGNMENT_LEFT, wrap_w, fs)
		var w: float = minf(ts.x, c.size.x)
		var h: float = minf(ts.y, c.size.y)
		var x0 := 0.0
		if lb.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER:
			x0 = (c.size.x - w) * 0.5
		elif lb.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT:
			x0 = c.size.x - w
		var y0 := 0.0
		if lb.vertical_alignment == VERTICAL_ALIGNMENT_CENTER:
			y0 = (c.size.y - h) * 0.5
		elif lb.vertical_alignment == VERTICAL_ALIGNMENT_BOTTOM:
			y0 = c.size.y - h
		r = Rect2(Vector2(x0, y0), Vector2(w, h))
	var g: Rect2 = c.get_global_transform_with_canvas() * r
	if not g.intersects(Rect2(Vector2.ZERO, vp)):
		continue
	var path := str(c.get_path())
	var parts := path.split("/")
	var short := "/".join(parts.slice(maxi(parts.size() - 3, 0)))
	out.append([kind, short, txt.replace("\n", " ").left(28), g.position.x, g.position.y, g.end.x, g.end.y])
return {"vp": [vp.x, vp.y], "m": [m.x, m.y], "frac": frac, "items": out}
"""


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("name", help="output path stem, e.g. tools/out/wk/WK-216_brawl4p (.png / _guide.png added)")
    ap.add_argument("--port", type=int, default=gbplay.PORT)
    ap.add_argument("--frac", type=float, default=0.0, help="safe share per side (default: live Tuning.tv_safe_hud)")
    ap.add_argument("--all", action="store_true", help="print every measured element, not only offenders")
    ap.add_argument("--no-shot", action="store_true", help="measure only (no screenshot / guide image)")
    a = ap.parse_args()

    c = gbplay.GameClient(port=a.port)
    try:
        shot = a.name + ".png"
        if not a.no_shot:
            res = c.screenshot(shot)
            if not res.get("success"):
                print("screenshot failed:", res)
                return
        resp = c.send("eval", {"code": AUDIT_GD.replace("__FRAC__", repr(float(a.frac)))})
    finally:
        c.close()
    if "result" not in resp or not isinstance(resp["result"], dict):
        print("audit eval failed:", json.dumps(resp)[:2000])
        return
    r = resp["result"]
    vw, vh = r["vp"]
    mx, my = r["m"]
    rows = []
    for kind, path, txt, x0, y0, x1, y1 in r["items"]:
        d = {"L": x0 - mx, "T": y0 - my, "R": (vw - mx) - x1, "B": (vh - my) - y1}
        worst = min(d.values())
        rows.append((worst, kind, path, txt, (x0, y0, x1, y1), d))
    rows.sort(key=lambda t: t[0])
    bad = [t for t in rows if t[0] < -0.5]
    print(f"safe box: {r['frac'] * 100:.1f} % -> x {mx:.0f}..{vw - mx:.0f}, y {my:.0f}..{vh - my:.0f} "
          f"(viewport {vw:.0f}x{vh:.0f}); {len(rows)} readable elements, {len(bad)} outside")
    for worst, kind, path, txt, rect, d in (rows if a.all else bad):
        sides = ", ".join(f"{k} {v:+.0f}" for k, v in d.items() if v < -0.5) or "inside"
        print(f"  {kind:14s} {path[-58:]:58s} '{txt}'  rect ({rect[0]:.0f},{rect[1]:.0f})-({rect[2]:.0f},{rect[3]:.0f})  {sides}")

    if a.no_shot:
        return
    try:
        from PIL import Image, ImageDraw
    except ImportError:
        print("PIL missing: no guide image")
        return
    im = Image.open(shot).convert("RGB")
    sx, sy = im.width / vw, im.height / vh
    dr = ImageDraw.Draw(im, "RGBA")
    # the unsafe band, tinted, and the safe box line
    band = (255, 40, 200, 46)
    dr.rectangle([0, 0, im.width, my * sy], fill=band)
    dr.rectangle([0, (vh - my) * sy, im.width, im.height], fill=band)
    dr.rectangle([0, my * sy, mx * sx, (vh - my) * sy], fill=band)
    dr.rectangle([(vw - mx) * sx, my * sy, im.width, (vh - my) * sy], fill=band)
    dr.rectangle([mx * sx, my * sy, (vw - mx) * sx, (vh - my) * sy], outline=(255, 40, 200, 255), width=2)
    for worst, kind, path, txt, (x0, y0, x1, y1), d in rows:
        col = (255, 30, 30, 255) if worst < -0.5 else (40, 220, 90, 150)
        dr.rectangle([x0 * sx, y0 * sy, x1 * sx, y1 * sy], outline=col, width=3 if worst < -0.5 else 1)
    guide = a.name + "_guide.png"
    im.save(guide)
    print("saved", shot, "and", guide)


if __name__ == "__main__":
    main()
