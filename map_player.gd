extends CharacterBody2D

const SPEED = 300.0
const MAP_SIZE = Vector2(2048, 2048)
const MARGIN = Vector2(50, 70)
const FRAME_SIZE = 128
const SPRITE_SCALE = 0.8

var blocked_zones = []
var sprite: AnimatedSprite2D

func _ready():
	add_to_group("map_player")

	# Coliziune (necesara ca locurile de boss sa te detecteze)
	var shape = CollisionShape2D.new()
	var circle = CircleShape2D.new()
	circle.radius = 18.0
	shape.shape = circle
	shape.position = Vector2(0, -18)
	add_child(shape)

	# Sprite-ul, cu animatiile construite din sprite sheet-urile tale
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = _make_frames()
	sprite.scale = Vector2(SPRITE_SCALE, SPRITE_SCALE)
	sprite.position = Vector2(0, -60 * SPRITE_SCALE)
	add_child(sprite)
	sprite.play("idle")

	# Camera care urmareste personajul si ramane in harta
	var cam = Camera2D.new()
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 8.0
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = int(MAP_SIZE.x)
	cam.limit_bottom = int(MAP_SIZE.y)
	add_child(cam)

func _make_frames():
	var frames = SpriteFrames.new()
	if frames.has_animation("default"):
		frames.remove_animation("default")
	_add_anim(frames, "run", "res://Running.png", 12, 16.0)
	_add_anim(frames, "idle", "res://Walking.png", 1, 1.0)
	return frames

func _add_anim(frames, anim_name, path, count, fps):
	var tex = load(path)
	if tex == null:
		push_warning("Lipseste " + path)
		return
	frames.add_animation(anim_name)
	frames.set_animation_loop(anim_name, true)
	frames.set_animation_speed(anim_name, fps)
	for i in range(count):
		var atlas = AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = Rect2(i * FRAME_SIZE, 0, FRAME_SIZE, FRAME_SIZE)
		frames.add_frame(anim_name, atlas)

func _physics_process(_delta):
	var dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = dir * SPEED

	if dir.x != 0:
		sprite.flip_h = dir.x < 0

	var wanted = "idle"
	if dir != Vector2.ZERO:
		wanted = "run"
	if sprite.animation != wanted:
		sprite.play(wanted)

	var old = position
	move_and_slide()
	position = position.clamp(MARGIN, MAP_SIZE - MARGIN)

	# Nu intra in zonele blocate (marea); aluneca pe margine
	if _is_blocked(position):
		var try_x = Vector2(position.x, old.y)
		var try_y = Vector2(old.x, position.y)
		if not _is_blocked(try_x):
			position = try_x
		elif not _is_blocked(try_y):
			position = try_y
		else:
			position = old

func _is_blocked(pos):
	for poly in blocked_zones:
		if Geometry2D.is_point_in_polygon(pos, poly):
			return true
	return false
