extends Control

@onready var menu = $Menu
@onready var settings_panel = $SettingsPanel
@onready var volume_slider = $SettingsPanel/VBox/VolumeSlider
@onready var fullscreen_check = $SettingsPanel/VBox/FullscreenCheck

func _ready():
	settings_panel.hide()
	volume_slider.value = db_to_linear(AudioServer.get_bus_volume_db(0))
	fullscreen_check.button_pressed = \
		DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN

	# În browser nu se poate închide jocul, deci ascundem Leave
	if OS.has_feature("web"):
		$Menu/LeaveButton.hide()

	$Menu/GameButton.pressed.connect(_on_game_pressed)
	$Menu/SettingsButton.pressed.connect(_on_settings_pressed)
	$Menu/LeaveButton.pressed.connect(_on_leave_pressed)
	$SettingsPanel/VBox/BackButton.pressed.connect(_on_back_pressed)
	volume_slider.value_changed.connect(_on_volume_changed)
	fullscreen_check.toggled.connect(_on_fullscreen_toggled)

	$Menu/GameButton.grab_focus()

func _on_game_pressed():
	get_tree().change_scene_to_file("res://slot_select.tscn")

func _on_settings_pressed():
	menu.hide()
	settings_panel.show()
	$SettingsPanel/VBox/BackButton.grab_focus()

func _on_back_pressed():
	settings_panel.hide()
	menu.show()
	$Menu/GameButton.grab_focus()

func _on_leave_pressed():
	get_tree().quit()

func _on_volume_changed(value):
	AudioServer.set_bus_mute(0, value <= 0.001)
	AudioServer.set_bus_volume_db(0, linear_to_db(max(value, 0.001)))

func _on_fullscreen_toggled(on):
	if on:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
