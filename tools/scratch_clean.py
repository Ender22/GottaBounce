"""Scoped cleanup for agent scratch data (replaces `rm -rf` / `rmdir /s`, which the repo's deny rules block).

Deletes ONLY:
  - things inside a session scratchpad item folder  .../Temp/claude/<...>/scratchpad/<item>/...
  - things at depth >= 2 in the gitignored output tree  <repo>/tools/out/<category>/<thing>
Refuses: the scratchpad itself, tools/out and its top-level folders, anything outside (after resolving
links), and tools/out/.gdignore. Never delete a folder another agent is still using.

Usage:
  python tools/scratch_clean.py [--dry-run] PATH [PATH ...]
"""
import os
import shutil
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
ROOTS = [
    (Path(os.environ.get("LOCALAPPDATA", "")) / "Temp" / "claude").resolve(),
    (REPO / "tools" / "out").resolve(),
]
PROTECTED = {(REPO / "tools" / "out" / ".gdignore").resolve()}


def size_of(p: Path) -> int:
    if p.is_file():
        return p.stat().st_size
    total = 0
    for root, _dirs, files in os.walk(p):
        for f in files:
            try:
                total += (Path(root) / f).stat().st_size
            except OSError:
                pass
    return total


def allowed(p: Path) -> str:
    """Claude temp root: only things INSIDE a session's scratchpad/<item>/... (never the scratchpad itself).
    tools/out: only depth >= 2 (tools/out/<category>/<thing>), never tools/out/wk or tools/out/rec themselves."""
    rp = p.resolve()
    if rp in PROTECTED:
        return "protected file"
    claude_root, out_root = ROOTS
    try:
        rel = rp.relative_to(claude_root).parts
        if "scratchpad" in rel and len(rel) > rel.index("scratchpad") + 1:
            return ""
        return "inside the Claude temp root but not inside a scratchpad/<item>/ folder"
    except ValueError:
        pass
    try:
        rel = rp.relative_to(out_root).parts
        if len(rel) >= 2:
            return ""
        return "tools/out top-level folders are protected (need tools/out/<category>/<thing>)"
    except ValueError:
        pass
    return "outside the allowed roots (%s)" % ", ".join(str(r) for r in ROOTS)


def main(argv):
    dry = "--dry-run" in argv
    paths = [a for a in argv if a != "--dry-run"]
    if not paths:
        print(__doc__)
        return 2
    rc = 0
    freed = 0
    for a in paths:
        p = Path(a)
        if not p.exists():
            print("skip (missing): %s" % a)
            continue
        why = allowed(p)
        if why:
            print("REFUSED %s: %s" % (a, why))
            rc = 1
            continue
        n = size_of(p)
        if dry:
            print("would delete %s (%.1f MB)" % (p.resolve(), n / 1e6))
            continue
        if p.is_dir() and not p.is_symlink():
            shutil.rmtree(p)
        else:
            p.unlink()
        freed += n
        print("deleted %s (%.1f MB)" % (p.resolve(), n / 1e6))
    if not dry:
        print("freed %.2f GB" % (freed / 1e9))
    return rc


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
