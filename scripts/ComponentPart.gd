extends Area3D
class_name ComponentPart

signal part_toggled(part_id: String, installed_now: bool, part_name: String, socket: String, price_value: int)

@export var part_id := "ram"
@export var display_name := "Memória RAM DDR5"
@export var price := 340
@export var compatible_socket := "DDR5"

var installed := true
var selected := false
var _visual_root: Node3D
var _label: Label3D
var _body_material: StandardMaterial3D
var _accent_material: StandardMaterial3D

func _ready() -> void:
    add_to_group("computer_parts")
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(0.65, 0.34, 0.65)
    collision.shape = shape
    add_child(collision)
    _body_material = _make_material(Color("#101a2e"), 0.35)
    _accent_material = _make_material(Color("#00cfff"), 0.25, true)
    _visual_root = Node3D.new()
    _visual_root.name = "Independent3DPart"
    add_child(_visual_root)
    _build_part_model()
    _label = Label3D.new()
    _label.text = display_name
    _label.font_size = 24
    _label.position.y = 0.48
    _label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    _label.modulate = Color("#eaf7ff")
    add_child(_label)

func _make_material(color: Color, metal := 0.0, glow := false) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.metallic = metal
    material.roughness = 0.42
    if glow:
        material.emission_enabled = true
        material.emission = color * 0.35
    return material

func _box(name_value: String, size: Vector3, pos: Vector3, material: Material) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    node.name = name_value
    var mesh := BoxMesh.new()
    mesh.size = size
    node.mesh = mesh
    node.position = pos
    node.material_override = material
    _visual_root.add_child(node)
    return node

func _build_part_model() -> void:
    match part_id:
        "ram":
            _box("PCB RAM", Vector3(0.13, 0.035, 0.58), Vector3.ZERO, _accent_material)
            for i in range(8):
                _box("Chip RAM %d" % i, Vector3(0.10, 0.055, 0.045), Vector3(0, 0.045, -0.24 + i * 0.068), _body_material)
            _box("Contatos dourados", Vector3(0.14, 0.012, 0.08), Vector3(0, -0.02, 0.25), _make_material(Color("#d8b45c"), 0.8))
        "storage":
            _box("Placa SSD M2", Vector3(0.22, 0.025, 0.68), Vector3.ZERO, _accent_material)
            _box("Controlador SSD", Vector3(0.14, 0.045, 0.17), Vector3(0, 0.035, -0.13), _body_material)
            _box("Memória NAND", Vector3(0.14, 0.035, 0.14), Vector3(0, 0.03, 0.13), _body_material)
            _box("Conector M2", Vector3(0.12, 0.018, 0.08), Vector3(0, 0, 0.36), _make_material(Color("#d8b45c"), 0.8))
        "cpu":
            _box("Substrato CPU", Vector3(0.48, 0.07, 0.48), Vector3.ZERO, _make_material(Color("#1d2433"), 0.65))
            _box("Heatspreader", Vector3(0.39, 0.035, 0.39), Vector3(0, 0.055, 0), _make_material(Color("#aab5c8"), 0.85))
        "gpu":
            _box("PCB GPU", Vector3(0.9, 0.16, 0.5), Vector3.ZERO, _body_material)
            _box("Backplate", Vector3(0.9, 0.035, 0.5), Vector3(0, 0.1, 0), _accent_material)
            for x in [-0.27, 0.27]:
                var fan := MeshInstance3D.new()
                var cylinder := CylinderMesh.new()
                cylinder.top_radius = 0.15
                cylinder.bottom_radius = 0.15
                cylinder.height = 0.025
                fan.mesh = cylinder
                fan.position = Vector3(x, 0.13, 0)
                fan.material_override = _body_material
                _visual_root.add_child(fan)
        "motherboard":
            _box("PCB placa mae", Vector3(0.9, 0.045, 0.9), Vector3.ZERO, _accent_material)
            _box("Socket CPU", Vector3(0.34, 0.055, 0.34), Vector3(0, 0.05, -0.12), _body_material)
            for x in [-0.3, 0.3]:
                _box("Slot RAM", Vector3(0.07, 0.06, 0.46), Vector3(x, 0.05, 0.16), _body_material)
        "psu":
            _box("Carcaca fonte", Vector3(0.8, 0.42, 0.65), Vector3.ZERO, _body_material)
            _box("Grade fonte", Vector3(0.45, 0.025, 0.45), Vector3(0, 0.23, 0), _accent_material)
        _:
            _box("Componente", Vector3(0.48, 0.16, 0.38), Vector3.ZERO, _accent_material)

func toggle_install() -> String:
    installed = not installed
    visible = true
    monitoring = true
    _visual_root.visible = true
    _visual_root.scale = Vector3.ONE if installed else Vector3(0.88, 0.88, 0.88)
    _label.text = display_name if installed else display_name + " [REMOVIDO]"
    _label.modulate = Color("#eaf7ff") if installed else Color("#ff9d9d")
    part_toggled.emit(part_id, installed, display_name, compatible_socket, price)
    return display_name + (" instalada." if installed else " removida.")
