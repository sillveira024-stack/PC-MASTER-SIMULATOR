extends Node3D

const PartSceneScript = preload("res://scripts/ComponentPart.gd")
const CustomerScript = preload("res://scripts/CustomerNPC.gd")
var materials: Dictionary = {}

func _ready() -> void:
    _make_materials()
    _build_shop()

func _mat(key: String, color: Color, metallic := 0.0, emission := false) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.metallic = metallic
    m.roughness = 0.68
    if emission:
        m.emission_enabled = true
        m.emission = color * 0.55
    materials[key] = m
    return m

func _make_materials() -> void:
    _mat("floor", Color("#303443"))
    _mat("wall", Color("#171b2b"))
    _mat("black", Color("#080b16"), 0.35)
    _mat("cyan", Color("#00cfff"), 0.25, true)
    _mat("purple", Color("#9b35ff"), 0.2, true)
    _mat("wood", Color("#68452f"))
    _mat("screen", Color("#0759c9"), 0.0, true)
    _mat("white", Color("#c9d2e5"))
    _mat("glass", Color(0.12, 0.35, 0.55, 0.35), 0.65)

func _box(parent: Node3D, label: String, pos: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
    var mesh := BoxMesh.new()
    mesh.size = size
    var item := MeshInstance3D.new()
    item.name = label
    item.mesh = mesh
    item.position = pos
    item.material_override = material
    parent.add_child(item)
    return item

func _build_shop() -> void:
    _box(self, "Piso", Vector3(0, -0.12, 0), Vector3(18, 0.24, 16), materials.floor)
    var floor_body := StaticBody3D.new()
    var floor_collision := CollisionShape3D.new()
    var floor_shape := BoxShape3D.new()
    floor_shape.size = Vector3(18, 0.24, 16)
    floor_collision.shape = floor_shape
    floor_collision.position = Vector3(0, -0.12, 0)
    floor_body.add_child(floor_collision)
    add_child(floor_body)

    _box(self, "Parede fundo", Vector3(0, 2.1, -8), Vector3(18, 4.2, .25), materials.wall)
    _box(self, "Parede esquerda", Vector3(-9, 2.1, 0), Vector3(.25, 4.2, 16), materials.wall)
    _box(self, "Parede direita", Vector3(9, 2.1, 0), Vector3(.25, 4.2, 16), materials.wall)
    _box(self, "Teto", Vector3(0, 4.25, 0), Vector3(18, .2, 16), materials.black)
    _box(self, "Balcão", Vector3(0, .62, -1.5), Vector3(5.8, 1.2, 1.1), materials.black)
    _box(self, "Tampo balcão", Vector3(0, 1.26, -1.5), Vector3(6, .12, 1.25), materials.white)
    _box(self, "Painel neon", Vector3(0, 3.35, -7.82), Vector3(6.5, .08, .12), materials.cyan)
    _box(self, "Sala de testes vidro", Vector3(6.7, 1.55, -3.6), Vector3(.12, 3.1, 5.5), materials.glass)

    for i in range(3):
        var x := -5.4 + float(i) * 5.4
        _box(self, "Bancada %d" % (i + 1), Vector3(x, .65, 4.1), Vector3(3.8, 1.3, 1.5), materials.wood)
        _box(self, "Tapete bancada %d" % i, Vector3(x, 1.32, 4.1), Vector3(3.65, .05, 1.35), materials.black)
        _make_pc(Vector3(x, 1.38, 3.85), i)
        if i == 1:
            _make_parts(x)

    for row in range(3):
        var y := 1.0 + float(row) * 1.0
        _box(self, "Prateleira estoque %d" % row, Vector3(-7.8, y, -3.8), Vector3(1.7, .12, 5.2), materials.wood)
        for n in range(4):
            _box(self, "Caixa estoque", Vector3(-8.0 + float(n) * .38, y + .27, -5.5 + float(n % 2) * 1.2), Vector3(.28, .42, .5), materials.purple if n % 2 == 0 else materials.cyan)

    _box(self, "Escritorio", Vector3(6.7, .6, 4.8), Vector3(3.2, 1.2, 1.2), materials.wood)
    _box(self, "Sala de espera sofa", Vector3(6.8, .45, -6.0), Vector3(3.2, .9, 1.0), materials.purple)
    _box(self, "Monitor sala teste", Vector3(6.7, 2.2, -3.6), Vector3(1.0, .7, .08), materials.screen)

    var env := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color("#090d20")
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color("#a7b7ff")
    environment.ambient_light_energy = .65
    env.environment = environment
    add_child(env)
    var light := DirectionalLight3D.new()
    light.rotation_degrees = Vector3(-55, -25, 0)
    light.light_energy = .8
    light.shadow_enabled = false
    add_child(light)
    for p in [Vector3(-5, 3.6, 0), Vector3(0, 3.6, 0), Vector3(5, 3.6, 0)]:
        var lamp := OmniLight3D.new()
        lamp.position = p
        lamp.light_color = Color("#8b83ff")
        lamp.light_energy = .65
        lamp.omni_range = 6.0
        lamp.shadow_enabled = false
        add_child(lamp)

func _make_parts(x: float) -> void:
    var specs: Array[Dictionary] = [
        {"id":"ram", "name":"RAM DDR5 16 GB", "price":340, "socket":"DDR5", "offset":Vector2(-1.2, 0.0)},
        {"id":"storage", "name":"SSD NVMe 1 TB", "price":420, "socket":"M.2", "offset":Vector2(-0.4, 0.0)},
        {"id":"cpu", "name":"Processador CoreNova 5", "price":850, "socket":"AM5", "offset":Vector2(0.4, 0.0)},
        {"id":"gpu", "name":"Placa de vídeo Vortex", "price":1450, "socket":"PCIe", "offset":Vector2(1.2, 0.0)},
        {"id":"motherboard", "name":"Placa-mãe B650", "price":720, "socket":"AM5", "offset":Vector2(-0.65, 0.62)},
        {"id":"psu", "name":"Fonte ATX 650 W", "price":390, "socket":"ATX", "offset":Vector2(0.65, 0.62)}
    ]
    for spec in specs:
        var part: ComponentPart = PartSceneScript.new()
        part.part_id = str(spec.id)
        part.display_name = str(spec.name)
        part.price = int(spec.price)
        part.compatible_socket = str(spec.socket)
        var offset: Vector2 = spec.offset
        part.position = Vector3(x + offset.x, 1.52, 4.15 + offset.y)
        add_child(part)

func _make_pc(pos: Vector3, index: int) -> void:
    _box(self, "Gabinete demo %d" % index, pos + Vector3(0, .65, 0), Vector3(.75, 1.25, .7), materials.black)
    _box(self, "Janela gabinete", pos + Vector3(0, .68, .356), Vector3(.56, .85, .025), materials.cyan if index % 2 == 0 else materials.purple)
    _box(self, "Monitor", pos + Vector3(0, 1.55, -.55), Vector3(1.15, .72, .08), materials.black)
    _box(self, "Tela monitor", pos + Vector3(0, 1.56, -.495), Vector3(1.02, .59, .018), materials.screen)
    _box(self, "Base monitor", pos + Vector3(0, 1.05, -.55), Vector3(.12, .18, .12), materials.white)

func add_workbench(index: int) -> void:
    var side := -1.0 if index % 2 == 0 else 1.0
    var x := side * (6.0 + float(index / 2) * 1.4)
    var z := 1.0 - float(index / 2) * 2.0
    _box(self, "Bancada expansão %d" % index, Vector3(x, .65, z), Vector3(2.8, 1.3, 1.25), materials.wood)
    _box(self, "Tapete bancada extra", Vector3(x, 1.32, z), Vector3(2.65, .05, 1.1), materials.black)
    _make_pc(Vector3(x, 1.38, z - .25), index + 10)
