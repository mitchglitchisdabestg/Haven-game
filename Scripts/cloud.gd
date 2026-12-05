@tool
extends Area2D

@export var solid: bool = false:
	set(value):
		solid = value
		_update_solid_state()

@export_range(0.1, 5.0, 0.05) var minimum_random_scale: float = 0.9
@export_range(0.1, 5.0, 0.05) var maximum_random_scale: float = 2.1

@onready var sprite: Sprite2D = $Sprite2D

var cloud_textures: Array = [preload("res://Resources/Images/cloud1.png"), preload("res://Resources/Images/cloud2.png")]

func _ready() -> void:
	_update_solid_state()
	if not Engine.is_editor_hint():
		sprite.texture = cloud_textures.pick_random()
		var min_scale := minf(minimum_random_scale, maximum_random_scale)
		var max_scale := maxf(minimum_random_scale, maximum_random_scale)
		var random_scale := randf_range(min_scale, max_scale)
		scale = Vector2.ONE * random_scale

func _update_solid_state() -> void:
	await ready
	sprite.self_modulate = Color(0.6, 0.6, 0.6, 1.0) if solid else Color.WHITE

	var collision_body := get_node_or_null("StaticBody2D") as StaticBody2D
	if collision_body == null:
		return

	collision_body.collision_layer = 1 if solid else 0
	collision_body.collision_mask = 1 if solid else 0


func _on_body_entered(body: Node2D) -> void:
	if not body.has_method("crouch_anim"): return
	body.jump_orb_velocity = body.jump_velocity

func _on_body_exited(body: Node2D) -> void:
	if not body.has_method("crouch_anim"): return
	body.jump_orb_velocity = 0.0
