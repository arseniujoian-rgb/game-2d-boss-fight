extends Area2D

var boss_id = ""
var boss_name = "Boss"
var scene_path = ""

var player_near = false
var defeated = false
var hint_label: Label

func _ready():
	# Zona in care esti "langa" boss
	var shape = CollisionShape2D.new()
	var circle = CircleShape2D.new()
	circle.radius = 80.0
	shape.shape = circle
	add_child(shape)

	defeated = SaveManager.data.get("bosses_defeated", []).has(boss_id)

	# Numele bossului
	var name_label = Label.new()
	name_label.text = boss_name
	if defeated:
		name_label.text += " (defeated)"
	_style_label(name_label, 22)
	name_label.custom_minimum_size = Vector2(300, 30)
	name_label.position = Vector2(-150, -125)
	add_child(name_label)

	# Mesajul care apare cand esti aproape
	hint_label = Label.new()
	if _can_enter():
		hint_label.text = "Press E to fight"
	else:
		hint_label.text = "Coming soon"
	_style_label(hint_label, 20)
	hint_label.custom_minimum_size = Vector2(300, 30)
	hint_label.position = Vector2(-150, 92)
	hint_label.hide()
	add_child(hint_label)

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	queue_redraw()

func _style_label(label, size):
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 8)

func _can_enter():
	return scene_path != "" and ResourceLoader.exists(scene_path)

func _draw():
	var col = Color(1.0, 0.82, 0.2)
	if defeated:
		col = Color(0.55, 0.9, 0.55)
	draw_arc(Vector2.ZERO, 80.0, 0.0, TAU, 48, Color(1, 1, 1, 0.7), 3.0)
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 0), Vector2(-20, -50), Vector2(0, -80), Vector2(20, -50)
	]), col)

func _on_body_entered(body):
	if body.is_in_group("map_player"):
		player_near = true
		hint_label.show()

func _on_body_exited(body):
	if body.is_in_group("map_player"):
		player_near = false
		hint_label.hide()

func _unhandled_input(event):
	if not player_near:
		return
	var pressed_e = event is InputEventKey and event.pressed \
		and not event.echo and event.keycode == KEY_E
	if pressed_e or event.is_action_pressed("ui_accept"):
		if _can_enter():
			get_tree().change_scene_to_file(scene_path)
