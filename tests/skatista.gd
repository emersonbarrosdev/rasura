extends "res://tests/stage_01.gd"
## Testa comandos na cena de campanha, sem chamar take_damage nos alvos.

var vistos := {}
var trilha := 0

func registrar() -> void:
    vistos[h.sprite.animation] = true
    var copias := 0
    for eco in h.trail.copies:
        if eco.visible: copias += 1
    trilha = maxi(copias,trilha)

func tocar(acao: StringName, passos := 2) -> void:
    Input.action_press(acao)
    await ticks(passos)
    Input.action_release(acao)
    await ticks(1)

func toque_em(ponto: Vector2) -> void:
    for pressionado in [true,false]:
        var evento := InputEventScreenTouch.new()
        evento.index = 1
        evento.position = ponto
        evento.pressed = pressionado
        root.push_input(evento,true)
        await ticks(2)

func conferir_toque() -> void:
    var painel = j.game_hud
    painel.force_show_touch_controls = true
    await ticks(2)
    var botoes = painel.actions
    for nome in ["BtnPunch","BtnKick","BtnCycle","BtnAttack"]:
        var botao = botoes.get_node(nome)
        await toque_em(botao.get_global_transform_with_canvas()*Vector2(16,16))
        match nome:
            "BtnPunch": verificar(h.sprite.animation == &"punch","Soco por toque")
            "BtnKick": verificar(h.sprite.animation == &"kick","Chute por toque")
            "BtnCycle": verificar(h.gear.mode == h.Mode.YOYO,"Troca por toque")
            "BtnAttack": verificar(h.sprite.animation == &"special_yoyo","Especial por toque")
        await ticks(38)
    await toque_em(d.pulso._atalho(2).get_center())
    verificar(j.modo == "pausa","Pausa por toque")
    j.mudar("jogo")
    painel.force_show_touch_controls = false
    await ticks(2)
    verificar(not painel.touch_controls.visible,"Sem controles de toque no PC")

func executar() -> void:
    if not OS.get_cmdline_user_args().has("--ensaio"):
        quit(1)
        return
    change_scene_to_file("res://scenes/levels/sete_pontes.tscn")
    await scene_changed
    j = current_scene
    d = j.distrito
    f = d.fase
    h = j.heroi
    await ticks(8)
    h.sprite.animation_changed.connect(registrar)
    h.trail.visibility_changed.connect(registrar)
    var treino = load("res://scenes/combat/player_sheets.tscn").instantiate()
    var banco = treino.get_node("Visual/Silhouette").sprite_frames
    verificar(h.sprite.sprite_frames == banco and h.sprite.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "Mesmo atlas e Nearest do treino")
    verificar(get_nodes_in_group("player").size()==1 and not h.is_physics_processing(), "Um jogador com passo único")
    var controle := preload("res://scripts/player_sheet_controller.gd")
    verificar(is_instance_of(h, controle) and h.capsule.global_scale == Vector2.ONE, "Controlador compartilhado e colisão independente na fase")
    for nome in ["playground", "combat_skate", "levels/combat_lab"]:
        var sala = load("res://scenes/"+nome+".tscn").instantiate()
        var atleta = sala.get_node("Player")
        var desenho = atleta.get_node("Visual/Silhouette")
        verificar(is_instance_of(atleta, controle) and desenho.sprite_frames == banco and
            desenho.offset == h.sprite.offset and desenho.scale == h.sprite.scale and
            desenho.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST and
            atleta.get_node("PlayerIdleController").get_script() == h.idle_controller.get_script(),
            "Mesmo skatista, pivô e manobras em "+nome)
        sala.free()
    treino.free()
    verificar(h.get_node_or_null("SkateSlam")==null and h.get_node_or_null("YoyoWeapon")==null and
        h.get_node_or_null("SocoIngles")==null and h.get_node_or_null("Taco")==null,"Sem nós de golpes duplicados")
    var repouso = h.idle_controller
    verificar(repouso.initial_wait_time==20.0 and repouso.between_tricks_delay==2.0, "Tempos de espera do treino")
    repouso.reset_cycle()
    await ticks(1199)
    verificar(not repouso.is_active(), "Repouso até completar os 20 segundos")
    await ticks(5)
    verificar(repouso.is_active() and h.sprite.animation in [&"idle_kickflip",&"idle_shove_it"], "Primeira manobra no cais")
    var anterior: int = h.sprite.frame
    j.mudar("pausa")
    await ticks(16)
    verificar(repouso.is_active() and h.sprite.frame==anterior, "Pausa preserva a manobra")
    j.mudar("jogo")
    await ticks(66)
    verificar(repouso.is_active() and h.sprite.frame>anterior, "Retomada da manobra")
    await foto("manobra")
    verificar(repouso.screen_booger_splat.is_connected(j.game_hud.spawn_screen_booger), "Peteleco ligado à tela do cais")
    for b in f.encontros:
        verificar(b.sprite.sprite_frames.resource_path=="res://art/criaturas/borrador.tres", "Criatura de tinta "+str(b.name))
    await tocar("move_right",10)
    verificar(not repouso.is_active() and h.sprite.animation==&"walk","Direcional interrompe a manobra")
    await tocar("move_left",8)
    verificar(h.sprite.flip_h and vistos.has(&"walk"), "Passada e inversão")
    await tocar("jump",9)
    await tocar("jump",8)
    verificar(h.saltos==2 and h.velocity.y<0, "Pulo duplo")
    await ticks(40)
    verificar(h.is_on_floor() and h.capsule.global_scale==Vector2.ONE, "Pouso sem escalar a colisão")
    await tocar("dash")
    for n in 8:
        registrar()
        await ticks(1)
    verificar(vistos.has(&"dash") and trilha>=3,"Dash e ecos")
    await ticks(23)
    await tocar("ride")
    await tocar("move_right",15)
    verificar(h.state==h.State.RIDE and vistos.has(&"skate_ride"),"Remada")
    await tocar("kick")
    verificar(h.state==h.State.AIR_KICK and is_instance_valid(h.sliding_board),"Chute deixa a prancha à frente")
    await ticks(58)
    await tocar("punch")
    await ticks(19)
    await tocar("kick")
    await ticks(21)
    verificar(vistos.has(&"punch") and vistos.has(&"kick"),"Soco e chute")
    Input.action_press("weapon_wheel")
    await ticks(3)
    verificar(d.roda.aberto and h.arsenal.selecionando,"Roda pausa o controle do skatista")
    d.roda.tela.highlight(2)
    await ticks(3)
    Input.action_release("weapon_wheel")
    await ticks(3)
    verificar(h.gear.mode == h.Mode.BAT and not d.roda.aberto,"Roda equipa o taco do treino")
    await tocar("equip_skate")
    await conferir_toque()
    await isolar(64,132,0)
    await tocar("equip_skate")
    await tocar("special")
    await tocar("equip_yoyo")
    verificar(h.gear.mode==h.Mode.SKATE and h.action_locked,"Arremesso bloqueia outra ferramenta")
    await ticks(48)
    verificar(h.state==h.State.MOVE and absf(h.position.x-64)<1 and h.skate.current_durability==88,"Erro sem dash e desgaste de 12")
    await isolar(215,132,0)
    var o = f.oponente
    verificar(is_instance_valid(o),"Alvo real do cais")
    if o:
        await tocar("equip_skate")
        Input.action_press("move_right")
        for i in 90:
            if o.position.x-h.position.x<132: break
            await ticks(1)
        Input.action_release("move_right")
        await tocar("special")
        for i in 88:
            if f.encontro>0 or h.state==h.State.MOVE: break
            if i==17: await foto("combo")
            await ticks(1)
        verificar(vistos.has(&"special_combo") and o.vida<o.max_hp, "Arremesso, contato, dash e combo")
    await isolar(1722,70,2)
    await ticks(9)
    verificar(h.has_red_jacket and h.max_hp>=5 and vistos.has(&"powerup_burst"),"Jaqueta na rota alta")
    await foto("jaqueta")
    d.praticar_vespera()
    await ticks(68)
    if d.cisterna:
        var boss = d.cisterna.chefe
        var inicial: int = boss.current_hp
        var lado = "move_right" if boss.global_position.x>h.global_position.x else "move_left"
        Input.action_press(lado)
        for n in 100:
            if absf(boss.global_position.x-h.global_position.x)<84.0: break
            await ticks(1)
        Input.action_release(lado)
        await tocar("equip_yoyo")
        await tocar("special")
        await ticks(31)
        verificar(boss.current_hp<inicial and vistos.has(&"special_yoyo"),"Especial real contra Véspera")
    else:
        verificar(false,"Arena de Véspera")
    f.tentativa.restaurar(["bat_heavy","knuckle_fury","yoyo_speed"])
    verificar(h.ioio_turbo and h.punhos_rapidos and h.taco_reforcado,"Melhorias aplicadas ao único controlador")
    print("Fim skatista | falhas=",erros)
    current_scene.queue_free()
    await process_frame
    quit(int(erros>0))
