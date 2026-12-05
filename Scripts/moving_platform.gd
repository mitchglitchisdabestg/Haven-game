@tool
extends AnimatableBody2D

enum SpriteVariant { METEORITE_1, METEORITE_2 }

const METEORITE_TEXTURES: Array[Texture2D] = [
	preload("res://Resources/Images/meteorite1.png"),
	preload("res://Resources/Images/meteorite2.png")
]
const REPLAY_GROUP := "replay_tracked_platforms"

@export var movement_offset: Vector2 = Vector2(300.0, 0.0)
@export_range(0.0, 1000.0, 1.0) var movement_speed: float = 100.0
@export_enum("Meteorite 1", "Meteorite 2") var sprite_variant: int = SpriteVariant.METEORITE_1:
	set(value):
		sprite_variant = clampi(value, SpriteVariant.METEORITE_1, SpriteVariant.METEORITE_2)
		_update_sprite_variant()
@export var rotate_sprite_continuously: bool = false
@export var randomize_initial_rotation: bool = true
@export var randomize_rotation_direction: bool = true
@export_range(0.0, 1.0, 0.05) var rotation_speed_variation: float = 0.25
@export var sprite_rotation_speed_degrees: float = 90.0

var _start_position: Vector2
var _movement_target: Vector2
var _moving_to_target := true
var _rotation_speed: float
var _rotation_offset: float
var _sprite_base_rotation: float
var _meteorite_1_base_rotation: float
var _meteorite_2_base_rotation: float
var _replay_controlled := false


func _ready() -> void:
	_update_sprite_variant()
	_start_position = position
	_movement_target = _start_position + movement_offset
	_sprite_base_rotation = ($Sprite2D as Sprite2D).rotation
	_meteorite_1_base_rotation = ($CollisionShape2D as CollisionShape2D).rotation
	_meteorite_2_base_rotation = ($CollisionShape2D2 as CollisionShape2D).rotation
	if Engine.is_editor_hint():
		return

	add_to_group(REPLAY_GROUP)
	if randomize_initial_rotation:
		_rotation_offset = randf_range(0.0, TAU)
	var speed_scale := randf_range(
		1.0 - rotation_speed_variation,
		1.0 + rotation_speed_variation
	)
	_rotation_speed = deg_to_rad(sprite_rotation_speed_degrees * speed_scale)
	if randomize_rotation_direction and randf() < 0.5:
		_rotation_speed *= -1.0
	_apply_rotation_offset()


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint() or _replay_controlled:
		return

	if rotate_sprite_continuously:
		_rotation_offset += _rotation_speed * delta
		_apply_rotation_offset()

	if movement_speed <= 0.0 or movement_offset.is_zero_approx():
		return

	var destination := _movement_target if _moving_to_target else _start_position
	position = position.move_toward(destination, movement_speed * delta)
	if position.is_equal_approx(destination):
		_moving_to_target = not _moving_to_target


func get_replay_state() -> Dictionary:
	return {
		"node_path": str(get_path()),
		"global_position": [global_position.x, global_position.y],
		"global_rotation": global_rotation,
		"rotation_offset": _rotation_offset,
		"sprite_variant": sprite_variant
	}


func set_replay_controlled(controlled: bool) -> void:
	_replay_controlled = controlled


func apply_replay_state(state: Dictionary) -> void:
	var position_value: Array = state["global_position"]
	global_position = Vector2(float(position_value[0]), float(position_value[1]))
	global_rotation = float(state["global_rotation"])
	if state.has("rotation_offset"):
		_rotation_offset = float(state["rotation_offset"])
	else:
		_rotation_offset = 0.0
	_apply_rotation_offset()
	var saved_sprite_variant := int(state["sprite_variant"])
	if sprite_variant != saved_sprite_variant:
		sprite_variant = saved_sprite_variant


func _apply_rotation_offset() -> void:
	var sprite := get_node_or_null("Sprite2D") as Sprite2D
	if sprite != null:
		sprite.rotation = _sprite_base_rotation + _rotation_offset

	var meteorite_1_hitbox := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if meteorite_1_hitbox != null:
		meteorite_1_hitbox.rotation = _meteorite_1_base_rotation + _rotation_offset

	var meteorite_2_hitbox := get_node_or_null("CollisionShape2D2") as CollisionShape2D
	if meteorite_2_hitbox != null:
		meteorite_2_hitbox.rotation = _meteorite_2_base_rotation + _rotation_offset


func _update_sprite_variant() -> void:
	var sprite := get_node_or_null("Sprite2D") as Sprite2D
	if sprite != null:
		sprite.texture = METEORITE_TEXTURES[sprite_variant]

	var meteorite_1_hitbox := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if meteorite_1_hitbox != null:
		meteorite_1_hitbox.disabled = sprite_variant != SpriteVariant.METEORITE_1

	var meteorite_2_hitbox := get_node_or_null("CollisionShape2D2") as CollisionShape2D
	if meteorite_2_hitbox != null:
		meteorite_2_hitbox.disabled = sprite_variant != SpriteVariant.METEORITE_2
