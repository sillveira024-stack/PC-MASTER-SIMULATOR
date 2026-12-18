extends Area3D
class_name ComponentPart

signal part_toggled(part_id: String, installed_now: bool, part_name: String, socket: String, price_value: int)

@export var part_id := "ram_8"
@export var display_name := "Memória RAM 8 GB"
@export var price := 180
@export var compatible_socket := "DDR4"
var installed := true
var selected := false
var _mesh: MeshInstance3D
var _label: Label3D

func _ready() -> void:
    add_to_group("computer_parts")
    var shape := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = Vector3(0.42, 0.18, 0.34)
    shape.shape = box
    add_child(shape)
    _mesh = MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = Vector3(0.42, 0.18, 0.34)
    _mesh.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color("#00cfff")
    mat.metallic = 0.45
    mat.emission_enabled = true
    mat.emission = Color("#005b88")
    _mesh.material_override = mat
    add_child(_mesh)
    _label = Label3D.new()
    _label.text = display_name
    _label.font_size = 28
    _label.position.y = 0.28
    _label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(_label)

func toggle_install() -> String:
    installed = not installed
    visible = true
    monitoring = true
    if is_instance_valid(_mesh):
        var visual_material := _mesh.material_override as StandardMaterial3D
        visual_material.albedo_color = Color("#00cfff") if installed else Color("#555b70")
    if is_instance_valid(_label):
        _label.text = display_name if installed else display_name + " [REMOVIDO]"
    part_toggled.emit(part_id, installed, display_name, compatible_socket, price)
    return (display_name + " removida.") if not installed else (display_name + " instalada.")
