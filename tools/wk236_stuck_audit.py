"""WK-236: does the CPU "stuck" metric count goats that are input-locked (Player.frozen: intro pop-in, COUNTDOWN, goal / KO
freeze, sudden-death revive lock)?

Two sources carry a stuck count, and they behave differently:

1. The per-stage counter `round_stats[].motion_health[].stuck_episodes` (InputBot._mh_stuck_episodes) - what every headless sports
   batch bar reads (wk164/164b/201b/201c/205b stats scripts). PartyMatch._bounce_go calls reset_motion_health() on GO (after the
   countdown, same frame the goats unfreeze) and _enter_stage_end snapshots it on STAGE_END entry (before the goal freeze sets
   frozen). So a sports stage's counter only spans live COMBAT. This script proves it on the raw data: the harness recorders
   (WK164Rec / WK201Rec / WK205Rec) log every rising edge of InputBot._mh_in_stuck into `stuck_starts`, sampled ONLY in
   COMBAT / SUDDEN_DEATH; if counter == COMBAT-sampled starts per stage, no locked-frame episode is in the counter.

2. The WK-93 MatchRecorder event stream (`tools/out/rec/<name>/data.json` events type "stuck"). Before WK-236 it logged rising edges
   in EVERY state, and InputBot keeps polling a frozen goat (Player._frozen_preaim) with boost + aim held while it cannot move, so
   COUNTDOWN and the STAGE_END goal freeze produced "stuck" events that the counter never sees. From WK-236 MatchRecorder logs those
   as "stuck_locked"; this script classifies old recordings by the frame's state.

usage:
  python -I tools/wk236_stuck_audit.py batch <rawdir> [arm=off] [--json out.json]
      files <arm>.<seats>.<court>.<seed>.json (the WK-164b layout). Per court: CPU-min, stuck / CPU-min as the batch stats compute it
      (counter), stuck / CPU-min excluding episodes that began while input-locked, the locked share, and (context only, not locked)
      stuck starts in the first 1 s / 3 s of live play after GO.
  python -I tools/wk236_stuck_audit.py rec <data.json> [<data.json> ...]
      MatchRecorder recordings: stuck events split by the frame state (COMBAT vs COUNTDOWN / STAGE_INTRO / STAGE_END ...), CPU-min
      on COMBAT time vs on wall time.
"""
import bisect
import collections as C
import glob
import json
import os
import sys

COURT_ORDER = ["center", "bowl", "box", "haul", "hammer", "minefield", "crusher", "scrapheap", "beach", "dome", "reef"]
LIVE = ("COMBAT", "SUDDEN_DEATH")


def _stages(d):
    rs = list(d.get("round_stats", []) or [])
    if d.get("inflight"):
        rs.append(d["inflight"])
    return rs


def audit_file(path):
    d = json.load(open(path, encoding="utf-8"))
    roster = {int(x["idx"]): x for x in d["meta"]["roster"]}
    cpu = {i for i, x in roster.items() if not x["human"]}
    r = C.Counter()
    eps_by_stage = C.Counter()
    for s in _stages(d):
        L = float(s.get("length_s", 0.0))
        si = int(s.get("stage_index", -1))
        for m in s.get("motion_health", []) or []:
            pi = int(m.get("player", -1))
            if pi in cpu:
                r["cpu_s"] += L
                n = int(m.get("stuck_episodes", 0))
                r["eps"] += n
                eps_by_stage[si] += n
    starts_by_stage = C.Counter()
    for ss in d.get("stuck_starts", []) or []:
        if int(ss.get("i", -1)) not in cpu:
            continue
        starts_by_stage[int(ss.get("stage", -1))] += 1
        r["starts"] += 1
        rc = float(ss.get("rc", 99.0))
        if rc < 1.0:
            r["live_lt1"] += 1
        if rc < 3.0:
            r["live_lt3"] += 1
        r["rc_min_x100"] = min(r.get("rc_min_x100", 10 ** 9), int(round(rc * 100)))
    # episodes the counter holds that no COMBAT-sampled edge accounts for = upper bound of locked-frame episodes
    r["locked"] = sum(max(0, eps_by_stage[k] - starts_by_stage[k]) for k in eps_by_stage)
    r["stage_mismatch"] = sum(1 for k in set(eps_by_stage) | set(starts_by_stage) if eps_by_stage[k] != starts_by_stage[k])
    return r


def batch(raw, arm, out_json=None):
    by = C.defaultdict(C.Counter)
    for f in sorted(glob.glob(os.path.join(raw, "%s.*.*.*.json" % arm))):
        parts = os.path.basename(f).split(".")
        seats, court = parts[1], parts[2]
        a = audit_file(f)
        keys = [(seats, court), (seats, "*")]
        for k in keys:
            rc_min = min(by[k].get("rc_min_x100", 10 ** 9), a.get("rc_min_x100", 10 ** 9))
            by[k].update({kk: v for kk, v in a.items() if kk != "rc_min_x100"})
            by[k]["rc_min_x100"] = rc_min
            by[k]["runs"] += 1
    rows = []
    for (seats, court), r in by.items():
        cm = r["cpu_s"] / 60.0 if r["cpu_s"] else float("nan")
        rows.append({"seats": seats, "court": court, "runs": r["runs"], "cpu_min": round(cm, 1),
                     "stuck_pm": round(r["eps"] / cm, 2), "stuck_pm_fixed": round((r["eps"] - r["locked"]) / cm, 2),
                     "eps": r["eps"], "combat_starts": r["starts"], "locked_eps": r["locked"], "stage_mismatch": r["stage_mismatch"],
                     "first_start_rc": r["rc_min_x100"] / 100.0 if r["rc_min_x100"] < 10 ** 9 else None,
                     "live_lt1_pm": round(r["live_lt1"] / cm, 2), "live_lt3_pm": round(r["live_lt3"] / cm, 2)})
    sk = {"bot": 0, "hum": 1, "lad": 2, "ds": 3}
    rows.sort(key=lambda x: (sk.get(x["seats"], 9), x["court"] == "*",
                             COURT_ORDER.index(x["court"]) if x["court"] in COURT_ORDER else 99, x["court"]))
    print("arm %s  raw %s" % (arm, raw))
    print("%-4s %-10s %4s %7s | %8s %8s %6s | %5s %6s %6s %3s | %6s %7s %7s" % (
        "seat", "court", "runs", "CPUmin", "stuck/m", "fixed/m", "delta", "eps", "starts", "locked", "mis", "1st rc", "live<1s", "live<3s"))
    for x in rows:
        print("%-4s %-10s %4d %7.1f | %8.2f %8.2f %6.2f | %5d %6d %6d %3d | %6s %7.2f %7.2f" % (
            x["seats"], x["court"], x["runs"], x["cpu_min"], x["stuck_pm"], x["stuck_pm_fixed"], x["stuck_pm"] - x["stuck_pm_fixed"],
            x["eps"], x["combat_starts"], x["locked_eps"], x["stage_mismatch"], x["first_start_rc"], x["live_lt1_pm"], x["live_lt3_pm"]))
    bot = {x["court"]: x for x in rows if x["seats"] == "bot" and x["court"] != "*"}
    if "box" in bot and len(bot) >= 8:
        import statistics as st
        for key in ("stuck_pm", "stuck_pm_fixed"):
            med = st.median(v[key] for c, v in bot.items() if c != "box")
            print("W1 (%s): BOX %.2f / other-7 median %.2f = %.2fx" % (key, bot["box"][key], med, bot["box"][key] / med))
    if out_json:
        json.dump(rows, open(out_json, "w"), indent=1)


def rec(paths):
    for p in paths:
        d = json.load(open(p, encoding="utf-8"))
        fr = sorted((int(f["f"]), str(f["st"])) for f in d["frames"])
        fs = [x[0] for x in fr]

        def state_at(f):
            i = bisect.bisect_right(fs, f) - 1
            return fr[i][1] if i >= 0 else "?"
        c = C.Counter()
        for e in d["events"]:
            if e.get("type") == "stuck":
                c[state_at(int(e["f"]))] += 1
            elif e.get("type") == "stuck_locked":
                c["stuck_locked:" + state_at(int(e["f"]))] += 1
        # COMBAT seconds from consecutive frame times; wall seconds = first to last frame
        live_s = 0.0
        for a, b in zip(d["frames"], d["frames"][1:]):
            if str(a["st"]) in LIVE:
                live_s += float(b["t"]) - float(a["t"])
        wall_s = float(d["frames"][-1]["t"]) - float(d["frames"][0]["t"])
        ncpu = len(d["frames"][0]["p"])
        cnt = sum(int(m.get("stuck_episodes", 0)) for s in d.get("round_stats", []) for m in s.get("motion_health", []) or [])
        tot = sum(v for k, v in c.items() if not k.startswith("stuck_locked"))
        live = sum(v for k, v in c.items() if k in LIVE)
        print("%s: stuck events by state %s | counter (round_stats) %d" % (os.path.basename(os.path.dirname(p)), dict(c), cnt))
        print("   all 'stuck' events / wall CPU-min %.2f (%d / %.2f)   live-only / COMBAT CPU-min %.2f (%d / %.2f)" % (
            tot / (wall_s * ncpu / 60.0), tot, wall_s * ncpu / 60.0, live / (live_s * ncpu / 60.0), live, live_s * ncpu / 60.0))


if __name__ == "__main__":
    if len(sys.argv) >= 3 and sys.argv[1] == "batch":
        arm = "off"
        oj = None
        rest = sys.argv[3:]
        if "--json" in rest:
            k = rest.index("--json")
            oj = rest[k + 1]
            rest = rest[:k] + rest[k + 2:]
        if rest:
            arm = rest[0]
        batch(sys.argv[2], arm, oj)
    elif len(sys.argv) >= 3 and sys.argv[1] == "rec":
        rec(sys.argv[2:])
    else:
        print(__doc__)
        sys.exit(2)
