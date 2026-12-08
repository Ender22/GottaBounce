# WK-93: record a scripted match with Godot Movie Maker (fixed fps, every frame rendered at a
# deterministic timestep regardless of machine speed) + per-frame data log + contact sheets.
#
# Usage (from repo root):
#   powershell -File tools/record_match.ps1 -Name brawl20 [-Mode brawl] [-Arena pendulum_heights]
#       [-Levels 3,3,3,3] [-Seconds 20] [-Fps 30] [-Seed 7] [-AimLegacy] [-HazardLegacy]
#       [-PendulumTest 5] [-Every 10] [-Format avi|png] [-KeepPng] [-KeepFrames] [-NoStamp] [-Force] [-Music 1..4] [-NoMusicTrim]
#       [-Sfx old|new]   (AUD-3: sets env GB_SFX for the recording = the Options SFX SET; default = the saved/authored set)
#       [-Kits blue:0,aqua:0,pink:1,wine:1]   (WK-244c: sports seats skin:team, all CPUs; env GB_WK244C=1 for the team rim)
#       [-KeepHuman | -KeepHumans N]   (WK-220 / WK-245: seat 0 / seats 0..N-1 keep their persistent P# tags, bot-driven)
#       [-DryPress]   (WK-232b: seat 0 = DryPressBot, scripted dry super presses; Trials SKY LADDER = -Mode trials -Circuit campaign -Course 2)
#
# -Format avi (default): Movie Maker writes MJPEG movie.avi (fast: JPEG per frame), rec_sheet.py splits it
#   into frameNNNNNNNN.jpg. -Format png: lossless frameNNNNNNNN.png (slow, ~1 s/frame at 1080p; huge).
# DISK-1: raw frames are DELETED after the sheets are built unless -KeepFrames (or -KeepPng) is passed.
# Output: tools/out/rec/<Name>/frame00000000.jpg ... (png kept only with -Format png -KeepPng), data.json,
#         sheet.png (contact sheet), sheet_overlay.png (with per-player markers/aim lines), aim_report.png,
#         plus a text summary from rec_sheet.py.
# WK-130: the recording runs with --gb-port=0, so it binds NO automation port and can run alongside other
# agents' games/recordings (Movie Maker frames are fixed-step, so CPU sharing does not change the output).
# -Force is kept for old command lines and is now a no-op. Never kill another agent's game.
# -Skins pink (or a,b,c,d): WK-245v3 QA mirror rig - every seat (or seat k) wears that skin, recorder only (name tags v3 spec 9.5).
param(
    [Parameter(Mandatory = $true)][string]$Name,
    [string]$Skins = "",   # WK-245v3
    [string]$Mode = "brawl",
    [string]$Arena = "",
    [string]$Levels = "3,3,3,3",
    [double]$Seconds = 20,
    [int]$Fps = 30,
    [int]$Seed = -1,
    [switch]$AimLegacy,
    [switch]$HazardLegacy,
    [int]$PendulumTest = 0,
    [int]$Every = 10,
    [ValidateSet("avi", "png")][string]$Format = "avi",
    [switch]$KeepPng,
    [switch]$KeepFrames,   # DISK-1: keep the raw frame JPEGs/PNGs after the sheets are built (default: delete them)
    [switch]$NoStamp,
    [switch]$Force,
    [ValidateSet("on", "baa", "off")][string]$Ghosts = "on",
    [int]$Lives = 1,
    [string]$Eliminate = "",
    [string]$Circuit = "",
    [string]$LockPress = "",
    [string]$BallShot = "",
    [int]$AimScrum = 0,
    [switch]$KeepHuman,
    [int]$KeepHumans = 0,
    [string]$Kits = "",
    [switch]$Climb,
    [int]$Course = -1,
    [switch]$DryPress,
    [int]$Music = 0,
    [ValidateSet("", "old", "new")][string]$Sfx = "",
    [switch]$NoMusicTrim
)
$ErrorActionPreference = "Stop"
$godot = "C:\Godot_v4.7-stable_win64.exe\Godot_v4.7-stable_win64_console.exe"
$proj = Split-Path $PSScriptRoot -Parent
$recRoot = Join-Path $proj "tools\out\rec"
$outDir = Join-Path $recRoot $Name

# WK-79c: resolve -Arena BEFORE launching. RecordBoot turns a bare name into res://levels/<name>.json, so a level in a
# subfolder (levels/sports/dropshot_beach.json) silently fell back to the mode's default arena (WK-79b_dropshot
# recorded Sports Court). Accept a res:// path (must exist), a file stem ("dropshot_beach"), or a display-style name
# ("Dropshot Beach"); search levels/ recursively; fail loudly on no match or an ambiguous one.
if ($Arena -ne "") {
    $levelsDir = Join-Path $proj "levels"
    if ($Arena.StartsWith("res://")) {
        $abs = Join-Path $proj ($Arena.Substring(6) -replace "/", "\")
        if (-not (Test-Path $abs)) { Write-Output "ERROR: -Arena '$Arena' does not exist ($abs)."; exit 1 }
    } else {
        $stem = ($Arena -replace "\.json$", "").Trim().ToLower() -replace "[\s\-]+", "_"
        $hits = @(Get-ChildItem -Path $levelsDir -Recurse -Filter "*.json" | Where-Object { $_.BaseName.ToLower() -eq $stem })
        if ($hits.Count -eq 0) {
            $near = @(Get-ChildItem -Path $levelsDir -Recurse -Filter "*.json" | Where-Object { $_.BaseName.ToLower() -like "*$stem*" } | ForEach-Object { $_.BaseName })
            Write-Output ("ERROR: -Arena '$Arena' matches no levels/**/$stem.json. Similar: " + ($near -join ", "))
            exit 1
        }
        if ($hits.Count -gt 1) {
            Write-Output ("ERROR: -Arena '$Arena' is ambiguous: " + (($hits | ForEach-Object { $_.FullName.Substring($proj.Length + 1) }) -join ", ") + ". Pass the res:// path.")
            exit 1
        }
        $Arena = "res://" + ($hits[0].FullName.Substring($proj.Length + 1) -replace "\\", "/")
        Write-Output "Arena resolved: $Arena"
    }
}

# WK-100: display-off pre-flight. Movie Maker frames stay deterministic, but a sleeping display throttles
# the wall clock to ~30 Hz with 500 ms stalls (or freezes Godot) - warn, never block.
$displayCheck = Join-Path $PSScriptRoot "display_check.ps1"
if (Test-Path $displayCheck) { try { & $displayCheck } catch { } ; $global:LASTEXITCODE = 0 }

New-Item -ItemType Directory -Force -Path $outDir | Out-Null
$gdi = Join-Path $recRoot ".gdignore"
if (-not (Test-Path $gdi)) { New-Item -ItemType File -Path $gdi | Out-Null }
Get-ChildItem -Path $outDir -Filter "frame*" -ErrorAction SilentlyContinue | Remove-Item -Force
Get-ChildItem -Path $outDir -Filter "movie.avi" -ErrorAction SilentlyContinue | Remove-Item -Force

# Frame cap = boot + intro/countdown + between-stage score screens + the requested COMBAT seconds. The
# recorder quits on its own after <Seconds> of COMBAT time; --quit-after is only a safety net.
$frames = [int]((2 * $Seconds + 20) * $Fps)
# WK-249 (F-gate BUG-5): a goal-heavy sports recording spends ~1x its COMBAT time again in goal ceremonies + restarts (a 60 s
# Rocketball run hit the 140 s cap at 4200 frames). Sports modes get (3 x Seconds + 30) s, and the recorder is told the cap so it
# writes data.json itself one frame before --quit-after would end the run (meta.capped = true).
if (@("sports", "rocketball", "dropshot") -contains $Mode.ToLower()) { $frames = [int]((3 * $Seconds + 30) * $Fps) }
$moviePath = if ($Format -eq "avi") { Join-Path $outDir "movie.avi" } else { Join-Path $outDir "frame.png" }
$user = @("name=$Name", "mode=$Mode", "levels=$Levels", "seconds=$Seconds", "cap_frames=$frames")   # WK-249: + the cap
if ($Arena -ne "") { $user += "arena=$Arena" }
if ($Seed -ge 0) { $user += "seed=$Seed" }
if ($AimLegacy) { $user += "aim_legacy=1" }
if ($HazardLegacy) { $user += "hazard_legacy=1" }
if ($PendulumTest -gt 0) { $user += "pendulum_test=$PendulumTest" }
if ($NoStamp) { $user += "stamp=0" }
if ($Skins -ne "") { $user += "skins=$Skins" }   # WK-245v3 QA mirror rig: skin override per seat (one value = every seat)
$user += "ghosts=$Ghosts"
$user += "lives=$Lives"
if ($Eliminate -ne "") { $user += "eliminate=$Eliminate" }
if ($Circuit -ne "") { $user += "circuit=$Circuit" }   # WK-20e
if ($LockPress -ne "") { $user += "lock_press=$LockPress" }   # WK-20e
if ($BallShot -ne "") { $user += "ball_shot=$BallShot" }   # WK-159 QA fixture: x,y,vx,vy fired 1 s into each stage
if ($AimScrum -gt 0) { $user += "aim_scrum=$AimScrum" }   # WK-204 QA fixture: 3 aimers ring seat 0 each stage
if ($KeepHuman) { $user += "keep_human=1" }   # WK-220 QA: seat 0 keeps its persistent P1 tag (bot-driven)
if ($KeepHumans -gt 0) { $user += "keep_humans=$KeepHumans" }   # WK-245 QA: seats 0..N-1 show bot-driven P1..PN tags (-KeepHuman = -KeepHumans 1)
if ($Kits -ne "") { $user += "kits=$Kits" }   # WK-244c QA fixture: sports seats skin:team,... (all CPUs; GB_WK244C=1 for the rim)
if ($Climb) { $user += "climb=1" }   # WK-210 QA fixture: seat 0 flies at the Trials goal (fly to 30 % tank, then super)
if ($Course -ge 0) { $user += "course=$Course" }   # WK-210 QA fixture: start the Trials circuit on course index k
if ($DryPress) { $user += "dry_press=1" }   # WK-232b QA fixture: seat 0 presses super on a dry tank (DryPressBot)
if ($Music -gt 0) { $user += "music=$Music" }   # WK-208 QA: force gameplay_<Music> (1..4)
if ($NoMusicTrim) { $user += "music_trim=0" }   # WK-208 QA: pre-WK-208 0 dB music on every track (A/B baseline)
if ($Sfx -ne "") { $env:GB_SFX = $Sfx }   # AUD-3: SFX-set A/B (Tuning.sfx_set); inherited by the Godot child, pins the set over settings.cfg
$user += "--gb-port=0"   # WK-130: no automation server in recordings (never steals/binds a port)

$argList = @("--path", "`"$proj`"", "--resolution", "1280x720", "--position", "50,50",
    "--write-movie", "`"$moviePath`"", "--fixed-fps", "$Fps", "--quit-after", "$frames",
    "res://scenes/dev/RecordBoot.tscn", "--") + $user
$logPath = Join-Path $outDir "godot.log"
Write-Output "Recording '$Name' ($Mode / $Arena / bots $Levels / $Seconds s @ $Fps fps, cap $frames frames)..."
$sw = [Diagnostics.Stopwatch]::StartNew()
$proc = Start-Process -FilePath $godot -ArgumentList $argList -PassThru -Wait `
    -RedirectStandardOutput $logPath -RedirectStandardError "$logPath.err"
$sw.Stop()
Write-Output ("Godot exited ({0}) after {1:N1} s wall." -f $proc.ExitCode, $sw.Elapsed.TotalSeconds)
if (-not (Test-Path (Join-Path $outDir "data.json"))) {
    Write-Output "WARNING: data.json missing - the recorder did not finish. See $logPath(.err)"
}

$py = @("tools/rec_sheet.py", $outDir, "--every", "$Every", "--overlay", "--report", "--traj")
if (-not $KeepPng) { $py += "--compact" }
Push-Location $proj
try { & python @py } finally { Pop-Location }

# DISK-1 (2026-12-08): raw frames are an intermediate, not evidence. Kept, they filled tools/out with 11 GB
# (~1450 JPEGs / 200+ MB per clip). Delete them once the sheets exist unless -KeepFrames (or -KeepPng) is passed.
# Re-cut later (--strobe / --range) by re-recording with -KeepFrames, then delete the frames when done.
if (-not ($KeepFrames -or $KeepPng)) {
    if (Test-Path (Join-Path $outDir "sheet.png")) {
        $raw = @(Get-ChildItem -Path $outDir -File | Where-Object { $_.Name -match '^frame\d{8}\.(jpg|png)$' -or $_.Name -eq "movie.avi" })
        $mb = ($raw | Measure-Object -Property Length -Sum).Sum / 1MB
        $raw | Remove-Item -Force
        Write-Output ("Deleted {0} raw frames ({1:N0} MB); sheets/data kept. Use -KeepFrames to keep them." -f $raw.Count, $mb)
    } else {
        Write-Output "sheet.png missing - raw frames KEPT so the recording is not lost."
    }
}
