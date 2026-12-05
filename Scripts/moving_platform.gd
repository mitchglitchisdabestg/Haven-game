extends AnimatableBody2D

@export var movement_offset: Vector2 = Vector2(300.0, 0.0)
@export_range(0.0, 1000.0, 1.0) var movement_speed: float = 100.0
@export var rotate_sprite_continuously: bool = false
@export var sprite_rotation_speed_degrees: float = 90.0

@onready var platform_sprite: Sprite2D = $Sprite2D

var _start_position: Vector2
var _movement_target: Vector2
var _moving_to_target := true


func _ready() -> void:
	_start_position = position
	_movement_target = _start_position + movement_offset


func _physics_process(delta: float) -> void:
	if movement_speed <= 0.0 or movement_offset.is_zero_approx():
		return

	var destination := _movement_target if _moving_to_target else _start_position
	position = position.move_toward(destination, movement_speed * delta)
	if position.is_equal_approx(destination):
		_moving_to_target = not _moving_to_target


func _process(delta: float) -> void:
	if rotate_sprite_continuously:
		platform_sprite.rotation += deg_to_rad(sprite_rotation_speed_degrees) * delta
