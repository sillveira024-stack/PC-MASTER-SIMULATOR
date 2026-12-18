extends Node3D

const ShopWorld = preload("res://scripts/ShopWorld.gd")
const PlayerController = preload("res://scripts/PlayerController.gd")
const CustomerScript = preload("res://scripts/CustomerNPC.gd")
const AssemblyScript = preload("res://scripts/ComputerAssembly.gd")
const ProgressScript = preload("res://scripts/GameProgress.gd")
const StaffScript = preload("res://scripts/StaffNPC.gd")

var ui: CanvasLayer
var player: CharacterBody3D
var world: Node3D
var progress: GameProgress
var assembly: ComputerAssembly
var status_label: Label
var message_label: Label
var current_customer: CustomerNPC
var in_game := false
var sound_player: AudioStreamPlayer
var catalog_index := 0

func _ready() -> void:
    progress = ProgressScript.new()
    add_child(progress)
    assembly = AssemblyScript.new()
    add_child(assembly)
    _show_menu()

func _style_button(button: Button, color := Color("#762cff")) -> void:
    button.custom_minimum_size = Vector2(205, 48)
    var normal := StyleBoxFlat.new()
    normal.bg_color = color
    normal.corner_radius_top_left = 10
    normal.corner_radius_top_right = 10
    normal.corner_radius_bottom_left = 10
    normal.corner_radius_bottom_right = 10
    button.add_theme_stylebox_override("normal", normal)
    button.add_theme_color_override("font_color", Color.WHITE)
    button.add_theme_font_size_override("font_size", 17)

func _clear_ui() -> void:
    if is_instance_valid(ui):
        ui.queue_free()
    ui = CanvasLayer.new()
    add_child(ui)

func _show_menu() -> void:
    _clear_ui()
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    ui.add_child(root)
    var bg := ColorRect.new()
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    bg.color = Color("#07091f")
    root.add_child(bg)
    var center := VBoxContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    center.position = Vector2(-230, -250)
    center.size = Vector2(460, 500)
    center.add_theme_constant_override("separation", 14)
    root.add_child(center)
    var logo := TextureRect.new()
    logo.texture = load("res://assets/studio_mark.svg")
    logo.custom_minimum_size = Vector2(120, 120)
    logo.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
    logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    center.add_child(logo)
    var studio := Label.new()
    studio.text = "TOMÁS ESTÚDIO"
    studio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    studio.add_theme_color_override("font_color", Color("#00d9ff"))
    studio.add_theme_font_size_override("font_size", 20)
    center.add_child(studio)
    var title := Label.new()
    title.text = "PC MASTER\nSIMULATOR"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_color_override("font_color", Color.WHITE)
    title.add_theme_font_size_override("font_size", 38)
    center.add_child(title)
    var tagline := Label.new()
    tagline.text = "CONSERTE  •  MONTE  •  EVOLUA"
    tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    tagline.add_theme_color_override("font_color", Color("#c58aff"))
    center.add_child(tagline)
    _add_menu_button(center, "JOGAR", _start_game, Color("#702cff"))
    _add_menu_button(center, "CONFIGURAÇÕES", _show_settings, Color("#123a65"))
    var credits := Label.new()
    credits.text = "Simulador 3D original • Versão de desenvolvimento"
    credits.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    credits.add_theme_color_override("font_color", Color("#9ba5c8"))
    center.add_child(credits)

func _add_menu_button(parent: Node, text_value: String, callback: Callable, color: Color) -> void:
    var button := Button.new()
    button.text = text_value
    _style_button(button, color)
    button.pressed.connect(callback)
    parent.add_child(button)

func _show_settings() -> void:
    _show_message("CONFIGURAÇÕES", "Renderização GL Compatibility para Android.\nControles: direcional esquerdo para andar e arraste à direita para olhar.")

func _start_game() -> void:
    if in_game:
        return
    in_game = true
    world = ShopWorld.new()
    world.name = "ShopWorld"
    add_child(world)
    for part_node in get_tree().get_nodes_in_group("computer_parts"):
        if part_node.has_signal("part_toggled"):
            part_node.connect("part_toggled", Callable(self, "_on_part_toggled"))
    player = PlayerController.new()
    player.position = Vector3(0, 0.05, 6.2)
    add_child(player)
    sound_player = AudioStreamPlayer.new()
    add_child(sound_player)
    _show_game_hud()
    _spawn_customer()

func _show_game_hud() -> void:
    _clear_ui()
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    ui.add_child(root)
    var top := PanelContainer.new()
    top.position = Vector2(12, 10)
    top.custom_minimum_size = Vector2(380, 82)
    root.add_child(top)
    var info := VBoxContainer.new()
    top.add_child(info)
    var shop := Label.new()
    shop.text = str(progress.data.shop_name) + "  |  TOMÁS ESTÚDIO"
    info.add_child(shop)
    status_label = Label.new()
    info.add_child(status_label)
    _refresh_status()
    message_label = Label.new()
    message_label.text = "Bem-vindo! Receba um cliente para começar."
    message_label.position = Vector2(14, 102)
    message_label.add_theme_color_override("font_color", Color("#7deaff"))
    root.add_child(message_label)

    var actions := VBoxContainer.new()
    actions.set_anchors_preset(Control.PRESET_TOP_RIGHT)
    actions.position = Vector2(-225, 105)
    actions.add_theme_constant_override("separation", 6)
    root.add_child(actions)
    _add_hud_button(actions, "CLIENTE", _spawn_customer)
    _add_hud_button(actions, "CATÁLOGO", _open_catalog)
    _add_hud_button(actions, "PESQUISAR", _research)
    _add_hud_button(actions, "CONTRATAR", _hire)
    _add_hud_button(actions, "EXPANDIR", _expand)
    _add_hud_button(actions, "TESTAR PC", _run_test)
    _add_hud_button(actions, "MENU", _return_menu)

    var interact := Button.new()
    interact.text = "INTERAGIR / CONSERTAR"
    interact.custom_minimum_size = Vector2(220, 58)
    interact.position = Vector2(-245, -90)
    interact.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
    interact.pressed.connect(_interact)
    root.add_child(interact)
    _add_touch_pad(root)

func _add_hud_button(parent: Node, text_value: String, callback: Callable) -> void:
    var button := Button.new()
    button.text = text_value
    button.custom_minimum_size = Vector2(190, 40)
    button.pressed.connect(callback)
    parent.add_child(button)

func _make_move_button(label_text: String, action: String) -> Button:
    var button := Button.new()
    button.text = label_text
    button.custom_minimum_size = Vector2(58, 54)
    button.add_theme_font_size_override("font_size", 22)
    button.button_down.connect(func(): Input.action_press(action))
    button.button_up.connect(func(): Input.action_release(action))
    return button

func _add_touch_pad(root: Control) -> void:
    var pad := VBoxContainer.new()
    pad.position = Vector2(18, -185)
    pad.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    pad.add_child(_make_move_button("▲", "move_forward"))
    var row := HBoxContainer.new()
    row.add_child(_make_move_button("◀", "move_left"))
    row.add_child(_make_move_button("▼", "move_back"))
    row.add_child(_make_move_button("▶", "move_right"))
    pad.add_child(row)
    root.add_child(pad)

func _spawn_customer() -> void:
    if not in_game or (is_instance_valid(current_customer) and current_customer.state != "leaving"):
        _set_message("Já existe um cliente sendo atendido.")
        return
    var npc: CustomerNPC = CustomerScript.new()
    npc.customer_name = ["Lucas", "Marina", "Rafael", "Beatriz", "Enzo", "Camila"].pick_random()
    npc.problem = ["Meu PC está lento.", "O computador não liga.", "Preciso trocar a memória.", "Meu PC está superaquecendo."].pick_random()
    npc.position = Vector3(0, 0, 7.2)
    npc.reached_counter.connect(_on_customer_arrived)
    world.add_child(npc)
    current_customer = npc
    _set_message("Novo cliente chegando à loja...")

func _on_customer_arrived(customer: CustomerNPC) -> void:
    _set_message(customer.customer_name + ": " + customer.problem + " Toque em INTERAGIR para receber o serviço.")

func _interact() -> void:
    if is_instance_valid(current_customer) and current_customer.state == "waiting":
        var diagnosis := assembly.run_diagnostics()
        if not bool(diagnosis.boot_ok):
            _set_message("Diagnóstico: PC não inicia. Verifique peças ausentes ou incompatíveis e use TESTAR PC após corrigir.")
            return
        progress.complete_job(float(current_customer.service_reward))
        current_customer.finish_service()
        _play_tone(880.0, 0.12)
        _set_message("Serviço concluído! Cliente pagou R$ %d." % current_customer.service_reward)
        _refresh_status()
        return
    var nearest: Node3D
    var nearest_distance := 3.2
    for node in get_tree().get_nodes_in_group("computer_parts"):
        if not node is Node3D:
            continue
        var distance := player.global_position.distance_to(node.global_position)
        if distance < nearest_distance:
            nearest = node
            nearest_distance = distance
    if is_instance_valid(nearest):
        var result: String = nearest.toggle_install()
        _set_message(result)
        _play_tone(520.0, 0.08)
    else:
        _set_message("Aproxime-se do cliente ou de uma peça na bancada.")

func _on_part_toggled(part_id: String, installed_now: bool, part_name: String, socket: String, price_value: int) -> void:
    if installed_now:
        var result := assembly.install_part(part_id, {"name": part_name, "socket": socket, "price": price_value})
        _set_message(result)
    else:
        _set_message(assembly.remove_part(part_id))

func _run_test() -> void:
    var result := assembly.run_diagnostics()
    if bool(result.boot_ok):
        _set_message("TESTE APROVADO • Sistema inicializou • Desempenho: %d%%" % int(result.score))
        _play_tone(1000.0, 0.18)
    else:
        _set_message("TESTE REPROVADO • Peças ausentes: " + ", ".join(result.missing))
        _play_tone(180.0, 0.2)

func _open_catalog() -> void:
    if progress.catalog.is_empty():
        return
    var item: Dictionary = progress.catalog[catalog_index % progress.catalog.size()]
    var text := "%s\nCategoria: %s\nPreço: R$ %d\nCompatibilidade: %s\n\nSaldo: R$ %.2f\nToque em COMPRAR para adicionar ao estoque." % [item.name, item.category, item.price, item.socket, float(progress.data.money)]
    var dialog := ConfirmationDialog.new()
    dialog.title = "CATÁLOGO DE COMPONENTES"
    dialog.dialog_text = text
    dialog.ok_button_text = "COMPRAR"
    dialog.confirmed.connect(func():
        _set_message(progress.buy_part(str(item.id)))
        _refresh_status()
    )
    ui.add_child(dialog)
    dialog.popup_centered()
    catalog_index += 1

func _research() -> void:
    _set_message(progress.research_next())
    _refresh_status()

func _hire() -> void:
    var before := int(progress.data.employees)
    var result := progress.hire_employee()
    if int(progress.data.employees) > before:
        var worker: StaffNPC = StaffScript.new()
        worker.employee_name = "Técnico %d" % int(progress.data.employees)
        worker.position = Vector3(-6.2 + float(before) * 1.2, 0.0, 2.4)
        worker.home_position = worker.position
        world.add_child(worker)
    _set_message(result)
    _refresh_status()

func _expand() -> void:
    var before := int(progress.data.stations)
    var result := progress.expand_shop()
    if int(progress.data.stations) > before:
        world.call("add_workbench", before)
    _set_message(result)
    _refresh_status()

func _refresh_status() -> void:
    if is_instance_valid(status_label):
        status_label.text = "R$ %.2f  |  Reputação %d  |  Nível %d  |  Ano %d" % [float(progress.data.money), int(progress.data.reputation), int(progress.data.level), int(progress.data.year)]

func _set_message(value: String) -> void:
    if is_instance_valid(message_label):
        message_label.text = value

func _show_message(title_value: String, body: String) -> void:
    var dialog := AcceptDialog.new()
    dialog.title = title_value
    dialog.dialog_text = body
    ui.add_child(dialog)
    dialog.popup_centered()

func _play_tone(frequency: float, duration: float) -> void:
    if not is_instance_valid(sound_player):
        return
    var wav := AudioStreamWAV.new()
    wav.format = AudioStreamWAV.FORMAT_8_BITS
    wav.mix_rate = 22050
    wav.stereo = false
    var samples := PackedByteArray()
    var count := int(22050.0 * duration)
    samples.resize(count)
    for i in range(count):
        var envelope := 1.0 - float(i) / float(count)
        var sample := 128.0 + sin(TAU * frequency * float(i) / 22050.0) * 38.0 * envelope
        samples[i] = int(clampf(sample, 0.0, 255.0))
    wav.data = samples
    sound_player.stream = wav
    sound_player.play()

func _return_menu() -> void:
    if is_instance_valid(player):
        player.queue_free()
    if is_instance_valid(world):
        world.queue_free()
    if is_instance_valid(sound_player):
        sound_player.queue_free()
    current_customer = null
    in_game = false
    _show_menu()
