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
Without --uncited, screenshots, sheets and json/md/txt results are never deleted.

Usage (from the repo root):
  python tools/out_prune.py                     # report only: size of tools/out vs the budget, top folders
  python tools/out_prune.py --all               # DRY RUN: what --all would delete
  python tools/out_prune.py --all --apply       # delete it
  python tools/out_prune.py --check             # exit 1 (and say so) if tools/out is over budget
  python tools/out_prune.py --uncited [--only wk/WK-249] [--apply]   # uncited evidence media (dry run first)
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
            print("tools/out is %.1f GB (budget %.0f GB): run `python tools/out_prune.py --all` (regenerable bulk) "
                  "and, for a closed item, `--uncited --only wk/<item>` (dry run, then --apply). Remaining cited "
                  "evidence: trim with tools/scratch_clean.py when no open item needs it." % (total / GB, budget))
            return 1
        return 0
    want = set()
    for k in ("snapshots", "frames", "audio"):
        if "--" + k in argv or "--all" in argv:
            want.add(k)
    if not want and "--uncited" not in argv:
        report(budget)
        return 0
    apply = "--apply" in argv
    sums = {}
    only = argv[argv.index("--only") + 1].strip("/") if "--only" in argv else ""
    if "--uncited" in argv:
        want.add("uncited")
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
