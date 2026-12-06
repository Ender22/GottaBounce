class_name Hazard
extends Area2D
## Instakill hazard (spikes/laser). Any Killable body that touches it dies (INV-9).
## Lethal only while combat is live (the shared hazard doctrine — see Crusher/SpinningHammer/Bomb/
## FallingDebris): suppressed until EventBus.combat_started and re-suppressed on combat_ended, so a
## player at spawn during intro/countdown can never be killed pre-gun and left stuck-dead. Because
## this hazard kills via body_entered (not an overlap poll), combat-start also re-scans bodies
## already touching it so a pre-combat overlap still dies the instant the gun fires.

var _lethal := false

func _ready() -> void:
	collision_mask = (1 << 0) | (1 << 1)   # players (1) + enemies/props (2)
	monitoring = true
	body_entered.connect(_on_body_entered)
	if not EventBus.combat_started.is_connected(_on_combat_started):
		EventBus.combat_started.connect(_on_combat_started)
	if not EventBus.combat_ended.is_connected(_on_combat_ended):
		EventBus.combat_ended.connect(_on_combat_ended)

## WK-112 BUG-1: the ONE gate every overlap-POLL killer (SpinningHammer, Bomb, FallingDebris, Crusher, the combat-start
## rescan below) runs before body.kill(). A live Killable that is not dead and whose overlap entry is not stale (a goat that
## just respawned is still listed at its death spot until the physics step re-sweeps it: Player.overlap_is_stale). The kill
## itself still goes through body.kill() -> KillPipeline (INV-9); this only filters WHO the stale list may name.
static func overlap_can_kill(body) -> bool:
	if not is_instance_valid(body) or not body.has_method("kill"):
		return false
	if body.has_method("is_dead") and body.is_dead():
		return false
	if body.has_method("overlap_is_stale") and body.overlap_is_stale():
		return false
	return true

func _on_combat_started() -> void:
	_lethal = true
	for body in get_overlapping_bodies():
		if overlap_can_kill(body):   # WK-112 BUG-1: never a stale (just-respawned) entry
			_on_body_entered(body)

func _on_combat_ended() -> void:
	_lethal = false

func _on_body_entered(body) -> void:
	if _lethal and is_instance_valid(body) and body.has_method("kill"):
		body.kill(&"hazard", null)
