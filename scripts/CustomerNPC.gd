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
var _walk_phase := 0.0
var _limbs: Dictionary = {}
var _shirt_material: StandardMaterial3D
var _skin_material: StandardMaterial3D
var _pants_material: StandardMaterial3D

func _ready() -> void:
    add_to_group("customers")
    _build_humanoid()
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.25
    shape.height = 1.72
    collision.shape = shape
    collision.position.y = 0.86
    add_child(collision)

func _material(color: Color, roughness := 0.78) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness
    return material

func _capsule(parent: Node3D, node_name: String, radius: float, height: float, material: Material, pos: Vector3) -> MeshInstance3D:
    var mesh_node := MeshInstance3D.new()
    mesh_node.name = node_name
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = height
    mesh_node.mesh = mesh
    mesh_node.material_override = material
    mesh_node.position = pos
    parent.add_child(mesh_node)
    return mesh_node

func _build_humanoid() -> void:
    var shirts := [Color("#2475a8"), Color("#8b3d9e"), Color("#287b62"), Color("#b65c32"), Color("#384c83")]
    var skins := [Color("#f0c6a0"), Color("#c9916c"), Color("#9b674e"), Color("#e0ad83")]
    _shirt_material = _material(shirts[randi() % shirts.size()])
    _skin_material = _material(skins[randi() % skins.size()])
    _pants_material = _material(Color("#20283a"))
    var shoes := _material(Color("#10131c"))
    var hair := _material(Color("#29202a"))
    _capsule(self, "Torso", 0.29, 0.78, _shirt_material, Vector3(0, 1.02, 0))
    _capsule(self, "Pescoço", 0.095, 0.2, _skin_material, Vector3(0, 1.49, 0))
    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.205
    head_mesh.height = 0.42
    head.mesh = head_mesh
    head.material_override = _skin_material
    head.position = Vector3(0, 1.73, 0)
    add_child(head)
    var hair_mesh := MeshInstance3D.new()
    var hair_shape := SphereMesh.new()
    hair_shape.radius = 0.21
    hair_shape.height = 0.18
    hair_mesh.mesh = hair_shape
    hair_mesh.material_override = hair
    hair_mesh.position = Vector3(0, 1.88, -0.015)
    add_child(hair_mesh)
    for side in [-1.0, 1.0]:
        var arm := Node3D.new()
        arm.position = Vector3(side * 0.34, 1.31, 0)
        add_child(arm)
        _capsule(arm, "Braço", 0.105, 0.66, _shirt_material, Vector3(0, -0.28, 0))
        _capsule(arm, "Mão", 0.085, 0.18, _skin_material, Vector3(0, -0.62, 0))
        _limbs["arm_l" if side < 0 else "arm_r"] = arm
        var leg := Node3D.new()
        leg.position = Vector3(side * 0.14, 0.66, 0)
        add_child(leg)
        _capsule(leg, "Perna", 0.13, 0.72, _pants_material, Vector3(0, -0.27, 0))
        var shoe := MeshInstance3D.new()
        var shoe_mesh := BoxMesh.new()
        shoe_mesh.size = Vector3(0.22, 0.12, 0.34)
        shoe.mesh = shoe_mesh
        shoe.material_override = shoes
        shoe.position = Vector3(0, -0.61, -0.07)
        leg.add_child(shoe)
        _limbs["leg_l" if side < 0 else "leg_r"] = leg
    for side in [-1.0, 1.0]:
        var eye := MeshInstance3D.new()
        var eye_mesh := SphereMesh.new()
        eye_mesh.radius = 0.025
        eye_mesh.height = 0.05
        eye.mesh = eye_mesh
        eye.material_override = _material(Color("#17151a"))
        eye.position = Vector3(side * 0.075, 1.76, -0.18)
        add_child(eye)
    var tag := Label3D.new()
    tag.text = customer_name
    tag.position.y = 2.15
    tag.font_size = 26
    tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    tag.modulate = Color("#eaf7ff")
    add_child(tag)

func _physics_process(delta: float) -> void:
    if state == "waiting":
        _animate_idle(delta)
        return
    if state == "leaving":
        target = Vector3(0, 0, 7.5)
    var direction := target - global_position
    direction.y = 0
    if direction.length() < 0.35:
        velocity = Vector3.ZERO
        _animate_idle(delta)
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
    look_at(global_position + direction, Vector3.UP)
    _walk_phase += delta * speed * 5.5
    _animate_walk()

func _animate_walk() -> void:
    var swing := sin(_walk_phase) * 0.48
    _limbs["leg_l"].rotation.x = swing
    _limbs["leg_r"].rotation.x = -swing
    _limbs["arm_l"].rotation.x = -swing * 0.65
    _limbs["arm_r"].rotation.x = swing * 0.65

func _animate_idle(delta: float) -> void:
    for key in ["leg_l", "leg_r", "arm_l", "arm_r"]:
        if _limbs.has(key):
            _limbs[key].rotation.x = move_toward(_limbs[key].rotation.x, 0.0, delta * 2.2)

func finish_service() -> void:
    if state == "waiting":
        state = "leaving"
