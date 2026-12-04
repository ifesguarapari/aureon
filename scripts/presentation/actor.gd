class_name VillageActor
extends CharacterBody2D
## IA local determinística: espera, patrulha curta e conversa.

signal footstep

@export var role: String = "carpenter"
@export var display_name: String = "Carpinteiro"
@export var is_player: bool = false
@export var speed: float = 145.0
@export var portrait: Texture2D
@export var patrol_offset := Vector2(34, 14)

var enabled := false
var talking := false
var waiting_count := 0
var home_position := Vector2.ZERO
var _origin := Vector2.ZERO
var _phase := 0.0
var _step_clock := 0.0
var _working := false

@onready var body: Sprite2D = $Body
@onready var animation: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	_origin = position
	home_position = position
	_phase = float(role.hash() % 100) / 10.0
	body.texture = portrait
	$Name.text = display_name
	$Name.visible = not is_player
	animation.play("idle")


func _physics_process(delta: float) -> void:
	if not enabled or _working:
		velocity = Vector2.ZERO
		return
	if is_player:
		velocity = Input.get_vector("move_left", "move_right", "move_up", "move_down") * speed
	else:
		_phase += delta
		var target := _origin + patrol_offset * sin(_phase * 0.25)
		velocity = (
			Vector2.ZERO if talking or waiting_count > 0 else (target - position).limit_length(18)
		)
	move_and_slide()
	if is_player:
		position = position.clamp(Vector2(75, 240), Vector2(825, 680))
	var moving := velocity.length() > 3
	if absf(velocity.x) > 1:
		body.flip_h = velocity.x < 0
	var next := "walk" if moving else "idle"
	if animation.current_animation != next:
		animation.play(next)
	if is_player and moving:
		_step_clock += delta
		if _step_clock > 0.36:
			_step_clock = 0
			footstep.emit()


func work() -> void:
	_working = true
	animation.play("work")
	await animation.animation_finished
	_working = false
	animation.play("idle")


func reset_actor(controlled: bool) -> void:
	is_player = controlled
	enabled = false
	talking = false
	waiting_count = 0
	position = home_position
	_origin = home_position
	velocity = Vector2.ZERO
	$Name.visible = true
	$Name.text = (
		("Você · " + TradeCatalog.ROLE_LABELS[role].to_lower()) if controlled else display_name
	)
	animation.play("idle")


func show_intentions(count: int, meeting_point: Vector2) -> void:
	if is_player:
		return
	if count > 0 and waiting_count == 0:
		position = meeting_point
	elif count == 0 and waiting_count > 0:
		position = home_position
		_origin = home_position
	waiting_count = count
	$Name.text = display_name + (" [%d]" % count if count > 0 else "")
