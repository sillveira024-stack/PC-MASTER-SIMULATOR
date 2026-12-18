extends CharacterBody3D
class_name CustomerNPC

signal reached_counter(customer: CustomerNPC)
signal customer_left(customer: CustomerNPC)

@export var customer_name := "Cliente"
@export var problem := "Meu computador está lento."
@export var service_reward := 220
var target := Vector3(0, 0, -0.5)
var state := "entering"
var speed := 1.7
var _wait := 0.0

func _ready() -> void:
    add_to_group("customers")
    var capsule := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.28
    shape.height = 1.55
    capsule.shape = shape
    capsule.position.y = 0.78
    add_child(capsule)
    var body := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = 0.28
    mesh.height = 1.55
    body.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color("#d4a17d")
    body.material_override = mat
    body.position.y = 0.78
    add_child(body)
    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.19
    head_mesh.height = 0.38
    head.mesh = head_mesh
    head.position.y = 1.65
    head.material_override = mat
    add_child(head)
    var tag := Label3D.new()
    tag.text = customer_name
    tag.position.y = 2.0
    tag.font_size = 28
    tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(tag)

func _physics_process(delta: float) -> void:
    if state == "waiting":
        _wait += delta
        return
    if state == "leaving":
        target = Vector3(0, 0, 7.5)
    var direction := target - global_position
    direction.y = 0
    if direction.length() < 0.35:
        velocity = Vector3.ZERO
        if state == "entering":
            state = "waiting"
            reached_counter.emit(self)
        elif state == "leaving":
            customer_left.emit(self)
            queue_free()
        return
    direction = direction.normalized()
    velocity.x = direction.x * speed
    velocity.z = direction.z * speed
    move_and_slide()
    if direction.length() > 0.01:
        look_at(global_position + direction, Vector3.UP)

func finish_service() -> void:
    if state == "waiting":
        state = "leaving"
