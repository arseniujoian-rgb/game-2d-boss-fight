extends Node2D

const MAP_PATH = "res://map.jpg"
const MAP_SIZE = Vector2(2048, 2048)
const SPAWN = Vector2(1020, 1010)

# Locurile de boss de pe harta. Poti schimba numele si pozitiile.
# "scene" gol (sau fisier inexistent) = apare "Coming soon".
var bosses = [
	{"id": "boss_1", "name": "Boss 1 - Castle", "pos": Vector2(545, 575), "scene": "res://arena.tscn"},
	{"id": "boss_2", "name": "Boss 2 - Forest", "pos": Vector2(1490, 560), "scene": ""},
	{"id": "boss_3", "name": "Boss 3 - Sea", "pos": Vector2(1150, 1760), "scene": ""},
]

# Zone in care nu poti intra (aproximativ marea). Apasa F3 ca sa le vezi.
var blocked_zones = [
	PackedVector2Array([
		Vector2(1484, 1389), Vector2(2048, 1367), Vector2(2048, 2048),
		Vector2(1177, 2048), Vector2(1171, 1961), Vector2(1240, 1844),
		Vector2(1367, 1791), Vector2(1463, 1717), Vector2(1516, 1612),
		Vector2(1526, 1506),
	]),
]

var show_debug = false

func _ready():
	# Fundalul (harta)
	if ResourceLoader.exists(MAP_PATH):
		var bg = Sprite2D.new()
		bg.texture = load(MAP_PATH)
		bg.centered = false
		bg.z_index = -10
		bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		add_child(bg)
	else:
		push_warning("map.jpg lipseste din folderul proiectului")
		var rect = ColorRect.new()
		rect.color = Color(0.2, 0.5, 0.25)
		rect.size = MAP_SIZE
		rect.z_index = -10
		add_child(rect)

	# Locurile de boss
	for b in bosses:
		var door = Area2D.new()
		door.set_script(load("res://boss_door.gd"))
		door.boss_id = b["id"]
		door.boss_name = b["name"]
		door.scene_path = b["scene"]
		door.position = b["pos"]
		add_child(door)

	# Personajul (adaugat ultimul, ca sa fie desenat deasupra)
	var player = CharacterBody2D.new()
	player.set_script(load("res://map_player.gd"))
	player.blocked_zones = blocked_zones
	player.position = SPAWN
	add_child(player)


func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://slot_select.tscn")
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F3:
		show_debug = not show_debug
		queue_redraw()

func _draw():
	if not show_debug:
		return
	for poly in blocked_zones:
		draw_colored_polygon(poly, Color(1, 0, 0, 0.3))
