extends Node
## WK-244c kit 3 AD fix F2 (docs/audit/2026-12-06_wk244c_kit3_ad_shipped.md): the stripe-shimmer MOTION capture. Dev tool, run under
## Godot Movie Maker so the frames are truly consecutive (fixed step, every frame rendered):
##   GB_WK244C=1 <godot> --path . --resolution 1920x1080 --write-movie tools/out/rec/WK-244c_F2_shimmer/raw/f.png --fixed-fps 60
##       res://scenes/dev/WK244cShimmerBoot.tscn
## A 1v1 Rocketball on LONG HAUL (camera 0.60): IMP on RED (CANDY stripes) and BUTCH on BLUE (COBALT). At GO the driver
## (WK244cShimmerDriver.gd) takes IMP: a slow boosted flight right, ONE facing flip (aim turns left), then one tumble; BUTCH hovers
## near the path as the COBALT reference. The driver logs the movie frame of t = 0 and quits after the window.

func _ready() -> void:
	SportsMode.wk244c_qa_kits = [["wine", 0], ["blue", 1]]
	GameConfig.reset_to_defaults()
	var cfg: MatchConfig = GameConfig.match_config
	cfg.mode_id = &"rocketball"
	cfg.human_count = 1
	cfg.bot_count = 1
	cfg.arena_mode = MatchConfig.ArenaMode.SINGLE
	cfg.single_arena_path = "res://levels/sports/long_haul.json"
	cfg.goals_to_win = 99
	var drv: Node = (load("res://src/dev/WK244cShimmerDriver.gd") as GDScript).new()
	drv.name = "WK244cShimmerDriver"
	get_tree().root.add_child.call_deferred(drv)
	get_tree().change_scene_to_file.call_deferred("res://scenes/Arena.tscn")
