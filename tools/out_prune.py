"""Disk-budget guard + pruner for the gitignored tools/out tree (2026-12-08: tools/out had grown to 52.8 GB).

What bloats tools/out (and what this prunes):
  --snapshots  full project copies an A/B harness left behind: any folder under tools/out that holds a
               project.godot (e.g. tools/out/wk/WK-256_data/buildA/proj/, each with its own .godot import
               cache) plus any stray .godot/ folder. Rebuildable from the commit in the BUILD.txt next to it.
  --frames     raw Movie Maker frames under tools/out/rec/: <base>NNNNNNNN.jpg|png (8-digit counter) and
               movie.avi. The contact sheets, overlay, aim/traj reports and data.json that rec_sheet.py built
               from them are KEPT. Stills elsewhere in tools/out are evidence and never touched.
  --audio      audio.wav / f.wav Movie Maker audio under tools/out/rec/ (re-record to regenerate).
  --all        all three (all regenerable).
  --uncited    EVIDENCE (not part of --all): image/audio/video files that no doc cites. A file is kept if any
               docs/, .claude/, src/, tools/, levels/ text or CLAUDE.md mentions `tools/out/<path>` for it or for any
               folder above it (prefix match, so citing tools/out/wk/WK-249 keeps all of WK-249). json/md/txt/csv/log
               results are never deleted. Scope it to one item with --only wk/WK-249 when the item closes.
  --closed     EVIDENCE (not part of --all): image/audio/video files of backlog items that are DONE. The item id
               comes from the folder name (wk/WK-244c_data -> WK-244c, cd13 -> WK-CD13, rec/AUD-2_x -> AUD-2); it is
               done when its own `### [x]` / `### [>]` header in docs/BACKLOG.md or docs/archive/BACKLOG_closed.md
               (the live file wins; else its parent's: WK-244c -> WK-244)
               says so AND the id is not named in BACKLOG's "In flight" or "Next 10" sections. Folders with no
               recognisable id, and open / partial / deferred items, are kept. json/md/txt results are never deleted.
               `--list` prints the per-item classification. The post-commit and SessionStart hooks run
               `--closed --apply --keep-days 2` (DISK-1 evidence lifecycle, docs/PIPELINE.md s5).
Without --uncited / --closed, screenshots, sheets and json/md/txt results are never deleted.

Usage (from the repo root):
  python tools/out_prune.py                     # report only: size of tools/out vs the budget, top folders
  python tools/out_prune.py --all               # DRY RUN: what --all would delete
  python tools/out_prune.py --all --apply       # delete it
  python tools/out_prune.py --check             # exit 1 (and say so) if tools/out is over budget
  python tools/out_prune.py --uncited [--only wk/WK-249] [--apply]   # uncited evidence media (dry run first)
  python tools/out_prune.py --closed [--list] [--apply]                # media of done backlog items (dry run first)
Options: --budget-gb N (default 5), --keep-days N (skip files modified in the last N days; default 0).
"""
import os
import re
import shutil
import sys
import time
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
OUT = (REPO / "tools" / "out").resolve()
# Movie Maker names frames <base><8-digit counter>.<ext> (frame00000000.jpg, raw/f00000000.png, ...).
FRAME_RE = re.compile(r"^[a-z_]*\d{8}\.(jpg|jpeg|png)$", re.I)
GB = 1024 ** 3
MEDIA_EXT = {".png", ".jpg", ".jpeg", ".gif", ".webp", ".bmp", ".wav", ".mp3", ".ogg", ".avi", ".mp4", ".webm",
             ".ctex", ".mp3str", ".sample", ".import"}
CITE_RE = re.compile(r"tools[/\\]out[/\\]([A-Za-z0-9_.\-/\\* ]+)")


def citations():
    """Every tools/out/<category>/<...> path mentioned in the repo's text (docs, skills, code, levels)."""
    cites = set()
    for base in ("docs", ".claude", "src", "tools", "levels", "CLAUDE.md"):
        p = REPO / base
        walk = [(str(p.parent), [], [p.name])] if p.is_file() else os.walk(p)
        for d, ds, fs in walk:
            if Path(d).resolve().is_relative_to(OUT):
                ds[:] = []
                continue
            for f in fs:
                if not f.endswith((".md", ".txt", ".py", ".gd", ".ps1", ".json", ".jsonl")):
                    continue
                try:
                    text = open(os.path.join(d, f), encoding="utf-8", errors="replace").read()
                except OSError:
                    continue
                for m in CITE_RE.finditer(text):
                    c = m.group(1).replace("\\", "/").strip().rstrip(".,)/ ")
                    c = c.split("*")[0].rstrip("/_- ")
                    if "/" in c:   # at least <category>/<thing>; a bare "wk" protects nothing
                        cites.add(c)
    return cites


ID_RE = re.compile(r"(?i)^(wk|aud|cd)[-_]?(cd)?(\d+)([a-z]*)")


def item_id(name):
    """Folder/file name -> backlog id: WK-244c_data -> WK-244c, wk256d -> WK-256d, cd13 / WK-CD13 -> WK-CD13."""
    m = ID_RE.match(name)
    if not m:
        return None
    pre = m.group(1).upper()
    if pre == "CD" or m.group(2):
        return "WK-CD%s" % m.group(3)
    return "%s-%s%s" % (pre, m.group(3), m.group(4).lower())


def backlog_status():
    """(state by id from '### [s] ID' headers, ids named in the In flight / Next 10 sections)."""
    text = open(REPO / "docs" / "BACKLOG.md", encoding="utf-8").read()
    state = {}
    for m in re.finditer(r"^### \[(.)\] ((?:WK|AUD)-[A-Za-z0-9]+)", text, re.M):
        state.setdefault(m.group(2).upper(), m.group(1))
    # closed items move to the archive at each re-rank (tools/backlog_archive.py); the live file wins on conflict
    # (the archive also keeps full histories of still-open [~] items)
    arch = REPO / "docs" / "archive" / "BACKLOG_closed.md"
    if arch.exists():
        for m in re.finditer(r"^### \[(.)\] ((?:WK|AUD)-[A-Za-z0-9]+)",
                             arch.read_text(encoding="utf-8"), re.M):
            state.setdefault(m.group(2).upper(), m.group(1))
    live = set()
    # Only the FIRST id on each line of those sections counts: that is the item a line schedules. Later ids on a
    # line are context ("after WK-CD12 (a029697)", "the epic closed with WK-244") and must not pin done evidence.
    for sec in re.finditer(r"^## (In flight|Next 10).*?(?=^## )", text, re.M | re.S):
        for line in sec.group(0).splitlines()[1:]:
            m = re.search(r"\b((?:WK|AUD)-[A-Za-z0-9]+)", line)
            if m:
                live.add(m.group(1).upper())
    return state, live


def classify(rel_parts, state, live):
    """-> (id, verdict) for a path under tools/out; verdict 'done' means its media may go."""
    name = rel_parts[1] if rel_parts[0] in ("wk", "rec") and len(rel_parts) > 1 else rel_parts[0]
    iid = item_id(name)
    if iid is None:
        return None, "no-id"
    cands = [c.upper() for c in (iid, re.sub(r"[a-z]+$", "", iid))]
    for c in cands:      # the item's own header, else its parent's (WK-244c -> WK-244), is authoritative
        if c in state:
            return iid, "done" if state[c] in "x>" else "open"
    if any(c in live for c in cands):   # no header (yet), but the In flight / Next 10 sections schedule it
        return iid, "live"
    return iid, "unknown"


def tree_size(p: Path) -> int:
    total = 0
    stack = [str(p)]
    while stack:
        d = stack.pop()
        try:
            it = os.scandir(d)
        except OSError:
            continue
        with it:
            for e in it:
                try:
                    if e.is_dir(follow_symlinks=False):
                        stack.append(e.path)
                    else:
                        total += e.stat(follow_symlinks=False).st_size
                except OSError:
                    pass
    return total


def find_targets(want, keep_days, only=""):
    """Yield (path, kind) for every prunable item. Snapshot folders are yielded whole and not descended."""
    cutoff = time.time() - keep_days * 86400 if keep_days > 0 else None
    cites = citations() if "uncited" in want else set()
    state, live = backlog_status() if "closed" in want else ({}, set())
    for root, dirs, files in os.walk(OUT):
        rp = Path(root)
        in_rec = rp.is_relative_to(OUT / "rec")   # frames/audio: recorder output only (stills elsewhere are evidence)
        if rp != OUT and "snapshots" in want:
            if rp.name == ".godot" or "project.godot" in files:
                yield rp, "snapshot"
                dirs[:] = []
                continue
        for f in files:
            kind = None
            if "frames" in want and in_rec and (FRAME_RE.match(f) or f.lower() == "movie.avi"):
                kind = "frames"
            elif "audio" in want and in_rec and f.lower() in ("audio.wav", "f.wav"):
                kind = "audio"
            elif "uncited" in want and os.path.splitext(f)[1].lower() in MEDIA_EXT and f != ".gdignore":
                rel = (rp / f).relative_to(OUT).as_posix()
                if only and not rel.startswith(only):
                    continue
                if not any(rel.startswith(c) for c in cites):
                    kind = "uncited"
            elif "closed" in want and os.path.splitext(f)[1].lower() in MEDIA_EXT:
                rel_parts = (rp / f).relative_to(OUT).parts
                if classify(rel_parts, state, live)[1] == "done":
                    kind = "closed"
            if kind:
                p = rp / f
                if cutoff is not None:
                    try:
                        if p.stat().st_mtime > cutoff:
                            continue
                    except OSError:
                        continue
                yield p, kind


def report(budget_gb):
    rows = []
    total = 0
    for e in os.scandir(OUT):
        if e.is_dir(follow_symlinks=False):
            for s in os.scandir(e.path):
                n = tree_size(Path(s.path)) if s.is_dir(follow_symlinks=False) else s.stat().st_size
                rows.append((n, "%s/%s" % (e.name, s.name)))
                total += n
        else:
            n = e.stat().st_size
            rows.append((n, e.name))
            total += n
    rows.sort(reverse=True)
    print("tools/out = %.2f GB (budget %.1f GB)%s" % (total / GB, budget_gb, "  ** OVER BUDGET **" if total > budget_gb * GB else ""))
    for n, name in rows[:15]:
        print("  %8.2f GB  %s" % (n / GB, name))
    return total


def main(argv):
    def opt(name, default):
        if name in argv:
            return float(argv[argv.index(name) + 1])
        return default

    budget = opt("--budget-gb", 5.0)
    keep_days = opt("--keep-days", 0.0)
    if not OUT.is_dir():
        print("no tools/out")
        return 0
    if "--check" in argv:
        total = tree_size(OUT)
        if total > budget * GB:
            print("tools/out is %.1f GB (budget %.0f GB): `python tools/out_prune.py` lists the folders; `--all --apply` drops "
                  "regenerable bulk. Closed items' media is pruned automatically; for an OPEN item, write what its "
                  "stills show into the doc and thin them (tools/scratch_clean.py). docs/PIPELINE.md s5." % (total / GB, budget))
            return 1
        return 0
    want = set()
    for k in ("snapshots", "frames", "audio"):
        if "--" + k in argv or "--all" in argv:
            want.add(k)
    if not want and "--uncited" not in argv and "--closed" not in argv:
        report(budget)
        return 0
    apply = "--apply" in argv
    sums = {}
    only = argv[argv.index("--only") + 1].strip("/") if "--only" in argv else ""
    if "--uncited" in argv:
        want.add("uncited")
    if "--closed" in argv:
        want.add("closed")
        if "--list" in argv:
            state, live = backlog_status()
            rows = {}
            for e in os.scandir(OUT):
                subs = list(os.scandir(e.path)) if e.is_dir() and e.name in ("wk", "rec") else [e]
                for s2 in subs:
                    rel = Path(s2.path).relative_to(OUT).parts
                    iid, v = classify(rel, state, live)
                    n = tree_size(Path(s2.path)) if s2.is_dir() else s2.stat().st_size
                    r = rows.setdefault((v, iid or "-"), [0, 0])
                    r[0] += n
                    r[1] += 1
            for (v, iid), (n, c) in sorted(rows.items(), key=lambda x: -x[1][0])[:60]:
                print("  %6.2f GB  %-8s %-12s (%d entries)" % (n / GB, v, iid, c))
            tot = {}
            for (v, _), (n, _) in rows.items():
                tot[v] = tot.get(v, 0) + n
            print("totals:", {k: round(v / GB, 2) for k, v in tot.items()})
            return 0
    for p, kind in find_targets(want, keep_days, only):
        n = tree_size(p) if p.is_dir() else p.stat().st_size
        c = sums.setdefault(kind, [0, 0])
        c[0] += n
        c[1] += 1
        if kind == "snapshot":
            print("%s snapshot %s (%.2f GB)" % ("deleting" if apply else "would delete", p.relative_to(REPO), n / GB))
        if apply:
            try:
                if p.is_dir():
                    shutil.rmtree(p)
                else:
                    p.unlink()
            except OSError as ex:
                print("  failed: %s (%s)" % (p, ex))
    for kind, (n, c) in sorted(sums.items()):
        print("%-9s %7d items  %7.2f GB %s" % (kind, c, n / GB, "freed" if apply else "(dry run)"))
    if not apply:
        print("dry run - add --apply to delete")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
