extends CharacterBody3D

@export var move_speed := 4.0
@export var look_sensitivity := 0.004
var camera: Camera3D
var pitch := 0.0
var touch_move := Vector2.ZERO
var look_touch_id := -1
var last_touch := Vector2.ZERO
var touch_look_delta := Vector2.ZERO

func _ready() -> void:
    var capsule := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = .32
    shape.height = 1.65
    capsule.shape = shape
    capsule.position.y = .82
    add_child(capsule)
    camera = Camera3D.new()
    camera.position = Vector3(0, 1.48, 0)
    camera.current = true
    add_child(camera)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _look(event.relative)
    elif event is InputEventScreenTouch:
        if event.pressed and event.position.x > get_viewport().size.x * .42:
            look_touch_id = event.index
            last_touch = event.position
        elif not event.pressed and event.index == look_touch_id:
            look_touch_id = -1
    elif event is InputEventScreenDrag and event.index == look_touch_id:
        _look(event.relative)

func _look(delta: Vector2) -> void:
    rotate_y(-delta.x * look_sensitivity)
    pitch = clampf(pitch - delta.y * look_sensitivity, -1.25, 1.25)
    camera.rotation.x = pitch

func set_touch_move(value: Vector2) -> void:
    touch_move = value.limit_length(1.0)

func _physics_process(_delta: float) -> void:
    var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    if touch_move.length() > 0.05:
        input = touch_move
    var direction := (transform.basis * Vector3(input.x, 0, input.y)).normalized()
    velocity.x = direction.x * move_speed
    velocity.z = direction.z * move_speed
    if not is_on_floor():
        velocity.y -= 18.0 * _delta
    else:
        velocity.y = 0
    move_and_slide()
