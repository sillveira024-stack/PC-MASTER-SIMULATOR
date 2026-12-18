extends CharacterBody3D
class_name StaffNPC

@export var employee_name := "Técnico"
var home_position := Vector3.ZERO
var _limbs: Dictionary = {}
var _phase := 0.0

func _material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.82
    return material

func _capsule(parent: Node3D, radius: float, height: float, material: Material, pos: Vector3) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = height
    node.mesh = mesh
    node.material_override = material
    node.position = pos
    parent.add_child(node)
    return node

func _ready() -> void:
    add_to_group("shop_staff")
    var uniform := _material(Color("#202b55"))
    var skin := _material(Color("#bd8d70"))
    var pants := _material(Color("#18202d"))
    var shoes := _material(Color("#090d16"))
    _capsule(self, 0.28, 0.78, uniform, Vector3(0, 1.02, 0))
    _capsule(self, 0.09, 0.2, skin, Vector3(0, 1.49, 0))
    _capsule(self, 0.19, 0.38, skin, Vector3(0, 1.73, 0))
    for side in [-1.0, 1.0]:
        var arm := Node3D.new()
        arm.position = Vector3(side * 0.33, 1.3, 0)
        add_child(arm)
        _capsule(arm, 0.095, 0.62, uniform, Vector3(0, -0.27, 0))
        _capsule(arm, 0.075, 0.16, skin, Vector3(0, -0.59, 0))
        _limbs["arm_l" if side < 0 else "arm_r"] = arm
        var leg := Node3D.new()
        leg.position = Vector3(side * 0.14, 0.66, 0)
        add_child(leg)
        _capsule(leg, 0.12, 0.7, pants, Vector3(0, -0.26, 0))
        var shoe := MeshInstance3D.new()
        var shoe_mesh := BoxMesh.new()
        shoe_mesh.size = Vector3(0.2, 0.11, 0.3)
        shoe.mesh = shoe_mesh
        shoe.material_override = shoes
        shoe.position = Vector3(0, -0.6, -0.06)
        leg.add_child(shoe)
        _limbs["leg_l" if side < 0 else "leg_r"] = leg
    var name_tag := Label3D.new()
    name_tag.text = employee_name + " • Técnico"
    name_tag.position.y = 2.15
    name_tag.font_size = 24
    name_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    name_tag.modulate = Color("#b8f2ff")
    add_child(name_tag)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.24
    shape.height = 1.7
    collision.shape = shape
    collision.position.y = 0.85
    add_child(collision)

func _physics_process(delta: float) -> void:
    var offset := home_position - global_position
    offset.y = 0
    if offset.length() > 0.12:
        var direction := offset.normalized()
        velocity.x = direction.x * 1.1
        velocity.z = direction.z * 1.1
        _phase += delta * 5.0
        var swing := sin(_phase) * 0.38
        _limbs["leg_l"].rotation.x = swing
        _limbs["leg_r"].rotation.x = -swing
        _limbs["arm_l"].rotation.x = -swing * 0.6
        _limbs["arm_r"].rotation.x = swing * 0.6
        look_at(global_position + direction, Vector3.UP)
    else:
        velocity.x = move_toward(velocity.x, 0.0, 5.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, 5.0 * delta)
        _phase += delta * 1.8
        _limbs["arm_l"].rotation.x = sin(_phase) * 0.06
        _limbs["arm_r"].rotation.x = -0.25 + sin(_phase * 0.7) * 0.08
        _limbs["leg_l"].rotation.x = move_toward(_limbs["leg_l"].rotation.x, 0.0, delta * 2.0)
        _limbs["leg_r"].rotation.x = move_toward(_limbs["leg_r"].rotation.x, 0.0, delta * 2.0)
    move_and_slide()
