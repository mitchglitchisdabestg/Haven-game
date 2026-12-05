extends Control

const MAIN_MENU_SCENE_PATH := "res://Scenes/Main menu/main_menu.tscn"
const LEVEL_SELECT_SCENE_PATH := "res://Scenes/Main menu/LevelSelect.tscn"
const CREDITS_SCROLL_SPEED := 45.0
const WIN_MUSIC_STREAM: AudioStream = preload("res://Resources/Sound/Music/Zorb acesend 4(Win music).mp3")

enum PostCreditsAction { NONE, MAIN_MENU, LEVEL_SELECT, QUIT }

@onready var end_screen: TextureRect = $EndScreen
@onready var epilogue_text: Label = $EpilogueCenter/EpilogueText
@onready var credits_viewport: Control = $CreditsViewport
@onready var credits_roll: VBoxContainer = $CreditsViewport/CreditsRoll
@onready var post_credits_actions: CenterContainer = $PostCreditsActions
@onready var main_menu_button: Button = $PostCreditsActions/VBoxContainer/MainMenuButton
@onready var level_select_button: Button = $PostCreditsActions/VBoxContainer/LevelSelectButton
@onready var quit_button: Button = $PostCreditsActions/VBoxContainer/QuitButton
@onready var completion_screen: Control = $CompletionScreen
@onready var completion_stats: Label = $CompletionScreen/CenterContainer/VBoxContainer/Stats
@onready var continue_button: Button = $CompletionScreen/CenterContainer/VBoxContainer/ContinueButton

var _completion_stats: Dictionary
var _pending_action: PostCreditsAction = PostCreditsAction.NONE


func _ready() -> void:
	Constants.set_music_stream(WIN_MUSIC_STREAM)
	_completion_stats = Constants.space_completion_stats.duplicate(true)
	Constants.space_completion_stats.clear()
	end_screen.modulate.a = 0.0
	epilogue_text.visible = false
	epilogue_text.modulate.a = 0.0
	credits_viewport.visible = false
	post_credits_actions.visible = false
	completion_screen.visible = false
	main_menu_button.pressed.connect(_select_main_menu)
	level_select_button.pressed.connect(_select_level_select)
	quit_button.pressed.connect(_select_quit)
	continue_button.pressed.connect(_perform_pending_action)
	_play_ending_sequence()


func _play_ending_sequence() -> void:
	var tween := create_tween()
	tween.tween_property(end_screen, "modulate:a", 1.0, 2.0)
	tween.tween_interval(1.0)
	tween.tween_callback(_show_epilogue)
	tween.tween_property(epilogue_text, "modulate:a", 1.0, 0.5)
	tween.tween_interval(3.0)
	tween.tween_callback(_start_credits_roll)


func _show_epilogue() -> void:
	epilogue_text.visible = true


func _start_credits_roll() -> void:
	epilogue_text.visible = false
	credits_viewport.visible = true
	await get_tree().process_frame

	var viewport_size := credits_viewport.size
	credits_roll.position = Vector2(0.0, viewport_size.y)
	credits_roll.size = Vector2(
		viewport_size.x,
		credits_roll.get_combined_minimum_size().y
	)
	await get_tree().process_frame

	var scroll_distance := viewport_size.y + credits_roll.size.y
	var scroll_duration := scroll_distance / CREDITS_SCROLL_SPEED
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_LINEAR)
	tween.tween_property(credits_roll, "position:y", -credits_roll.size.y, scroll_duration)
	tween.finished.connect(_show_post_credits_actions)


func _show_post_credits_actions() -> void:
	post_credits_actions.visible = true
	main_menu_button.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if post_credits_actions.visible:
			_select_main_menu()
		get_viewport().set_input_as_handled()


func _select_main_menu() -> void:
	_show_completion_screen(PostCreditsAction.MAIN_MENU)


func _select_level_select() -> void:
	_show_completion_screen(PostCreditsAction.LEVEL_SELECT)


func _select_quit() -> void:
	_show_completion_screen(PostCreditsAction.QUIT)


func _show_completion_screen(action: PostCreditsAction) -> void:
	if not post_credits_actions.visible or _pending_action != PostCreditsAction.NONE:
		return

	_pending_action = action
	post_credits_actions.visible = false
	_set_completion_stats_text()
	completion_screen.visible = true
	continue_button.grab_focus()


func _set_completion_stats_text() -> void:
	var coins: Variant = _completion_stats.get("Coins")
	var helium: Variant = _completion_stats.get("Helium")
	var deaths: Variant = _completion_stats.get("Deaths")
	if typeof(coins) != TYPE_INT or typeof(helium) != TYPE_INT or typeof(deaths) != TYPE_INT:
		push_error("Space completion stats were missing or invalid when showing the completion screen.")
		completion_stats.text = "Stats unavailable"
		return

	completion_stats.text = "Stats:\nCoins: %d | Helium cans collected: %d | Deaths: %d" % [
		coins,
		helium,
		deaths
	]


func _perform_pending_action() -> void:
	match _pending_action:
		PostCreditsAction.MAIN_MENU:
			_change_scene(MAIN_MENU_SCENE_PATH)
		PostCreditsAction.LEVEL_SELECT:
			_change_scene(LEVEL_SELECT_SCENE_PATH)
		PostCreditsAction.QUIT:
			get_tree().quit()
		_:
			push_error("Cannot continue from the space completion screen without a selected action.")


func _change_scene(scene_path: String) -> void:
	var scene_change_error := get_tree().change_scene_to_file(scene_path)
	if scene_change_error != OK:
		push_error("Could not change to %s from the space completion screen: %s" % [
			scene_path,
			error_string(scene_change_error)
		])
