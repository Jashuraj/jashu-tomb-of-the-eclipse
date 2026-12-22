class_name LootChest
extends Area3D
## Collectible crate/locker granting Gold, Ammo, Med-Kit, and optional note text.

signal loot_collected(gold: int, ammo: int, heal_amount: int, note_text: String)

@export var gold_reward: int = 100
@export var ammo_reward: int = 0
@export var heal_reward: int = 0
@export var note_speaker: String = "NOTE"
@export_multiline var note_text: String = ""

var _opened: bool = false


func _ready() -> void:
	collision_layer = 16
	collision_mask = 2
	body_entered.connect(_on_body_entered)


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
	_opened = true
	if gold_reward > 0:
		player.add_gold(gold_reward)
		AudioManager.play_sfx(&"gold_pickup", 0.05, -2.0)
	if ammo_reward > 0:
		player.add_ammo(ammo_reward)
	if heal_reward > 0:
		player.heal(heal_reward)
	visible = false
	collision_layer = 0
	collision_mask = 0
	loot_collected.emit(gold_reward, ammo_reward, heal_reward, note_text)
	if not note_text.is_empty():
		DialogueManager.show_line(note_speaker, note_text)
