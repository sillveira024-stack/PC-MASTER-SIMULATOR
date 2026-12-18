extends Node
class_name GameProgress

signal changed
const SAVE_PATH := "user://pc_master_full_save.cfg"
var data: Dictionary = {
    "money": 1250.0, "reputation": 0, "experience": 0, "level": 1,
    "year": 2025, "shop_name": "TECH LAB", "employees": 0,
    "stations": 1, "research": [], "inventory": {"ram": 2, "ssd": 1, "psu": 1},
    "completed_jobs": 0
}
var catalog: Array[Dictionary] = [
    {"id":"cpu","name":"CoreNova 5","category":"Processadores","price":850,"socket":"AM5"},
    {"id":"motherboard","name":"B650 Pro","category":"Placas-mãe","price":720,"socket":"AM5"},
    {"id":"ram","name":"DDR5 16 GB","category":"Memórias RAM","price":340,"socket":"DDR5"},
    {"id":"gpu","name":"Vortex 8 GB","category":"Placas de vídeo","price":1450,"socket":"PCIe"},
    {"id":"storage","name":"SSD NVMe 1 TB","category":"Armazenamento","price":420,"socket":"M.2"},
    {"id":"psu","name":"Fonte 650 W","category":"Fontes","price":390,"socket":"ATX"},
    {"id":"cooler","name":"Cooler Frost RGB","category":"Refrigeração","price":160,"socket":"Universal"}
]

func _ready() -> void:
    load_game()

func buy_part(part_id: String) -> String:
    for item in catalog:
        if item.id == part_id:
            if float(data.money) < float(item.price):
                return "Saldo insuficiente para comprar " + str(item.name) + "."
            data.money = float(data.money) - float(item.price)
            var inv: Dictionary = data.inventory
            inv[part_id] = int(inv.get(part_id, 0)) + 1
            data.inventory = inv
            save_game()
            return str(item.name) + " adicionado ao estoque."
    return "Produto não encontrado."

func complete_job(reward: float) -> void:
    data.money = float(data.money) + reward
    data.reputation = int(data.reputation) + 2
    data.experience = int(data.experience) + 35
    data.completed_jobs = int(data.completed_jobs) + 1
    data.level = 1 + int(data.experience) / 150
    save_game()

func research_next() -> String:
    var cost := 500 + (int(data.year) - 2025) * 25
    if int(data.year) >= 2080:
        return "Você já alcançou o ano 2080."
    if float(data.money) < cost:
        return "Você precisa de R$ %d para pesquisar." % cost
    data.money = float(data.money) - cost
    data.year = mini(2080, int(data.year) + 5)
    var unlocked := "Tecnologia %d liberada!" % int(data.year)
    save_game()
    return unlocked

func hire_employee() -> String:
    var cost := 650 + int(data.employees) * 350
    if float(data.money) < cost:
        return "Dinheiro insuficiente para contratar."
    data.money = float(data.money) - cost
    data.employees = int(data.employees) + 1
    save_game()
    return "Funcionário contratado! Equipe: %d" % int(data.employees)

func expand_shop() -> String:
    var cost := 1800 + int(data.stations) * 900
    if float(data.money) < cost:
        return "Dinheiro insuficiente para expandir."
    data.money = float(data.money) - cost
    data.stations = int(data.stations) + 1
    save_game()
    return "Nova bancada desbloqueada. Total: %d" % int(data.stations)

func save_game() -> void:
    var cfg := ConfigFile.new()
    for key in data:
        cfg.set_value("game", key, data[key])
    cfg.save(SAVE_PATH)
    changed.emit()

func load_game() -> void:
    var cfg := ConfigFile.new()
    if cfg.load(SAVE_PATH) != OK:
        return
    for key in data:
        data[key] = cfg.get_value("game", key, data[key])
