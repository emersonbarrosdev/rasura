class_name UpgradeManager
extends Node
## Bônus por tentativa. A seleção só aceita uma carta do sorteio que está na tela.
signal upgrades_offered(choices: Array[Dictionary])
signal upgrade_applied(upgrade_id: String)
signal shop_opened
signal closed

const POOL := [
    {"id":"yoyo_speed","title":"Rolamento turbo","icon":"ioio","desc":"Io-iô 35% mais veloz\ne +5 de dano."},
    {"id":"bat_heavy","title":"Taco reforçado","icon":"taco","desc":"+30% de dano\ne de empurrão."},
    {"id":"knuckle_fury","title":"Punhos relâmpago","icon":"inglesa","desc":"-25% de recuperação\ne +4 de dano."},
    {"id":"skate_armor","title":"Shape blindado","icon":"prancha","desc":"+40 de resistência\ne reparo completo."},
    {"id":"max_hp_up","title":"Energético duplo","icon":"vida","desc":"+2 de vida máxima\ne cura completa."},
    {"id":"yoyo_arc","title":"Corda elétrica","icon":"ioio","desc":"Descarga em área\nno fim do fio."},
    {"id":"skate_ceramic","title":"Cerâmica","icon":"prancha","desc":"Skate mais veloz.\nDesgaste pela metade."},
    {"id":"glove_wave","title":"Luvas de pulso","icon":"punho","desc":"Onda de choque a\ncada 3 socos seguidos."},
]
var active_upgrades: Array[String] = []
var choices: Array[Dictionary] = []
const LOJA := preload("res://game/fliperama.gd")
const Perfil := preload("res://game/save_manager.gd")
var progresso: Perfil
var encerrada := false
var vitoria := false
var rng := RandomNumberGenerator.new()
var visiting := false
var player: CharacterBody2D
var base := {}
var owns_pause := false

func configurar(h: CharacterBody2D) -> void:
    player = h
    progresso = get_node("/root/SaveManager")
    rng.randomize()
    base = {"hp":h.max_hp,"deck":h.skate.max_durability,"vel":h.skate.speed_bonus}

func nova_tentativa(campanha: bool) -> void:
    fechar()
    active_upgrades.clear()
    var h = player
    h.ioio_turbo = false
    h.taco_reforcado = false
    h.punhos_rapidos = false
    h.skate.speed_bonus = base.vel
    h.skate.ceramic = false
    h.skate.half_wear = 0
    encerrada = false
    vitoria = false
    h.max_hp = base.hp
    h.vida = base.hp
    h.meia = false
    h.skate.emergency_repairs = 0
    if campanha: h.aplicar_progressao()
    else: h.skate.set_capacity(base.deck)

func comprar(id: String) -> bool:
    if not visiting or not progresso.meta_upgrades.has(id): return false
    var custo := LOJA.preco(id,progresso.meta_upgrades[id])
    if not progresso.buy_meta_upgrade(id,custo): return false
    # Compras no gabinete valem já. No fim, os níveis serão lidos uma vez ao sair.
    if not encerrada:
        match id:
            "bonus_hp":
                player.max_hp += 1
                player.heal(1)
            "bonus_skate": player.skate.set_capacity(player.skate.max_durability+20)
            "emergency_repair": player.skate.emergency_repairs += 1
    return true

func abrir_loja() -> void:
    if get_tree().paused or owns_pause: return
    visiting = true
    _pausar()

func _pausar() -> void:
    owns_pause = true
    get_tree().paused = true
    if visiting: shop_opened.emit()
    else: upgrades_offered.emit(choices.duplicate(true))

func fechar() -> void:
    choices.clear()
    visiting = false
    if owns_pause:
        owns_pause = false
        get_tree().paused = false
        closed.emit()

func _exit_tree() -> void:
    if owns_pause: get_tree().paused = false

func offer_random_upgrades(count: int = 3) -> void:
    if get_tree().paused or owns_pause or count<1: return
    var available: Array[Dictionary] = []
    for card in POOL:
        if not card.id in active_upgrades: available.append(card)
    while choices.size()<mini(count,3) and not available.is_empty():
        choices.append(available.pop_at(rng.randi_range(0,available.size()-1)))
    if not choices.is_empty(): _pausar()

func select_upgrade(id: String, target: Node2D) -> void:
    if target!=player or not is_instance_valid(target) or visiting or not owns_pause: return
    for card in choices:
        if card.id!=id: continue
        _aplicar(id)
        fechar()
        upgrade_applied.emit(id)
        return

func restaurar(ids: Array) -> void:
    for card in POOL:
        if card.id in ids and not card.id in active_upgrades: _aplicar(card.id)

func _aplicar(id: String) -> void:
    active_upgrades.append(id)
    match id:
        "yoyo_speed": player.ioio_turbo = true
        "bat_heavy": player.taco_reforcado = true
        "knuckle_fury": player.punhos_rapidos = true
        "skate_armor": player.skate.set_capacity(player.skate.max_durability+40)
        "max_hp_up":
            player.max_hp += 2
            player.heal(player.max_hp)
        "skate_ceramic":
            player.skate.ceramic = true
            player.skate.speed_bonus *= 1.25
        # Corda e luvas reagem aos sinais de alcance e contato da fase.
