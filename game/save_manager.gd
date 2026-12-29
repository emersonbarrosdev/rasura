extends Node
## Um único arquivo de perfil. A posição e as cartas continuam no checkpoint da fase.
signal progress_changed
signal save_failed

const SAVE_PATH := "user://demo_save.cfg"
const MAX_LEVEL := 3
const DEFAULTS := {"bonus_hp":0, "bonus_skate":0, "emergency_repair":0}
const LEGACY := {"vital":"bonus_hp", "deck":"bonus_skate", "sos":"emergency_repair"}
var tokens := 0
var collected_tapes: Array[String] = []
var meta_upgrades: Dictionary = DEFAULTS.duplicate()
var arquivo := SAVE_PATH
var leitura_ok := true

func _ready() -> void:
    # Ensaios e auditorias têm um perfil temporário. O executável normal grava em disco.
    if DisplayServer.get_name()=="headless" or "--ensaio" in OS.get_cmdline_user_args():
        arquivo = ""
    # Só a campanha solicita leitura ou migração do perfil ao entrar.

func _falha() -> bool:
    save_failed.emit()
    return false

func add_tokens(amount: int) -> bool:
    if not leitura_ok or amount<=0 or tokens+amount<tokens: return false
    tokens += amount
    if save_data(): return true
    tokens -= amount
    return false

func register_tape(tape_id: String, bonus := 0) -> bool:
    if not leitura_ok or not tape_id.is_valid_identifier() or tape_id in collected_tapes or bonus<0: return false
    collected_tapes.append(tape_id)
    tokens += bonus
    if save_data(): return true
    tokens -= bonus
    collected_tapes.erase(tape_id)
    return false

func buy_meta_upgrade(key: String, cost: int) -> bool:
    if not leitura_ok or not meta_upgrades.has(key) or cost<=0 or tokens<cost: return false
    if meta_upgrades[key]>=MAX_LEVEL: return false
    tokens -= cost
    meta_upgrades[key] += 1
    if save_data(): return true
    tokens += cost
    meta_upgrades[key] -= 1
    return false

func apply_meta_bonuses_to_player(player: Node2D) -> void:
    if not is_instance_valid(player): return
    # Partir das capacidades originais impede acúmulo após uma retomada.
    if "max_hp" in player and player.has_method("heal"):
        if not player.has_meta("hp_inicial"): player.set_meta("hp_inicial",player.max_hp)
        player.max_hp = int(player.get_meta("hp_inicial"))+int(meta_upgrades.bonus_hp)
        player.heal(player.max_hp)
    var skate := player.get_node_or_null("SkateboardSystem") as SkateboardSystem
    if skate:
        skate.set_capacity(skate.base_durability+20*int(meta_upgrades.bonus_skate))
        skate.emergency_repairs = meta_upgrades.emergency_repair

func save_data() -> bool:
    if not leitura_ok: return _falha()
    if not arquivo.is_empty():
        var cfg := ConfigFile.new()
        cfg.set_value("progress","tokens",tokens)
        cfg.set_value("progress","collected_tapes",collected_tapes)
        cfg.set_value("meta","upgrades",meta_upgrades)
        var destino := ProjectSettings.globalize_path(arquivo)
        var temp := destino+".tmp"
        if cfg.save(temp)!=OK or DirAccess.rename_absolute(temp,destino)!=OK: return _falha()
    progress_changed.emit()
    return true

func load_data() -> bool:
    if arquivo.is_empty(): return true
    if not FileAccess.file_exists(arquivo):
        leitura_ok = _migrar()
        if not leitura_ok: return _falha()
        return true
    var cfg := ConfigFile.new()
    leitura_ok = false
    if cfg.load(arquivo)!=OK or not cfg.has_section("progress"): return _falha()
    var saldo = cfg.get_value("progress","tokens",0)
    var fitas = cfg.get_value("progress","collected_tapes",[])
    var salvo = cfg.get_value("meta","upgrades",{})
    if not saldo is int or saldo<0 or not salvo is Dictionary: return _falha()
    if not (fitas is Array or fitas is PackedStringArray): return _falha()
    var niveis := DEFAULTS.duplicate()
    for key in niveis:
        var valor = salvo.get(key,0)
        if not valor is int: return _falha()
        niveis[key] = clampi(valor,0,MAX_LEVEL)
    var album: Array[String] = []
    for id in fitas:
        if not id is String or not id.is_valid_identifier(): return _falha()
        if id not in album: album.append(id)
    tokens = saldo
    collected_tapes.assign(album)
    meta_upgrades = niveis
    leitura_ok = true
    progress_changed.emit()
    return true

func _migrar() -> bool:
    # Os dois arquivos anteriores ficam intactos. Uma fita já paga nunca gera outra ficha.
    var dir := arquivo.get_base_dir()
    var fliperama := dir.path_join("rasura_fliperama.cfg")
    var fitas := dir.path_join("rasura_fitas.cfg")
    var antigo := ConfigFile.new()
    var raros := preload("res://game/colecao_rara.gd").new()
    raros.carregar(fitas)
    if not raros.leitura_ok: return false
    var existe := FileAccess.file_exists(fliperama)
    if existe and (antigo.load(fliperama)!=OK or antigo.get_value("saldo","versao",0)!=1): return false
    var saldo = antigo.get_value("saldo","fichas",0)
    if not saldo is int or saldo<0: return false
    tokens = saldo
    meta_upgrades = DEFAULTS.duplicate()
    for id in LEGACY:
        if antigo.get_value("compras",id,false)==true: meta_upgrades[LEGACY[id]] = 1
    collected_tapes.assign(raros.ids)
    if antigo.has_section("fitas"):
        for id in antigo.get_section_keys("fitas"):
            if id.is_valid_identifier() and antigo.get_value("fitas",id,false)==true and id not in collected_tapes:
                collected_tapes.append(id)
    leitura_ok = true
    return (not existe and collected_tapes.is_empty()) or save_data()
