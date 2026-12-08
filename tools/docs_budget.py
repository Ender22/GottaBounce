"""Size budget for the docs every session reads (DISK-1d, 2026-12-08).

STATUS.md had grown to 837 lines (~40k tokens) by appending a line per commit, and BACKLOG.md to ~5,000 lines
(~137k tokens) with 262 closed items still inline. Both are read on every fresh context / loop tick.

Checks (warn only; exit 1 when over, so hooks can `|| true`):
  docs/STATUS.md   <= 150 lines and <= 24 KB   -> edit the snapshot in place; history = git log / archive
  docs/BACKLOG.md  <= 120 KB and <= 10 closed (### [x] / [>]) items inline -> python tools/backlog_archive.py --apply
Usage: python tools/docs_budget.py
"""
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent


def main():
    msgs = []
    st = REPO / "docs" / "STATUS.md"
    if st.exists():
        t = st.read_text(encoding="utf-8")
        n, kb = t.count("\n") + 1, len(t.encode()) / 1024
        if n > 150 or kb > 24:
            msgs.append("STATUS.md is %d lines / %.0f KB (budget 150 / 24): it is a snapshot - rewrite stale lines in "
                        "place instead of appending; history is git log + docs/archive/." % (n, kb))
    bl = REPO / "docs" / "BACKLOG.md"
    if bl.exists():
        t = bl.read_text(encoding="utf-8")
        kb = len(t.encode()) / 1024
        closed = len(re.findall(r"(?m)^### \[[x>]\]", t))
        if kb > 120 or closed > 10:
            msgs.append("BACKLOG.md is %.0f KB with %d closed items inline (budget 120 KB / 10): run "
                        "`python tools/backlog_archive.py --apply` (moves them verbatim to docs/archive/)." % (kb, closed))
    for m in msgs:
        print(m)
    return 1 if msgs else 0


if __name__ == "__main__":
    sys.exit(main())
