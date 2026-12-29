extends "res://tests/single_screen.gd"
## As travessias usam input e o piso real da bancada, sem reposicionar o herói.
const LAB := "res://scenes/sandbox/playground_combate.tscn"
const MUD := preload("res://scripts/world/underworld_mud.tres")
var gate: SkateGate
var icon: Node2D
var notices: Array[StringName] = []
var sounds := 0
var accessed := 0

func _sound(id: StringName, _channel: AudioStreamPlayer) -> void:
    if id == &"hit_block":
        sounds += 1

func _through_edge(to_right: bool, allowed: bool) -> void:
    var key := &"move_right" if to_right else &"move_left"
    Input.action_press(key)
    var smooth := true
    var floor_y: float = hero.position.y
    for i in 110:
        var before: float = hero.position.x
        await physics_frame
        var step: float = (hero.position.x - before) * (1 if to_right else -1)
        smooth = smooth and step >= -0.001 and step <= 4.0 and hero.is_on_floor() \
            and absf(hero.position.y-floor_y) < 0.1 and hero.capsule.global_scale == Vector2.ONE
        if gate.can_mount_skate() == allowed:
            break
    Input.action_release(key)
    check(smooth and gate.can_mount_skate() == allowed, "Travessia sem salto de posição em x=%.2f, skate permitido=%s" % [hero.position.x,allowed])

func run() -> void:
    var profile = root.get_node("SaveManager")
    var audio = root.get_node("AudioManager")
    profile.tokens = 47
    profile.meta_upgrades.bonus_hp = 3
    change_scene_to_file(LAB)
    await scene_changed
    room = root.get_node("PlaygroundCombate")
    hero = room.hero
    foe = room.enemy
    gate = hero.skate_gate
    icon = room.get_node("Overlay/SkateLock")
    ui = room.get_node("Overlay/Controls")
    gate.skate_blocked.connect(func(reason: StringName): notices.append(reason))
    audio.sfx_started.connect(_sound)
    await ticks(5)
    check(room.standalone and get_nodes_in_group("enemies") == [foe] and get_nodes_in_group("player") == [hero]
        and not room.has_node("Tentativa") and hero.gear.max_hp == 100, "Bancada de uma tela sem bônus do perfil")
    check(room.get_node("Ground/UrbanDock").overlaps_body(hero) and gate.active_policy.biome_id == &"urban_dock"
        and not icon.visible, "Área seca inicial")
    await photo("bancada")
    foe.respawned.connect(func(): respawns += 1)
    foe.take_hit(999, 1)
    await ticks(7)
    await tap("ride")
    await ticks(17)
    check(hero.state == hero.State.RIDE and hero.sprite.animation == &"skate_ride", "Montado antes da faixa")
    audio.playback_enabled = true
    await _through_edge(true, false)
    check(hero.state == hero.State.MOVE and gate.active_policy == MUD and not hero.action_locked
        and hero.sprite.animation == &"skate_dismount" and hero.velocity.x > 0.0, "Desmonta com embalo e libera controle no contato")
    check(icon.visible and icon.flash > 0.0 and sounds == 1 and notices == [&"biome_locked"], "Prancha riscada e um som na saída forçada")
    await photo("desmontagem")
    Input.action_press("ride")
    await tap("punch")
    Input.action_release("ride")
    check(hero.state == hero.State.ATTACK and hero.sprite.animation == &"combo_1", "Soco durante a saída mesmo ao tentar montar")
    await ticks(16)
    var can_spend := gate.try_request_skate(func(): accessed += 1)
    check(not can_spend and accessed == 0 and sounds == 1 and notices.size() == 1, "Sem callback ou aviso duplicado dentro de 450 ms")
    await ticks(10)
    ui.touch = true
    touch(0,ui.buttons[&"ride"][0],true)
    await ticks(2)
    touch(0,ui.buttons[&"ride"][0],false)
    check(sounds == 2 and notices.size() == 2 and hero.gear.special == 100 and hero.gear.durability[0] == 100,
        "Toque após 450 ms avisa de novo sem consumir recursos")
    await photo("lodo_toque")
    ui.touch = false
    await _through_edge(true, true)
    await ticks(10)
    check(not icon.visible and hero.state == hero.State.MOVE and gate.active_policy.biome_id == &"urban_dock",
        "Sai da lama sem remontagem automática")
    await tap("ride")
    await ticks(16)
    await _through_edge(false, false)
    check(hero.sprite.animation == &"skate_dismount", "Desmontagem também pela direita")
    await tap("jump")
    check(hero.velocity.y < 0 and hero.state == hero.State.MOVE, "Pulo interrompe a saída")
    await ticks(52)
    check(respawns == 1 and get_nodes_in_group("enemies") == [foe] and profile.tokens == 47
        and profile.meta_upgrades.bonus_hp == 3, "Respawn único, saldo e melhorias intactos")
    foe.set_physics_process(false)
    await _policy_checks()
    room.queue_free()
    await process_frame
    await process_frame
    # O mixer libera os canais em tempo real, mesmo com física acelerada.
    var start := Time.get_ticks_msec()
    while Time.get_ticks_msec() - start < 140:
        if DisplayServer.get_name() == "headless":
            OS.delay_msec(5)
        await process_frame
    print("Fim bancada e zonas | verificacoes=",checks," | falhas=",failures)
    quit(int(failures > 0))

func _policy_checks() -> void:
    # Remover uma área ativa deve restaurar o piso subjacente.
    room.get_node("Ground/Mud").queue_free()
    await ticks(3)
    check(gate.try_request_skate(func(): accessed += 1) and accessed == 1 and not icon.visible,
        "Remoção da zona recupera a permissão e executa o callback uma vez")
    var zone := Area2D.new()
    zone.priority = 20
    room.add_child(zone)
    hero.facing = 1
    check(hero.try_special(), "Arremesso permitido em piso seco")
    await ticks(11)
    check(is_instance_valid(hero.cast), "Prancha está em voo")
    gate.enter_zone(zone, MUD)
    await ticks(2)
    check(not is_instance_valid(hero.cast) and hero.can_start_action() and hero.state == hero.State.MOVE,
        "Troca durante o arremesso limpa projétil e canal exclusivo")
    gate.leave_zone(zone)
    await tap("ride")
    await ticks(16)
    await tap("punch")
    check(is_instance_valid(hero.sliding_board), "Chute aéreo solta o skate")
    var vy: float = hero.velocity.y
    gate.enter_zone(zone, MUD)
    check(not is_instance_valid(hero.sliding_board) and hero.can_start_action() and hero.velocity.y == vy,
        "Bloqueio no ar retira a prancha sem interromper trajetória")
    await ticks(50)
    check(hero.is_on_floor() and not gate.can_mount_skate() and hero.capsule.global_scale == Vector2.ONE, "Pouso no lodo sem deformar colisão")
    gate.leave_zone(zone)
    # Contato real contra a hurtbox, seguido de mudança de bioma durante o avanço.
    foe.position = hero.position - Vector2(104,0)
    hero.facing = -1
    hero.try_special()
    for i in 50:
        await physics_frame
        if hero.state == hero.State.SPECIAL_DASH and absf(hero.velocity.x) > hero.run_speed:
            break
    check(hero.state == hero.State.SPECIAL_DASH and absf(hero.velocity.x) > hero.run_speed, "Avanço de aproximação em curso")
    gate.enter_zone(zone, MUD)
    check(hero.can_start_action() and hero.target == null and absf(hero.velocity.x) <= hero.run_speed,
        "Lodo cancela o avanço sem transferir a velocidade do especial ao passo")
    gate.leave_zone(zone)
    zone.queue_free()
