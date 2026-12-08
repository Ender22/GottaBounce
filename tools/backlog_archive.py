"""Move finished items out of docs/BACKLOG.md into docs/archive/BACKLOG_closed.md (DISK-1d, 2026-12-08).

Why: BACKLOG.md had grown to ~5,000 lines / ~137k tokens, 262 of its 347 items already [x] - and every loop
tick reads it. The archive keeps every word (moved verbatim, grouped under the section they came from); the
live file keeps only open work.

Moves:  every `### [x] ...` and `### [>] ...` item block (the header line up to the next `###` / `##` line).
        A `## ` section left with no open item is moved whole (its intro prose is history), EXCEPT the
        working sections (How to use / In flight / Needs a human / Next 10), which always stay.
Keeps:  `### [ ]` open and `### [~]` attempted/deferred items, and any `###` heading without a [state] box.

Usage (repo root):  python tools/backlog_archive.py            # dry run: counts + sizes
                    python tools/backlog_archive.py --apply    # rewrite both files
Then: grep the archive before filing a new item (dedupe), e.g.  grep -n "^### .*WK-249" docs/archive/BACKLOG_closed.md
"""
import datetime
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
LIVE = REPO / "docs" / "BACKLOG.md"
ARCH = REPO / "docs" / "archive" / "BACKLOG_closed.md"
DONE = set("x>")
KEEP_SECTIONS = ("how to use", "in flight", "needs a human", "next up", "next 10")
ITEM_RE = re.compile(r"^### \[(.)\]")
POINTER = ("> **Closed / merged items are in `docs/archive/BACKLOG_closed.md`** (moved verbatim by "
           "`tools/backlog_archive.py`). Grep it before filing a new item; reopen by moving the block back.")
ARCH_HEAD = """# BACKLOG - closed and merged items (archive)

Moved verbatim out of `docs/BACKLOG.md` by `tools/backlog_archive.py`, grouped under the section they sat in.
Not read every loop tick; grep it (`grep -n "^### .*WK-123" docs/archive/BACKLOG_closed.md`) to dedupe a new
finding or to look up how an item was ruled. Reopening an item = move its block back to BACKLOG.md as `[ ]`.
"""


def parse(lines):
    """-> preamble lines, [ (heading_line, [blocks]) ], block = (kind, state, lines); kind 'prose' | 'item'."""
    pre, sections = [], []
    cur = None
    for ln in lines:
        if ln.startswith("## "):
            cur = (ln, [])
            sections.append(cur)
            continue
        if cur is None:
            pre.append(ln)
            continue
        blocks = cur[1]
        m = ITEM_RE.match(ln)
        if ln.startswith("### "):
            blocks.append(["item" if m else "prose", m.group(1) if m else None, [ln]])
        elif blocks:
            blocks[-1][2].append(ln)
        else:
            blocks.append(["prose", None, [ln]])
    return pre, sections


def main(argv):
    apply = "--apply" in argv
    text = LIVE.read_text(encoding="utf-8")
    lines = text.split("\n")
    pre, sections = parse(lines)
    keep_out, moved = [], []
    n_items = n_sections = 0
    for heading, blocks in sections:
        title = heading[3:].strip().lower()
        working = title.startswith(KEEP_SECTIONS)
        open_left = [b for b in blocks if b[0] == "item" and b[1] not in DONE]
        done = [b for b in blocks if b[0] == "item" and b[1] in DONE]
        if not working and not open_left:
            # nothing open left: the whole section (intro prose + done items + headless prose) is history
            if blocks:
                moved.append((heading, [l for b in blocks for l in b[2]]))
                n_items += len(done)
                n_sections += 1
            continue
        kept = [b for b in blocks if not (b[0] == "item" and b[1] in DONE)]
        if done:
            moved.append((heading, [l for b in done for l in b[2]]))
            n_items += len(done)
        keep_out.append(heading)
        for b in kept:
            keep_out.extend(b[2])
    new_pre = list(pre)
    if POINTER not in text:
        # after the title line + its first blank line
        i = 1 if new_pre and new_pre[0].startswith("# ") else 0
        new_pre[i:i] = ["", POINTER]
    new_live = "\n".join(new_pre + keep_out)
    new_live = re.sub(r"\n{3,}", "\n\n", new_live)
    stamp = datetime.date.today().isoformat()
    chunk = []
    for heading, body in moved:
        chunk.append("%s  _(archived %s)_" % (heading, stamp))
        chunk.extend(body)
    old_arch = ARCH.read_text(encoding="utf-8") if ARCH.exists() else ARCH_HEAD
    new_arch = old_arch.rstrip("\n") + "\n\n" + "\n".join(chunk).strip("\n") + "\n" if chunk else old_arch
    print("items moved: %d (sections emptied and moved whole: %d)" % (n_items, n_sections))
    print("BACKLOG.md: %d -> %d lines, %d -> %d KB" % (len(lines), new_live.count("\n") + 1,
                                                        len(text.encode()) // 1024, len(new_live.encode()) // 1024))
    print("archive:    %d KB" % (len(new_arch.encode()) // 1024))
    # integrity: every item header must end up in exactly one of the two files
    before = [l for l in lines if l.startswith("### ")]
    after = [l for l in new_live.split("\n") if l.startswith("### ")]
    arch_new = [l for l in "\n".join(chunk).split("\n") if l.startswith("### ")]
    if sorted(before) != sorted(after + arch_new):
        print("INTEGRITY FAIL: item headers lost or duplicated - nothing written")
        return 1
    print("integrity: %d headers = %d kept + %d archived" % (len(before), len(after), len(arch_new)))
    if not apply:
        print("dry run - add --apply to write")
        return 0
    ARCH.parent.mkdir(parents=True, exist_ok=True)
    ARCH.write_text(new_arch, encoding="utf-8", newline="\n")
    LIVE.write_text(new_live, encoding="utf-8", newline="\n")
    print("written")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
