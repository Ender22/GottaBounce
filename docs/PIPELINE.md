# Pipeline — how we validate, generate art, and test

## 1. Validation stack (our replacement for a human playtester)
| Layer | Tool | Proves |
|-------|------|--------|
| Parse gate | `godot --headless --path . --editor --quit` + grep errors | no script/scene breakage; rebuilds class cache |
| Headless sim | `scenes/Playtest.tscn` harness (physics metrics, bot wars) | numbers: speeds, ring-outs, tunneling, scores |
| **Rendered playtest** | `tools/run_game.ps1` + `python tools/gbplay.py` | what it LOOKS like and how it BEHAVES |
| Vision review | Read the captured PNGs | art quality, readability, layout, glitches |

### Rendered playtest loop (the core ritual)
```powershell
powershell -File tools/run_game.ps1 [res://scenes/X.tscn]   # kills strays, waits for port 9090
python tools/gbplay.py screenshot tools/out/a.png            # capture
python tools/gbplay.py hold D --ms 500 / key SPACE           # drive (keys or actions)
python tools/gbplay.py hold-action boost --ms 800            # input-map actions
python tools/gbplay.py eval "return $Tuning.gravity"         # live inspect/tune ANY value
python tools/gbplay.py burst tools/out/seq 12 --interval 0.25 # frame sequence for motion review
python tools/gbplay.py script tests/flight.jsonl             # scripted repeatable sequences
powershell -File tools/stop_game.ps1                         # ALWAYS stop when done
```
- Godot launches need `dangerouslyDisableSandbox: true`.
- One rendered playtest with screenshots reviewed = the minimum bar for calling anything "done."
- Screenshot bursts reviewed as a sequence = our "watching gameplay". Read 3–6 frames and judge motion.
- gbplay `eval` can set Tuning values live → tune feel without restart, then persist to Tuning.gd.

## 2. Art pipeline (bespoke, professional-quality, AI-generated)
1. **Brief** (art-director): subject, silhouette, palette, size, transparent bg, style refs attached.
2. **Generate** via ChatGPT (Chrome automation): always demand transparent background; attach
   `assets/reference/style_sheet.png` + prior sprites of the same character for consistency.
3. **Process** with `tools/art.py`: trim transparent margins, validate alpha, downscale to target,
   report dimensions. Never hand-place an untrimmed generation.
4. **Grade** (art-director reviews the processed sprite IN GAME via screenshot, not in isolation).
5. Intake convention: `assets/<category>/<name>.png` + entry in `assets/CATALOG.md` (what, prompt,
   date). CC0 Kenney placeholder use is allowed ONLY as explicitly-tagged temp with a replacement task.

## 3. Git & docs discipline
- Small commits, one per working slice/fix. No `--no-verify`.
- **Keep `docs/STATUS.md` a current snapshot**: edit it in place when a commit changes the state; no per-commit log lines
  (post-commit hook reminds; `tools/docs_budget.py` warns over 150 lines).
- `docs/DECISIONS.md` gets one line per irreversible/architectural choice.
- Known Godot 4 gotchas live in CLAUDE.md — check before debugging "weird" failures.

## 4. Zombie process hygiene
Stray Godot instances hog CPU, steal port 9090, and hit stale windows. `run_game.ps1` kills them
before launch; run `tools/stop_game.ps1` after every playtest session.

## 5. Disk hygiene (DISK-1, 2026-12-08: the repo folder reached 56 GB, 52.8 GB of it in tools/out)
`tools/out/` is gitignored scratch with a **5 GB budget**. A SessionStart hook (`.claude/settings.json`) and the
post-commit hook run `python tools/out_prune.py --check` and warn when it is over. What filled it, and the rule now:
- **Full project copies (4 GB).** A/B harnesses left `tools/out/wk/<item>_data/build*/proj/` trees, each with its
  own `.godot` cache. Rule: `git archive` pinned builds into your **session scratchpad**, never into `tools/out`, and
  delete the copy when the run ends (write the hash in BUILD.txt / the audit doc so it can be rebuilt).
- **Raw Movie Maker frames (11 GB + 1.2 GB wav).** `record_match.ps1` now deletes `frameNNNNNNNN.*` / `movie.avi`
  once `sheet.png` exists. Pass `-KeepFrames` only for a re-cut (`--strobe`, `--range`), and delete the frames after.
  Any other harness that writes `--write-movie` frames must do the same.
- **Stale import cache (2.8 GB in `.godot/imported`).** Godot imported thousands of `tools/out` screenshots before
  `tools/out/.gdignore` existed. Never delete a `.gdignore`; any new output folder outside `tools/out` needs one.
- **Evidence screenshots (the 2026-12-08 sweep deleted 30 GB, 24 GB of it from items already closed).** Lifecycle:
  1. **While open:** media lives in `tools/out/wk/<ITEM-ID>...` (start the folder name with the backlog id, e.g.
     `WK-281_blind/`: the pruner maps folder -> item). Capture bulk as JPEG: `gbplay burst` writes `.jpg` by default,
     `gbplay screenshot x.jpg` is ~5x smaller than `.png`. PNG only for art grading (alpha edges, banding).
     Sample, don't flood: a readability/blind test needs dozens of stills, not thousands.
  2. **The doc is the record, not the folder.** The BACKLOG entry / audit states the numbers, the verdict and
     what the stills showed, so it stands without the pictures. `tools/out` is scratch: never in git, gone on
     any other machine. If a picture must outlive the item (an art/UX reference), copy at most 3 JPEGs
     (<= 400 KB each) to `docs/evidence/<ITEM-ID>/`, commit them, and cite that path.
  3. **On close:** when the item's `### [x]` header is committed, the post-commit hook runs
     `out_prune.py --closed --apply --keep-days 2`: that item's images/audio/video in `tools/out` are deleted
     (json/md/txt kept; open, partial and deferred items untouched). Reopening means re-measuring on the
     current build, which every deferred item here already requires.
Pruning regenerable bulk: `python tools/out_prune.py --all` (dry run) then `--all --apply`. It deletes only
project copies, recorder frames and recorder audio; screenshots, sheets and text are never touched.
