extends SceneTree
## Ida e volta com o jogador real e as Area2D das salas de ensaio.
const CITY := "res://scenes/levels/cidade_flutuante.tscn"
const ABYSS := "res://scenes/levels/submundo.tscn"
const STAGE := "res://scenes/stage_01.tscn"
var router
var checks := 0
var failures := 0
var delivered: Array[RunHandoffState] = []
var errors: Array[Error] = []
var photos := "--foto" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless"

func _initialize() -> void:
    run.call_deferred()

func check(ok: bool, label: String) -> void:
    checks += 1
    if not ok:
        failures += 1
    print("OK " if ok else "FALHA ", label)

func ticks(count: int) -> void:
    for i in count:
        await physics_frame

func loader_frame() -> void:
    # O carregador usa tempo real mesmo sob --fixed-fps em modo headless.
    if DisplayServer.get_name() == "headless":
        OS.delay_msec(2)
    await process_frame

func shot(id: String) -> void:
    if photos:
        await RenderingServer.frame_post_draw
        root.get_texture().get_image().save_png("res://build/qa/viagem_" + id + ".png")

func run() -> void:
    router = root.get_node("TransitionRouter")
    router.scene_ready_for_handoff.connect(func(state):
        check(not router.is_transitioning and router.pending_handoff == null,
            "Destino pronto após consumo único")
        delivered.append(state))
    router.transition_failed.connect(func(_path, error): errors.append(error))
    change_scene_to_file(CITY)
    await scene_changed
    await ticks(4)
    await shot("cidade")
    var start = root.get_node("CidadeFlutuante")
    check(start.hero.gear.hp == 100 and router.consume_handoff() == null, "F6 sem estado pendente")
    check(router.request_transition("res://ausente.tscn", start.capture_handoff()) != OK
        and router.request_transition(ABYSS, null) != OK and not router.is_transitioning,
        "Pedidos inválidos preservam a origem e não travam o roteador")
    Input.action_press("move_left")
    Input.action_press("punch")
    router.notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT)
    check(not Input.is_action_pressed("move_left") and not Input.is_action_pressed("punch"), "Perda de foco libera ações")
    var dead_return: RunHandoffState = start.capture_handoff()
    dead_return.hp = 0
    check(router.request_handoff_transition(CITY, dead_return) == ERR_INVALID_PARAMETER
        and not router.is_transitioning, "A cápsula nunca transporta HP zerado")
    await ticks(25)
    router.request_transition("res://scenes/transitions/rift.tscn", start.capture_handoff())
    while router.is_transitioning:
        await loader_frame()
    check(errors == [ERR_UNCONFIGURED] and is_instance_valid(start) and start.can_process()
        and router.pending_handoff == null and delivered.is_empty(), "Destino incompatível libera a origem sem perder o jogador")
    errors.clear()
    await fall()
    if not failures:
        await rift()
    if not failures:
        await fallback()
    check(errors.is_empty() and not paused and Engine.time_scale == 1.0, "Sem falhas assíncronas nem alteração de relógio")
    delivered.clear()
    for name in ["Stage01", "CidadeFlutuante", "Submundo"]:
        var level := root.get_node_or_null(name)
        if level:
            level.queue_free()
    await process_frame
    await process_frame
    if photos:
        var start_ms := Time.get_ticks_msec()
        while Time.get_ticks_msec() - start_ms < 120:
            await process_frame
    print("Fim roteador | verificacoes=",checks," | falhas=",failures)
    quit(1 if failures else 0)

func cross(action: String) -> void:
    Input.action_press(action)
    for i in 190:
        await physics_frame
        if router.is_transitioning:
            break
    Input.action_release(action)
    check(router.is_transitioning, "Colisão com a zona solicitou uma viagem")

func arrived(name: String, expected: int) -> bool:
    var deadline := Time.get_ticks_msec() + 8000
    while router.is_transitioning and Time.get_ticks_msec() < deadline:
        await loader_frame()
    var ok: bool = root.has_node(name) and delivered.size() == expected and not router.is_transitioning
    check(ok and router.consume_handoff() == null, "Chegada única a " + name)
    return ok

func fall() -> void:
    var city = root.get_node("CidadeFlutuante")
    city.hero.gear.max_hp = 130
    city.hero.gear.hp = 25
    city.run_state.flags = {"book": {"page": 7}}
    # Queda explicitamente marcada, diferente do poço comum da sala superior.
    check(city.enter_underworld(&"Beirada",&"Mirante",25)==OK, "Queda marcada inicia viagem")
    var pending: RunHandoffState = router.pending_handoff
    city.run_state.flags.book.page = 12
    check(pending.hp == 0 and pending.flags.book.page == 7 and pending.return_scene_path == CITY,
        "Queda de 25 HP até zero e cópia isolada das flags")
    check(router.request_transition(CITY, RunHandoffState.new()) == ERR_BUSY and router.consume_handoff() == null,
        "Reentrada bloqueada e estado indisponível na origem")
    var deadline := Time.get_ticks_msec() + 3000
    while not router.has_node("FallLoadingTransition") and router.is_transitioning and Time.get_ticks_msec() < deadline:
        await loader_frame()
    router.commit_packed_scene(city, ABYSS)
    Input.action_press("jump")
    router.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
    check(not Input.is_action_pressed("jump") and router.pending_handoff == pending,
        "Perda de foco durante a queda solta o botão e conserva o estado")
    await ticks(18)
    check(router.is_transitioning and router.has_node("FallLoadingTransition") and delivered.is_empty(),
        "Só a cortina ativa pode confirmar wake_up")
    await shot("queda")
    if not await arrived("Submundo", 1): return
    var under = root.get_node("Submundo")
    check(not under.hero.skate_gate.can_mount_skate(), "Queda aplica a regra local de lodo")
    check(under.hero.gear.hp == 130 and under.hero.gear.max_hp == 130 and delivered[0].hp == 0,
        "Renasce com vida máxima e mantém o zero no registro da queda")
    check(under.hero.global_position.is_equal_approx(Vector2(79,170)) and under.run_state.flags.fell,
        "Spawn de entrada no Submundo")
    await shot("submundo")
    under.hero.gear.hp = 25
    var seal = await approach_capsule(under)
    if seal == null: return
    await wrong_round(seal)
    check(under.hero.gear.hp == 0 and not seal.panel.visible and not router.is_transitioning,
        "Zero no terceiro erro fecha o painel e inicia derrota local")
    await ticks(80)
    check(under.hero.gear.hp == 130 and absf(under.hero.position.x-197)<1.0 and under.hero.can_start_action(),
        "Renasce na lâmpada sem refazer a descida")
    under.hero.gear.hp = 88
    seal = await approach_capsule(under)
    if seal == null: return
    await wrong_round(seal)
    check(under.hero.gear.hp == 63 and seal.panel.visible and not router.is_transitioning,
        "Três erros descontam uma marca e mantêm a sala")
    await shot("refluxo")
    await ticks(95)
    await solve(seal,true)
    if not await arrived("CidadeFlutuante", 2): return
    city = root.get_node("CidadeFlutuante")
    check(city.hero.skate_gate.can_mount_skate(), "Cidade libera a prancha no retorno")
    check(city.hero.global_position.is_equal_approx(Vector2(252,170)) and city.hero.gear.hp == 63
        and city.run_state.return_marker == &"post_capsule_exit" and city.run_state.flags.book.page == 7
        and city.run_state.seal_solved and router.solved_seals.has(&"submundo_01_selo"),
        "Retorno avançado transporta o HP, o livro e o selo")
    await ticks(6)
    await shot("devolta")
    Input.action_press("move_right")
    await ticks(70)
    Input.action_release("move_right")
    check(not router.is_transitioning and city.hero.gear.hp == 62 and city.hero.is_on_floor()
        and absf(city.hero.position.x-city.hero.last_safe.x)<1.0, "Poço comum desconta 1 HP e devolve ao apoio")
    Input.action_press("move_left")
    await ticks(144)
    Input.action_release("move_left")
    check(not router.is_transitioning and not city.get_node("Rift").monitoring, "Selo gasto não reabre a fenda")
    change_scene_to_file(CITY)
    await scene_changed
    await ticks(6)

func rift() -> void:
    var city = root.get_node("CidadeFlutuante")
    check(router.solved_seals.is_empty(),"Nova tentativa não herda selo de outro jogo")
    city.hero.gear.hp = 17
    await cross("move_left")
    if not await arrived("Submundo", 3): return
    var under = root.get_node("Submundo")
    check(not under.hero.skate_gate.can_mount_skate(), "Fenda também bloqueia a prancha")
    check(under.hero.gear.hp == 17 and under.hero.facing == -1 and under.hero.sprite.flip_h
        and not under.run_state.flags.fell and under.run_state.return_marker == &"Fenda",
        "Fenda com 17 HP preserva vida, direção e destino")
    var seal = await approach_capsule(under)
    if seal == null: return
    var controls = under.get_node("Indicators/Controls")
    var safe := Rect2(36,18,280,170)
    controls.fit_controls(safe)
    var panel_bounds: Rect2 = seal.panel.get_global_transform_with_canvas() * Rect2(-144,-87,288,174)
    check(safe.encloses(panel_bounds),"Painel acompanha mudança de área segura com o puzzle aberto")
    controls.fit_controls(Rect2(0,0,384,216))
    await solve(seal,false)
    if not await arrived("CidadeFlutuante", 4): return
    city = root.get_node("CidadeFlutuante")
    check(city.hero.gear.hp == 17 and city.hero.global_position.is_equal_approx(Vector2(252,170))
        and city.run_state.checkpoint_id == &"Lamp" and city.run_state.run_seed == delivered[2].run_seed,
        "Cápsula preserva vida e semente mesmo ao chegar da fenda sem dano")

func approach_capsule(under: Node):
    var seal = under.get_node("SecretCapsule")
    Input.action_press("move_right")
    for i in 145:
        await physics_frame
        if seal.panel.visible:
            break
    Input.action_release("move_right")
    check(seal.panel.visible and seal.checkpoint and not router.is_transitioning,"Lâmpada e painel ativados por proximidade")
    if not seal.panel.visible:
        return null
    await ticks(3)
    await shot("selo")
    return seal

func press_seal(seal, index: int, touch: bool) -> void:
    if touch:
        var e := InputEventScreenTouch.new()
        e.position = seal.panel.get_global_transform_with_canvas()*seal.panel.button(index).get_center()
        e.pressed = true
        root.push_input(e,true)
        e.pressed = false
        root.push_input(e,true)
    else:
        var e := InputEventKey.new()
        e.keycode = KEY_1+index
        e.pressed = true
        root.push_input(e,true)
        e.pressed = false
        root.push_input(e,true)

func wrong_round(seal) -> void:
    for i in 3:
        press_seal(seal,1,true)
        press_seal(seal,1,true)
        check(seal.puzzle.remaining == [2,1,3][i], "Bloqueio de toque duplicado, erro %d" % (i+1))
        if i < 2:
            await ticks(48)

func solve(seal, touch: bool) -> void:
    for index in [0,2,1]:
        press_seal(seal,index,touch)
        await ticks(2)
    check(router.is_transitioning and router.consume_handoff_for_scene("res://invalido.tscn") == null,
        "Só o destino pode consumir o selo")
    router.notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT)
    router.notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_IN)

func fallback() -> void:
    var state := RunHandoffState.new()
    state.hp = 350
    state.max_hp = 80
    state.facing = 0
    state.return_marker = &"Ausente"
    router.request_transition(STAGE, state)
    if not await arrived("Stage01", 5): return
    var stage = root.get_node("Stage01")
    check(stage.hero.gear.hp == 80 and stage.hero.facing == 1 and stage.hero.origin == Vector2(128,216),
        "Marcador ausente usa spawn do cais e limita HP e direção")
    state.return_marker = &"Cais"
    state.hp = 47
    state.facing = -1
    router.request_transition(STAGE, state)
    if not await arrived("Stage01", 6): return
    stage = root.get_node("Stage01")
    check(stage.hero.origin == Vector2(168,216) and stage.hero.last_safe == stage.hero.origin
        and stage.hero.gear.hp == 47 and stage.hero.facing == -1, "Reentrada no cais restaura apoio e HP")
