extends Control

@onready var slots_box = $Slots

var play_buttons = []
var delete_buttons = []
var confirm_dialog
var slot_to_delete = 0

func _ready():
	for i in range(1, SaveManager.SLOT_COUNT + 1):
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)

		var play = Button.new()
		play.custom_minimum_size = Vector2(440, 64)
		play.add_theme_font_size_override("font_size", 26)
		play.pressed.connect(_on_slot_pressed.bind(i))
		row.add_child(play)

		var del = Button.new()
		del.text = "Delete"
		del.custom_minimum_size = Vector2(120, 64)
		del.add_theme_font_size_override("font_size", 22)
		del.pressed.connect(_on_delete_pressed.bind(i))
		row.add_child(del)

		slots_box.add_child(row)
		play_buttons.append(play)
		delete_buttons.append(del)

	confirm_dialog = ConfirmationDialog.new()
	confirm_dialog.confirmed.connect(_on_delete_confirmed)
	add_child(confirm_dialog)

	$BackButton.pressed.connect(_on_back_pressed)
	refresh()
	play_buttons[0].grab_focus()

func refresh():
	for i in range(SaveManager.SLOT_COUNT):
		var slot = i + 1
		if SaveManager.slot_exists(slot):
			var d = SaveManager.read_slot(slot)
			var beaten = d.get("bosses_defeated", []).size()
			play_buttons[i].text = "Slot %d  -  Continue (bosses: %d)" % [slot, beaten]
			delete_buttons[i].disabled = false
		else:
			play_buttons[i].text = "Slot %d  -  New game" % slot
			delete_buttons[i].disabled = true

func _on_slot_pressed(slot):
	SaveManager.select_slot(slot)
	get_tree().change_scene_to_file("res://overworld.tscn")

func _on_delete_pressed(slot):
	slot_to_delete = slot
	confirm_dialog.dialog_text = "Delete save %d? This cannot be undone." % slot
	confirm_dialog.popup_centered()

func _on_delete_confirmed():
	SaveManager.delete_slot(slot_to_delete)
	refresh()

func _on_back_pressed():
	get_tree().change_scene_to_file("res://main_menu.tscn")
