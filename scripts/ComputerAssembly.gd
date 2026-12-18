extends Node
class_name ComputerAssembly

signal assembly_changed(message: String)
var installed_parts: Dictionary = {
    "cpu": {"name":"Processador CoreNova 5", "socket":"AM5", "price":850},
    "motherboard": {"name":"Placa-mãe B650", "socket":"AM5", "price":720},
    "ram": {"name":"Memória DDR5 16 GB", "socket":"DDR5", "price":340},
    "gpu": {"name":"Placa de vídeo Vortex 8 GB", "socket":"PCIe", "price":1450},
    "storage": {"name":"SSD NVMe 1 TB", "socket":"M.2", "price":420},
    "psu": {"name":"Fonte 650 W", "socket":"ATX", "price":390}
}
var removed_parts: Array[String] = []

func remove_part(part_id: String) -> String:
    if not installed_parts.has(part_id):
        return "Essa peça já está removida."
    var part: Dictionary = installed_parts[part_id]
    installed_parts.erase(part_id)
    removed_parts.append(part_id)
    var message := str(part.name) + " removido do computador."
    assembly_changed.emit(message)
    return message

func install_part(part_id: String, part_data: Dictionary) -> String:
    if installed_parts.has(part_id):
        return "Já existe uma peça nessa posição."
    if part_id == "cpu" and installed_parts.has("motherboard"):
        if str(part_data.get("socket", "")) != str(installed_parts.motherboard.get("socket", "")):
            return "Incompatibilidade: socket do processador diferente da placa-mãe."
    if part_id == "motherboard" and installed_parts.has("cpu"):
        if str(part_data.get("socket", "")) != str(installed_parts.cpu.get("socket", "")):
            return "Incompatibilidade: a placa-mãe não aceita este processador."
    installed_parts[part_id] = part_data.duplicate(true)
    removed_parts.erase(part_id)
    var message := str(part_data.get("name", part_id)) + " instalado com sucesso."
    assembly_changed.emit(message)
    return message

func run_diagnostics() -> Dictionary:
    var missing: Array[String] = []
    for key in ["cpu", "motherboard", "ram", "psu", "storage"]:
        if not installed_parts.has(key):
            missing.append(key)
    var compatible := true
    if installed_parts.has("cpu") and installed_parts.has("motherboard"):
        compatible = str(installed_parts.cpu.socket) == str(installed_parts.motherboard.socket)
    return {
        "boot_ok": missing.is_empty() and compatible,
        "missing": missing,
        "compatible": compatible,
        "score": 100 if missing.is_empty() and compatible else max(0, 100 - missing.size() * 18)
    }
