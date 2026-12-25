class_name LootChest
extends Area3D
## Collectible crate/locker granting Gold, Ammo, Med-Kit, and optional note text.

signal loot_collected(gold: int, ammo: int, heal_amount: int, note_text: String)

@export var gold_reward: int = 100
@export var ammo_reward: int = 0
@export var heal_reward: int = 0
@export var note_speaker: String = "NOTE"
@export_multiline var note_text: String = ""
@export var grants_shard: bool = false
@export var pickup_id: String = ""

var _opened: bool = false


func _ready() -> void:
	collision_layer = 16
	collision_mask = 2
	if not pickup_id.is_empty() and CheckpointManager.is_pickup_collected(pickup_id):
		_opened = true
		visible = false
		collision_layer = 0
		collision_mask = 0
		return
	DifficultyConfig.apply_to_chest(self)
	body_entered.connect(_on_body_entered)
	call_deferred("_snap_to_floor")


func _snap_to_floor() -> void:
	if not is_inside_tree():
		return
	var half_h: float = 0.35
	for ch: Node in get_children():
		if ch is MeshInstance3D and (ch as MeshInstance3D).mesh is BoxMesh:
			half_h = ((ch as MeshInstance3D).mesh as BoxMesh).size.y * 0.5
			break
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var origin: Vector3 = global_position + Vector3(0.0, 0.6, 0.0)
	var dest: Vector3 = global_position + Vector3(0.0, -4.0, 0.0)
	var q := PhysicsRayQueryParameters3D.create(origin, dest, 1)
	var hit: Dictionary = space.intersect_ray(q)
	if not hit.is_empty():
		var hit_y: float = (hit.get("position", global_position) as Vector3).y
		global_position.y = hit_y + half_h


func _on_body_entered(body: Node3D) -> void:
	if body is JashuPlayer:
		collect(body as JashuPlayer)


func take_melee_hit(_dmg: int, _posture: int) -> void:
	var p: JashuPlayer = get_tree().get_first_node_in_group(&"player") as JashuPlayer
	if p != null:
		collect(p)


func collect(player: JashuPlayer) -> void:
	if _opened:
		return
	if not pickup_id.is_empty() and CheckpointManager.is_pickup_collected(pickup_id):
		_opened = true
		visible = false
		collision_layer = 0
		collision_mask = 0
		return
	_opened = true
	if not pickup_id.is_empty():
		CheckpointManager.record_pickup(pickup_id, gold_reward, false)
	if gold_reward > 0:
		player.add_gold(gold_reward)
		AudioManager.play_sfx(&"gold_pickup", 0.05, -2.0)
	if ammo_reward > 0:
		player.add_ammo(ammo_reward)
	if heal_reward > 0:
		player.heal(heal_reward)
	if grants_shard:
		player.add_shard()
		AudioManager.play_sfx(&"stone_recall_chime", 0.04, -1.0)
	visible = false
	collision_layer = 0
	collision_mask = 0
	loot_collected.emit(gold_reward, ammo_reward, heal_reward, note_text)
	if not note_text.is_empty():
		GameManager.record_evidence(note_speaker, note_text, "MANIFEST" if note_speaker.to_lower().contains("manifest") else "NOTE")
		DialogueManager.show_line(note_speaker, note_text)


func reset_chest() -> void:
	_opened = false
	visible = true
	collision_layer = 16
	collision_mask = 2
