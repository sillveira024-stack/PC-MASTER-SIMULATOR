extends CharacterBody3D
class_name StaffNPC

@export var employee_name := "Técnico"
var home_position := Vector3.ZERO

func _ready() -> void:
    add_to_group("shop_staff")
    var body := MeshInstance3D.new()
    var body_mesh := CapsuleMesh.new()
    body_mesh.radius = 0.26
    body_mesh.height = 1.05
    body.mesh = body_mesh
    body.position.y = 0.68
    var uniform := StandardMaterial3D.new()
    uniform.albedo_color = Color("#202b55")
    body.material_override = uniform
    add_child(body)
    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.18
    head_mesh.height = 0.36
    head.mesh = head_mesh
    head.position.y = 1.38
    var skin := StandardMaterial3D.new()
    skin.albedo_color = Color("#bd8d70")
    head.material_override = skin
    add_child(head)
    var name_tag := Label3D.new()
    name_tag.text = employee_name + " • Técnico"
    name_tag.position.y = 1.8
    name_tag.font_size = 24
    name_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(name_tag)

func _physics_process(delta: float) -> void:
    var target := home_position
    var offset := target - global_position
    offset.y = 0
    if offset.length() > 0.12:
        velocity.x = offset.normalized().x * 1.1
        velocity.z = offset.normalized().z * 1.1
    else:
        velocity.x = move_toward(velocity.x, 0.0, 5.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, 5.0 * delta)
    move_and_slide()
