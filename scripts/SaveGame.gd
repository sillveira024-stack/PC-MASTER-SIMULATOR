extends Node
const SAVE_PATH := "user://pc_master_save.cfg"

static func save_progress(data: Dictionary) -> void:
    var cfg := ConfigFile.new()
    for key in data:
        cfg.set_value("progress", key, data[key])
    cfg.save(SAVE_PATH)

static func load_progress() -> Dictionary:
    var cfg := ConfigFile.new()
    var result: int = cfg.load(SAVE_PATH)
    if result != OK:
        return {"money": 750.0, "reputation": 0, "shop_name": "TECH LAB"}
    return {
        "money": cfg.get_value("progress", "money", 750.0),
        "reputation": cfg.get_value("progress", "reputation", 0),
        "shop_name": cfg.get_value("progress", "shop_name", "TECH LAB")
    }
