extends SceneTree
## Testa a entrada usada pelo F5 e pelos dois atalhos, sem gravar perfil.
var failures := 0
var checks := 0
var room
var hero
var foe
var ui
var respawns := 0
var deaths := 0
var seen := {}

func _initialize() -> void:
    run.call_deferred()

func check(condition: bool, label: String) -> void:
    checks += 1
    if not condition:
        failures += 1
    print("OK " if condition else "FALHA ", label)

func ticks(count: int) -> void:
    for i in count:
        await physics_frame

func tap(action: StringName, count := 2) -> void:
    Input.action_press(action)
    await ticks(count)
    Input.action_release(action)
    await ticks(1)

func key(code: Key, pressed: bool) -> void:
    var event := InputEventKey.new()
    event.keycode = code
    event.pressed = pressed
    Input.parse_input_event(event)

func touch(index: int, point: Vector2, pressed: bool) -> void:
    var event := InputEventScreenTouch.new()
    event.position = point
    event.pressed = pressed
    event.index = index
    root.push_input(event, true)

func photo(name: String) -> void:
    if "--foto" in OS.get_cmdline_user_args():
        await RenderingServer.frame_post_draw
        root.get_texture().get_image().save_png("res://build/qa/nucleo_" + name + ".png")

func run() -> void:
    change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
    await scene_changed
    room = root.get_node("Stage01")
    hero = room.hero
    foe = room.enemy
    ui = room.get_node("Overlay/Controls")
    foe.respawned.connect(func(): respawns += 1)
    foe.impact.connect(func(_p, _d, lethal):
        if lethal: deaths += 1)
    hero.sprite.animation_changed.connect(func(): seen[hero.sprite.animation] = true)
    await ticks(8)
    check(get_nodes_in_group("enemies") == [foe] and get_nodes_in_group("player") == [hero], "Um jogador e um Borrador")
    check(not room.has_node("GameHUD") and not room.has_node("Tentativa") and hero.gear.max_hp == 100, "Sem economia ou bônus da campanha")
    check(hero.sprite.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST and hero.capsule.global_scale == Vector2.ONE, "Pivô e colisão independentes")
    await photo("cais")
    foe.set_physics_process(false)
    var permanent_nodes: Array[Node] = room.get_children()
    await movement()
    foe.set_physics_process(true)
    await combat(permanent_nodes)
    await special()
    await mobile()
    await controls()
    # Encerra a sessão antes de sair, inclusive no ensaio acelerado com áudio.
    room.queue_free()
    await process_frame
    await process_frame
    if DisplayServer.get_name() != "headless":
        var start := Time.get_ticks_msec()
        while Time.get_ticks_msec() - start < 120:
            await process_frame
    print("Fim do ensaio de uma tela | verificacoes=", checks, " | falhas=", failures)
    quit(1 if failures else 0)

func movement() -> void:
    hero.idle_controller.initial_wait_time = 0.25
    await ticks(15)
    check(hero.idle_controller.is_active(), "Manobra de espera preservada")
    hero.idle_controller.initial_wait_time = 20.0
    Input.action_press("move_right")
    await ticks(13)
    check(hero.sprite.animation == &"walk" and is_equal_approx(hero.velocity.x, 134), "Passada base")
    var walk_rate: float = hero.sprite.get_playing_speed()
    Input.action_press("run")
    await ticks(9)
    check(hero.sprite.animation == &"run" and is_equal_approx(hero.velocity.x, 204) and hero.sprite.get_playing_speed() > walk_rate, "Sprint com cadência distinta")
    Input.action_release("move_right")
    Input.action_release("run")
    Input.action_press("move_left")
    await ticks(1)
    check(hero.sprite.flip_h, "Virada no mesmo passo físico")
    await ticks(13)
    Input.action_release("move_left")
    await ticks(9)
    check(is_zero_approx(hero.velocity.x) and hero.sprite.animation == &"idle", "Freio até repouso")
    Input.action_press("jump")
    var compressed := false
    var stretched := false
    var isolated := true
    for i in 8:
        await ticks(1)
        if hero.visual.scale.y < 0.99: compressed = true
        if hero.visual.scale.y > 1.02: stretched = true
        if hero.capsule.global_scale != Vector2.ONE: isolated = false
    check(hero.velocity.y < 0.0 and compressed and stretched and isolated, "Compressão e impulso só no visual")
    await ticks(12)
    Input.action_release("jump")
    var landed := false
    for i in 22:
        await ticks(1)
        if hero.is_on_floor() and hero.visual.scale.y < 0.99 and hero.capsule.global_scale == Vector2.ONE:
            landed = true
    check(landed and hero.dust_particles.global_position.distance_to(hero.global_position) < 1.0, "Squash e poeira no apoio")
    check(hero.is_on_floor() and seen.has(&"apex") and seen.has(&"fall") and seen.has(&"land"), "Salto, ápice, queda e contato")
    await tap("dash")
    var copies := 0
    for echo in hero.trail.copies:
        if echo.visible: copies += 1
    check(hero.dash_left > 0 and copies > 0, "Dash com rastro")
    await photo("dash")
    await ticks(29)
    check(hero.velocity.is_zero_approx() and room.camera.position.y == 135, "Saída do dash sem deriva")
    await corner_and_jump()

func corner_and_jump() -> void:
    hero.global_position = Vector2(65, 156)
    hero.velocity = Vector2.ZERO
    await ticks(3)
    Input.action_press("move_right")
    for i in 30:
        await ticks(1)
        if not hero.is_on_floor(): break
    Input.action_release("move_right")
    await ticks(3)
    await tap("jump")
    check(hero.velocity.y < 0 and hero.air_jumps_left == 1, "Coyote usa salto de chão")
    await tap("jump")
    check(hero.air_jumps_left == 0, "Impulso duplo preservado")
    for i in 60:
        await ticks(1)
        if hero.velocity.y > 100 and hero.position.y > 202: break
    await tap("jump", 5)
    check(hero.velocity.y < 0 and hero.air_jumps_left == 1, "Buffer próximo ao chão")
    await ticks(42)
    hero.global_position = Vector2(93.5, 216)
    hero.velocity = Vector2.ZERO
    await ticks(3)
    Input.action_press("jump")
    await ticks(7)
    Input.action_release("jump")
    var dx: float = hero.position.x - 93.5
    check(dx > 0 and dx <= 2.001 and hero.velocity.y < 0, "Correção de canto limitada a 2 px, dx=" + str(dx))
    await ticks(48)
    hero.global_position = Vector2(90, 216)
    hero.velocity = Vector2.ZERO
    await ticks(3)
    Input.action_press("jump")
    await ticks(8)
    Input.action_release("jump")
    check(is_equal_approx(hero.position.x, 90.0) and hero.position.y >= 203.8 and hero.velocity.y >= 0, "O teto continua sólido fora da folga")
    await ticks(30)

func combat(permanent_nodes: Array[Node]) -> void:
    Input.action_press("move_right")
    for i in 140:
        await ticks(1)
        if foe.state == foe.State.WINDUP:
            break
    Input.action_release("move_right")
    await ticks(3)
    check(hero.gear.hp == 100 and foe.hp == foe.max_hp, "Encostar sem um ataque ativo não tira vida")
    check(foe.state == foe.State.WINDUP, "Aproximação com aviso antes do golpe")
    var hp: int = foe.hp
    await tap("punch", 5)
    check(foe.hp == hp - 12 and foe.state == foe.State.HURT, "Soco curto na hurtbox sem duplicar")
    check(room.freeze_left > 0 and Engine.time_scale == 1.0, "Impacto local sem alterar Engine.time_scale")
    await photo("soco")
    var x: float = foe.position.x
    await ticks(14)
    check(foe.hp == hp-12 and foe.position.x > x + 8 and room.camera.offset.is_zero_approx(), "Recuo visível e câmera estabilizada")
    await photo("recuo")
    await tap("punch", 10)
    check(foe.hp == hp - 30, "Segundo soco acompanha o recuo do primeiro")
    await tap("punch", 1)
    await ticks(15)
    check(foe.state == foe.State.DEAD and not foe.is_targetable() and deaths == 1, "Baixa por ataque real, tinta única")
    foe.take_hit(99, -1)
    await ticks(9)
    await photo("tinta")
    await ticks(15)
    check(foe.state == foe.State.RESPAWN_WAIT and not foe.visible and deaths == 1, "Espera invisível e sem novo dano")
    await ticks(148)
    check(respawns == 0, "Não antecipou os três segundos")
    for n in 18:
        await ticks(1)
        if respawns > 0: break
    check(respawns == 1 and foe.hp == foe.max_hp and foe.position == foe.spawn_origin and foe.velocity == Vector2.ZERO and foe.visible, "Retorno limpo na origem")
    hero.position = foe.spawn_origin - Vector2(31,0)
    var before: float = hero.position.x
    var strike_seen := false
    for i in 43:
        await ticks(1)
        if foe.state == foe.State.STRIKE: strike_seen = true
    check(strike_seen and hero.gear.hp == 75 and hero.position.x < before-12, "Inimigo acerta uma vez e afasta o jogador")
    hero.position = Vector2(121,216)
    await ticks(25)
    foe.respawn_delay = 0.48
    var original_id: int = foe.get_instance_id()
    for i in 7:
        foe.take_hit(999, 1)
        await ticks(37)
    check(foe.get_instance_id() == original_id and respawns == 8 and deaths == 8 and get_nodes_in_group("enemies") == [foe], "Oito ciclos, mesma entidade")
    await ticks(168)
    check(room.get_children() == permanent_nodes and room.fighters.get_child_count() == 2 and room.freeze_left == 0, "Sem resíduos de efeitos ou projéteis")
    hero.take_damage(999, foe.position)
    await ticks(85)
    check(hero.gear.hp == 100 and hero.position.distance_to(hero.origin) < 1 and root.get_node("Stage01") == room, "Derrota do jogador volta direto para o ensaio")

func special() -> void:
    hero.position = foe.position - Vector2(115,0)
    await ticks(2)
    await tap("special")
    await ticks(64)
    check(seen.has(&"skate_throw") and seen.has(&"special_combo") and deaths == 9, "Arremesso, avanço e combo contra o Borrador")
    await ticks(36)
    check(not hero.action_locked and hero.gear.special == 100.0 and hero.gear.durability[0] == 100, "Novo ciclo sem grind de especial")
    hero.position = hero.origin
    hero.velocity = Vector2.ZERO
    await ticks(38)

func mobile() -> void:
    check(not ui.touch, "PC sem botões de toque")
    ui.touch = true
    await ticks(2)
    await photo("toque")
    touch(0, ui.stick_center + Vector2(32,0), true)
    await ticks(11)
    touch(1, ui.buttons[&"jump"][0], true)
    await ticks(3)
    check(hero.velocity.x >= 190 and hero.velocity.y < 0, "Toque simultâneo de corrida e salto")
    touch(0, ui.stick_center + Vector2(32,0), false)
    touch(1, ui.buttons[&"jump"][0], false)
    await ticks(40)
    touch(2, ui.buttons[&"punch"][0], true)
    await ticks(3)
    check(hero.sprite.animation == &"combo_1", "Soco por toque")
    touch(2, ui.buttons[&"punch"][0], false)
    await ticks(19)
    touch(3, ui.buttons[&"dash"][0], true)
    await ticks(2)
    check(hero.dash_left > 0, "Dash por toque")
    touch(3, ui.buttons[&"dash"][0], false)
    check(ui.fingers.is_empty() and ui.stick < 0 and not hero.inputs.held(&"move_right"), "Soltou os dedos sem manter ações")

func controls() -> void:
    foe.set_physics_process(false)
    await ticks(45)
    hero.global_position = Vector2(153,216)
    hero.velocity = Vector2.ZERO
    await ticks(12)
    for action in [&"cycle", &"special", &"punch"]:
        touch(0, ui.buttons[action][0], true)
        await ticks(3)
        touch(0, ui.buttons[action][0], false)
        if action == &"cycle": check(hero.gear.mode == hero.Mode.YOYO, "Troca por toque")
        if action == &"special": check(hero.sprite.animation == &"special_yoyo", "Io-iô por toque")
        if action == &"punch": check(hero.sprite.animation == &"combo_1", "Ataque por toque após especial")
        await ticks(35)
    ui.touch = false
    key(KEY_D, true)
    key(KEY_SHIFT, true)
    await ticks(14)
    check(hero.velocity.x == hero.run_speed, "Teclado D e Shift")
    key(KEY_SHIFT, false)
    key(KEY_D, false)
    await ticks(15)
    key(KEY_3, true)
    await ticks(2)
    key(KEY_3, false)
    key(KEY_C, true)
    await ticks(4)
    check(hero.sprite.animation == &"special_bat", "Teclado 3 e C ativam o taco")
    key(KEY_C, false)
    await ticks(46)
    key(KEY_J, true)
    await ticks(3)
    key(KEY_J, false)
    check(hero.sprite.animation == &"combo_1", "Tecla J aciona o soco")
    await ticks(20)
    key(KEY_K, true)
    await ticks(3)
    key(KEY_K, false)
    check(hero.dash_left > 0, "Tecla K ativa dash")
    await ticks(33)
    key(KEY_SPACE, true)
    await ticks(6)
    key(KEY_SPACE, false)
    check(hero.velocity.y < 0.0, "Espaço aciona pulo")
    await ticks(35)
    check(absf(room.camera.position.x - 240) <= 6 and room.camera.position.y == 135 and room.camera.offset.is_zero_approx(), "Limites da câmera e fim do tremor")
