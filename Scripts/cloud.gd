extends Area2D

@onready var sprite: Sprite2D = $Sprite2D

var cloud_textures: Array = [preload("res://Resources/Images/cloud1.png"), preload("res://Resources/Images/cloud2.png")]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	sprite.texture = cloud_textures.pick_random()


func _on_body_entered(body: Node2D) -> void:
	body.jump_orb_velocity = body.jump_velocity

func _on_body_exited(body: Node2D) -> void:
	body.jump_orb_velocity = 0.0
