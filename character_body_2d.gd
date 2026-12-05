extends CharacterBody2D

const SPEED = 250.0
const JUMP_VELOCITY = -450.0
const DASH_SPEED = 600.0
const DASH_TIME = 0.35
const LAND_TIME = 0.3
const STOP_TIME = 0.25

const ATTACK_KEYS = {
	KEY_X: "attack",
	KEY_Z: "double_strike",
	KEY_C: "energy_wave",
	KEY_V: "aerial_strike",
}
const ATTACK_TIMES = {
	"attack": 0.25,
	"double_strike": 0.35,
	"energy_wave": 0.5,
	"aerial_strike": 0.5,
}

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var facing = 1
var dashing = false
var dash_timer = 0.0
var attacking = false
var attack_anim = ""
var attack_timer = 0.0
var landing_timer = 0.0
var stop_timer = 0.0
var jumps_left = 2
var double_jumping = false
var was_on_floor = true
var prev_dir = 0.0

@onready var sprite = $AnimatedSprite2D

func anim(anim_name):
	if sprite.animation != anim_name:
		sprite.play(anim_name)

func restart(anim_name):
	sprite.play(anim_name)
	sprite.set_frame_and_progress(0, 0.0)

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SHIFT and not dashing:
			dashing = true
			dash_timer = DASH_TIME
			attacking = false
			restart("dash")
		elif ATTACK_KEYS.has(event.keycode) and not attacking and not dashing:
			attack_anim = ATTACK_KEYS[event.keycode]
			attacking = true
			attack_timer = ATTACK_TIMES[attack_anim]
			restart(attack_anim)

func _physics_process(delta):
	var dir = Input.get_axis("ui_left", "ui_right")
	if dir != 0:
		facing = sign(dir)
		sprite.flip_h = dir < 0

	# Dash
	if dashing:
		dash_timer -= delta
		velocity.x = facing * DASH_SPEED
		velocity.y = 0
		if dash_timer <= 0:
			dashing = false
		move_and_slide()
		was_on_floor = is_on_floor()
		return

	# Cronometre
	if attacking:
		attack_timer -= delta
		if attack_timer <= 0:
			attacking = false
	landing_timer = max(landing_timer - delta, 0.0)
	stop_timer = max(stop_timer - delta, 0.0)

	# Gravitație și resetare salturi
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		jumps_left = 2
		double_jumping = false

	# Salt și dublu salt
	if Input.is_action_just_pressed("ui_accept") and jumps_left > 0:
		if not is_on_floor():
			double_jumping = true
			restart("double_jump")
		velocity.y = JUMP_VELOCITY
		jumps_left -= 1

	# Mișcare orizontală
	var crouching = is_on_floor() and Input.is_action_pressed("ui_down")
	var rooted = attacking and is_on_floor() \
		and (attack_anim == "energy_wave" or attack_anim == "double_strike")
	if crouching or rooted:
		velocity.x = 0
	else:
		velocity.x = dir * SPEED

	# Frânare (te oprești din alergat)
	if is_on_floor() and dir == 0 and prev_dir != 0:
		stop_timer = STOP_TIME
	prev_dir = dir

	# Animații (în ordinea priorității)
	if attacking:
		anim(attack_anim)
	elif not is_on_floor():
		if velocity.y < 0:
			if double_jumping:
				anim("double_jump")
			else:
				anim("jump")
		else:
			double_jumping = false
			anim("fall")
	elif landing_timer > 0 and dir == 0:
		anim("land")
	elif crouching:
		anim("crouch")
	elif dir != 0:
		anim("run")
	elif stop_timer > 0:
		anim("stop")
	else:
		anim("idle")

	move_and_slide()

	# Detectare aterizare
	if is_on_floor() and not was_on_floor:
		landing_timer = LAND_TIME
		restart("land")
	was_on_floor = is_on_floor()
