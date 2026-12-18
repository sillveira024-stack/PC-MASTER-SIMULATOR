extends CharacterBody3D

@export var move_speed := 4.0
@export var look_sensitivity := 0.004
var camera: Camera3D
var pitch := 0.0
var look_touch_id := -1

func _ready() -> void:
    _setup_actions()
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

func _setup_actions() -> void:
    var keys := {
        "move_forward": KEY_W,
        "move_back": KEY_S,
        "move_left": KEY_A,
        "move_right": KEY_D
    }
    for action in keys:
        if not InputMap.has_action(action):
            InputMap.add_action(action)
        var key_event := InputEventKey.new()
        key_event.physical_keycode = keys[action]
        InputMap.action_add_event(action, key_event)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _look(event.relative)
    elif event is InputEventScreenTouch:
        if event.pressed and event.position.x > get_viewport().size.x * .42:
            look_touch_id = event.index
        elif not event.pressed and event.index == look_touch_id:
            look_touch_id = -1
    elif event is InputEventScreenDrag and event.index == look_touch_id:
        _look(event.relative)

func _look(delta: Vector2) -> void:
    rotate_y(-delta.x * look_sensitivity)
    pitch = clampf(pitch - delta.y * look_sensitivity, -1.25, 1.25)
    camera.rotation.x = pitch

func _physics_process(delta: float) -> void:
    var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var direction := (transform.basis * Vector3(input.x, 0, input.y)).normalized()
    velocity.x = direction.x * move_speed
    velocity.z = direction.z * move_speed
    if not is_on_floor():
        velocity.y -= 18.0 * delta
    else:
        velocity.y = 0
    move_and_slide()
