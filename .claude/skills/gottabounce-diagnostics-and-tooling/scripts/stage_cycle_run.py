"""WK-101 180 s stage-cycle recorder run: install stage_cycle_recorder.gd into the running game (port 9101), force a fixed
15+ stage sequence, drive stage ends, record every frame for 180 s, dump JSON.
Usage (game on Arena.tscn, 1920x1080, screen awake): python .claude/skills/gottabounce-diagnostics-and-tooling/scripts/stage_cycle_run.py <out.json> [seconds] [kill_after]
"""
import json, subprocess, sys, time

PORT = "9101"
GB = ["python", "D:/Projects/GottaBounce/tools/gbplay.py", "--port", PORT]
REC = "D:/Projects/GottaBounce/.claude/skills/gottabounce-diagnostics-and-tooling/scripts/stage_cycle_recorder.gd"
SEQ = ["islands_void", "singularity", "grassy_expanse", "twin_moons", "drop_chamber", "the_spine",
       "twin_chasms", "the_cliff", "atoll", "spires", "bumper_gauntlet", "the_ascent", "wrecking_yard",
       "singularity", "twin_moons", "atoll", "singularity", "grassy_expanse", "twin_moons"]


def ev(code):
    r = subprocess.run(GB + ["eval", code], capture_output=True, text=True)
    return r.stdout.strip()


def main():
    out = sys.argv[1]
    secs = float(sys.argv[2]) if len(sys.argv) > 2 else 180.0
    kill_after = float(sys.argv[3]) if len(sys.argv) > 3 else 4.0
    # wait for the first COMBAT (boot + first stage intro are not part of the window)
    for _ in range(120):
        s = ev("return get_tree().current_scene.get(\"state\")")
        if "COMBAT" in s:
            break
        time.sleep(0.5)
    paths = json.dumps(["res://levels/%s.json" % n for n in SEQ])
    code = (
        'var s = GDScript.new(); s.source_code = FileAccess.get_file_as_string("%s"); s.reload()\n'
        'var n = Node.new(); n.set_script(s); n.name = "WK101Rec"; get_tree().root.add_child(n)\n'
        'n.set_sequence(%s)\n'
        'n.kill_after = %f; n.drive = true; n.start()\n'
        'return "installed"' % (REC, paths, kill_after)
    )
    print(ev(code))
    t0 = time.time()
    while time.time() - t0 < secs:
        time.sleep(10)
        print(int(time.time() - t0), ev("var cs = get_tree().current_scene; return [cs.state, cs.stage_index, cs.level_name]"))
    print(ev('var n = get_tree().root.get_node("WK101Rec"); n.stop(); n.drive = false; return n.dump("%s")' % out))


if __name__ == "__main__":
    main()
