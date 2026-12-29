extends "res://tests/transition_router.gd"
## Testa o caminho do F5 com os colisores e os comandos reais.

func tap(action: StringName, frames := 2) -> void:
    Input.action_press(action)
    await ticks(frames)
    Input.action_release(action)
    await ticks(1)

func run() -> void:
    router = root.get_node("TransitionRouter")
    router.scene_ready_for_handoff.connect(func(state): delivered.append(state))
    router.transition_failed.connect(func(_path, error): errors.append(error))
    var main: String = ProjectSettings.get_setting("application/run/main_scene")
    check(main == STAGE, "Abertura pelo projeto usa a Fase 01")
    change_scene_to_file(main)
    await scene_changed
    await ticks(10)
    await traverse()
    check(errors.is_empty() and not router.is_transitioning and not paused and Engine.time_scale == 1,
        "Roteador e relógio livres no fim")
    for action in ["move_right", "move_left", "run", "jump"]:
        Input.action_release(action)
    for scene in ["Stage01","Submundo"]:
        var level := root.get_node_or_null(scene)
        if level: level.queue_free()
    await ticks(12)
    print("Fim rota F5 | verificacoes=", checks, " | falhas=", failures)
    quit(int(failures > 0))

func climb_marquee() -> void:
    Input.action_press("jump")
    await ticks(4)
    Input.action_press("move_left")
    await ticks(17)
    Input.action_release("jump")
    await tap("jump", 13)
    for i in 48:
        if router.is_transitioning or root.get_node("Stage01").hero.position.x < 32:
            break
        await ticks(1)
    Input.action_release("move_left")
    await ticks(5)

func traverse() -> void:
    var stage = root.get_node("Stage01")
    var seed_before: int = stage.run_state.run_seed
    check(not stage.standalone and stage.get_node("Ground/Mud").monitoring and stage.get_node("Rift").monitoring,
        "Lama e fenda ativas sem iniciar uma segunda arena")
    await shot("fase01")
    await tap("equip_bat")
    await tap("special")
    await ticks(40)
    check(stage.hero.gear.durability[2] == 90, "Taco gasta dez antes de viajar")
    await climb_marquee()
    if not await arrived("Submundo", 1): return
    var under = root.get_node("Submundo")
    check(under.run_state.return_scene_path == STAGE and under.run_state.checkpoint_id == &"Marquise"
        and under.hero.gear.hp == 100 and not under.hero.skate_gate.can_mount_skate(),
        "A marquise leva ao lodo sem dano e guarda a origem real")
    check(under.hero.walk_speed == 134 and under.hero.run_speed == 204
        and under.hero.gear.mode == under.hero.Mode.BAT and under.hero.gear.durability[2] == 90,
        "Perfil de locomoção e taco preservados na descida")
    await tap("ride")
    check(under.get_node("Indicators/SkateLock").visible and under.hero.state == under.hero.State.MOVE,
        "Bloqueio do skate visível no Submundo")
    await shot("fase01_lodo")
    var seal = await approach_capsule(under)
    if not seal: return
    await wrong_round(seal)
    check(under.hero.gear.hp == 75 and not under.get_node("Indicators").visible and seal.panel.visible,
        "Painel exclusivo e penalidade local de 25 HP")
    await ticks(94)
    await solve(seal, true)
    if not await arrived("Stage01", 2): return
    stage = root.get_node("Stage01")
    await ticks(6)
    var p = stage.hero
    check(stage.run_state.run_seed == seed_before and stage.run_state.seal_solved and not stage.get_node("Rift").monitoring
        and p.gear.hp == 75 and p.gear.durability[2] == 90 and p.gear.mode == p.Mode.BAT
        and p.position.distance_to(stage.get_node("Ground/Markers/post_capsule_exit").position) < 1,
        "Selo retorna ao cais avançado com a mesma vida, arma, desgaste e tentativa")
    check(get_nodes_in_group("enemies") == [stage.enemy] and get_nodes_in_group("player") == [p],
        "Um Rasura e um Borrador após a troca")
    await shot("fase01_retorno")
    await climb_marquee()
    await ticks(42)
    check(not router.is_transitioning and delivered.size() == 2 and p.is_on_floor() and p.position.y < 160,
        "Cruzar novamente a fenda resolvida não repete a viagem")
    # Isole a travessia sem alterar o piso ou a posição do jogador.
    stage.enemy.take_hit(stage.enemy.hp,1)
    await ticks(8)
    Input.action_press("move_right")
    await ticks(46)
    await tap("equip_skate")
    await tap("ride")
    var rode := false
    var dismounted := false
    for i in 140:
        rode = rode or p.state == p.State.RIDE
        if not p.skate_gate.can_mount_skate() and p.state == p.State.MOVE and not dismounted:
            dismounted = true
            await shot("fase01_desmontagem")
        if p.gear.hp < 75: break
        await ticks(1)
    Input.action_release("move_right")
    check(rode and dismounted, "Saída da marquise e desmontagem no lodo do F5")
    await ticks(6)
    check(p.gear.hp == 74 and p.is_on_floor() and p.position.x < 432 and p.position.x > 395
        and delivered.size() == 2 and not router.is_transitioning, "Poço comum devolve ao último apoio, sem reabrir o selo")
    await ticks(88)
    check(stage.enemy.is_targetable(), "Borrador volta após a travessia")
    stage.enemy.position = Vector2(458, 218)
    await ticks(28)
    check(not stage.enemy.is_targetable(), "A queda do Borrador aciona o ciclo de baixa")
    await ticks(185)
    check(stage.enemy.is_targetable() and stage.enemy.hp == stage.enemy.max_hp and stage.enemy.position.y < 218,
        "O Borrador volta ao cais mesmo após cair")
