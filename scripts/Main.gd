extends Node3D

const ShopWorld = preload("res://scripts/ShopWorld.gd")
const PlayerController = preload("res://scripts/PlayerController.gd")
const SaveGame = preload("res://scripts/SaveGame.gd")

var progress: Dictionary
var ui: CanvasLayer
var player: CharacterBody3D
var in_game := false
var status_label: Label

func _ready() -> void:
    progress = SaveGame.load_progress()
    _show_menu()

func _style_button(button: Button, color := Color("#762cff")) -> void:
    button.custom_minimum_size = Vector2(220, 54)
    var normal := StyleBoxFlat.new()
    normal.bg_color = color
    normal.corner_radius_top_left = 12
    normal.corner_radius_top_right = 12
    normal.corner_radius_bottom_left = 12
    normal.corner_radius_bottom_right = 12
    button.add_theme_stylebox_override("normal", normal)
    button.add_theme_color_override("font_color", Color.WHITE)
    button.add_theme_font_size_override("font_size", 19)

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
    center.position = Vector2(-230, -220)
    center.size = Vector2(460, 440)
    center.add_theme_constant_override("separation", 18)
    root.add_child(center)
    var logo := TextureRect.new()
    logo.texture = load("res://assets/studio_mark.svg")
    logo.custom_minimum_size = Vector2(130, 130)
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
    var play := Button.new()
    play.text = "JOGAR"
    _style_button(play, Color("#702cff"))
    play.pressed.connect(_start_game)
    center.add_child(play)
    var settings := Button.new()
    settings.text = "CONFIGURAÇÕES"
    _style_button(settings, Color("#123a65"))
    settings.pressed.connect(_show_settings)
    center.add_child(settings)
    var credits := Label.new()
    credits.text = "Uma experiência 3D original para Android"
    credits.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    credits.add_theme_color_override("font_color", Color("#9ba5c8"))
    center.add_child(credits)

func _show_settings() -> void:
    var dialog := AcceptDialog.new()
    dialog.title = "Configurações"
    dialog.dialog_text = "Versão inicial otimizada para celulares.\nControles: toque nos botões direcionais para andar; arraste o lado direito para olhar."
    ui.add_child(dialog)
    dialog.popup_centered()

func _start_game() -> void:
    if in_game:
        return
    in_game = true
    var world := ShopWorld.new()
    world.name = "ShopWorld"
    add_child(world)
    player = PlayerController.new()
    player.position = Vector3(0, 0.05, 6.2)
    add_child(player)
    _show_game_hud()

func _show_game_hud() -> void:
    _clear_ui()
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    ui.add_child(root)
    var top := PanelContainer.new()
    top.position = Vector2(16, 14)
    top.custom_minimum_size = Vector2(340, 78)
    root.add_child(top)
    var info := VBoxContainer.new()
    top.add_child(info)
    var shop := Label.new()
    shop.text = str(progress.get("shop_name", "TECH LAB")) + "  |  ASSISTÊNCIA"
    info.add_child(shop)
    status_label = Label.new()
    status_label.text = "Saldo: R$ %.2f   •   Reputação: %d" % [float(progress.get("money", 750.0)), int(progress.get("reputation", 0))]
    info.add_child(status_label)
    var interact := Button.new()
    interact.text = "INTERAGIR"
    interact.position = Vector2(-190, -95)
    interact.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
    interact.pressed.connect(_interact)
    root.add_child(interact)
    var back := Button.new()
    back.text = "MENU"
    back.position = Vector2(18, 105)
    back.pressed.connect(_return_menu)
    root.add_child(back)
    var hint := Label.new()
    hint.text = "Arraste o lado direito para olhar"
    hint.position = Vector2(18, -18)
    hint.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    root.add_child(hint)
    _add_touch_pad(root)

func _make_move_button(label_text: String, action: String) -> Button:
    var button := Button.new()
    button.text = label_text
    button.custom_minimum_size = Vector2(62, 58)
    button.add_theme_font_size_override("font_size", 24)
    button.button_down.connect(func(): Input.action_press(action))
    button.button_up.connect(func(): Input.action_release(action))
    return button

func _add_touch_pad(root: Control) -> void:
    var pad := VBoxContainer.new()
    pad.position = Vector2(22, -205)
    pad.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    pad.add_child(_make_move_button("▲", "move_forward"))
    var row := HBoxContainer.new()
    row.add_child(_make_move_button("◀", "move_left"))
    row.add_child(_make_move_button("▼", "move_back"))
    row.add_child(_make_move_button("▶", "move_right"))
    pad.add_child(row)
    root.add_child(pad)

func _interact() -> void:
    progress["money"] = float(progress.get("money", 750.0)) + 50.0
    progress["reputation"] = int(progress.get("reputation", 0)) + 1
    SaveGame.save_progress(progress)
    if is_instance_valid(status_label):
        status_label.text = "Saldo: R$ %.2f   •   Reputação: %d" % [float(progress.money), int(progress.reputation)]

func _return_menu() -> void:
    for child in get_children():
        if child != ui:
            child.queue_free()
    in_game = false
    _show_menu()
