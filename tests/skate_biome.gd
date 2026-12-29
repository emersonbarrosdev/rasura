extends SceneTree
## Mede os pixels nos atlas importados e exercita o mesmo Player nas salas reais.
var photos := "--foto" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless"
var checks := 0
var failures := 0
var denials := 0

func _initialize() -> void:
    run.call_deferred()

func check(ok: bool, label: String) -> void:
    checks += 1
    if not ok:
        failures += 1
    print("OK " if ok else "FALHA ",label)

func ticks(n: int) -> void:
    for i in n:
        await physics_frame

func tap(key: StringName) -> void:
    Input.action_press(key)
    await physics_frame
    Input.action_release(key)
    await physics_frame

func shot(label: String) -> void:
    if photos:
        await RenderingServer.frame_post_draw
        root.get_texture().get_image().save_png("res://build/qa/skate_"+label+".png")

func audit(p) -> void:
    var bank: SpriteFrames = p.sprite.sprite_frames
    var atlas := {}
    var wheels := true
    var clean := true
    for clip in [&"walk",&"run",&"skate_ride",&"skate_brake",&"ride_look_around",&"ride_nose_pick"]:
        for frame in bank.get_frame_count(clip):
            var tex := bank.get_frame_texture(clip,frame) as AtlasTexture
            if not atlas.has(tex.atlas):
                atlas[tex.atlas] = tex.atlas.get_image()
            var cell: Image = atlas[tex.atlas].get_region(Rect2i(tex.region))
            if clip in [&"walk",&"run"]:
                # A prancha faz uma linha contínua de mais de 50 px abaixo das solas.
                for y in range(89,94):
                    var span := 0
                    for x in range(53,140):
                        span = span+1 if cell.get_pixel(x,y).a > 0.4 else 0
                        clean = clean and span < 50
            else:
                for x in [75,116]:
                    wheels = wheels and cell.get_pixel(x,99).a > 0.4 and cell.get_pixel(x,100).a < 0.1
    check(clean, "Andar e correr sem prancha nos 42 recortes")
    check(wheels, "Rodas terminam na linha 99 na remada, freio e gestos de espera")
    var last := bank.get_frame_count(&"skate_mount")-1
    var aligned := last == 6 and bank.get_frame_count(&"skate_dismount")==7
    # Folhas independentes. Compare os pixels de cada par em ordem inversa.
    var up := (bank.get_frame_texture(&"skate_mount",0) as AtlasTexture).atlas.get_image()
    var down := (bank.get_frame_texture(&"skate_dismount",0) as AtlasTexture).atlas.get_image()
    for i in range(last+1):
        var a := bank.get_frame_texture(&"skate_mount",i) as AtlasTexture
        var b := bank.get_frame_texture(&"skate_dismount",last-i) as AtlasTexture
        aligned = aligned and up.get_region(Rect2i(a.region)).get_data()==down.get_region(Rect2i(b.region)).get_data()
    check(aligned, "Entrada e saída compartilham os mesmos sete apoios")
    check(p.sprite.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST and p.sprite.offset == Vector2(0,-48)
        and p.wheel_contact.global_position == p.global_position and p.capsule.global_scale == Vector2.ONE,
        "Filtro, pivô e escala da cápsula independentes")

func run() -> void:
    change_scene_to_file("res://scenes/stage_01.tscn")
    await scene_changed
    var start := Engine.get_physics_frames()
    await ticks(5)
    var p = root.get_node("Stage01").hero
    audit(p)
    var strip = root.get_node("Stage01/Ground/Mud")
    check(strip.monitoring and strip.visible and not root.get_node("Stage01").standalone,
        "F5 inclui a faixa de lama visível e ativa no cais")
    await tap("ride")
    check(p.skate_gate.can_mount_skate() and p.sprite.animation == &"skate_mount","Montagem no cais")
    await ticks(16)
    check(p.sprite.animation == &"skate_ride" and p.sprite.frame == 0 and p.is_on_floor(),"Apoio estável, sem remada em repouso")
    await shot("apoio")
    Input.action_press("move_left")
    await ticks(19)
    check(p.sprite.flip_h and p.sprite.animation == &"skate_ride" and p.sprite.frame > 0,"Remada à esquerda")
    await shot("remada")
    Input.action_press("move_right")
    Input.action_release("move_left")
    await ticks(23)
    check(not p.sprite.flip_h and p.sprite.animation == &"skate_ride","Virada e remada à direita")
    Input.action_release("move_right")
    await ticks(32)
    await tap("ride")
    check(p.sprite.animation == &"skate_dismount","Saída pelo clipe de desmontagem")
    await ticks(15)
    check(p.state == p.State.MOVE and p.sprite.animation == &"idle","Volta ao controle a pé")
    await tap("ride")
    await ticks(4)
    await tap("ride")
    check(p.sprite.animation == &"skate_dismount" and p.sprite.frame > 2,"Inversão sem repetir o início")
    await ticks(12)
    check(p.state == p.State.MOVE,"Desmontagem curta não prende o controle")
    await tap("ride")
    await ticks(15)
    await tap("ride")
    await tap("jump")
    check(p.velocity.y < 0 and p.state == p.State.MOVE,"Pulo interrompe a saída do skate")
    await ticks(44)
    await tap("ride")
    await ticks(15)
    await tap("jump")
    await tap("ride")
    check(p.state == p.State.RIDE and p.sprite.animation == &"skate_flip" and p.dismount_requested,
        "F no ar conserva a prancha até o apoio")
    for i in 55:
        if p.sprite.animation == &"skate_dismount": break
        await physics_frame
    check(p.is_on_floor() and p.sprite.animation == &"skate_dismount", "Saída começa no contato com o chão")
    await ticks(15)
    if photos:
        await tap("ride")
        await ticks(3648 - (Engine.get_physics_frames()-start))
        await shot("minuto")
        check(p.is_on_floor() and p.capsule.global_scale == Vector2.ONE,"Ensaio no cais aos 60,8 s")

    change_scene_to_file("res://scenes/levels/submundo.tscn")
    await scene_changed
    await ticks(6)
    var under = root.get_node("Submundo")
    p = under.hero
    var icon = under.get_node("Indicators/SkateLock")
    check(not p.skate_gate.can_mount_skate() and icon.is_visible_in_tree(),"Regra da sala ativa ao abrir diretamente")
    p.skate_gate.skate_blocked.connect(func(reason: StringName):
        if reason == &"biome_locked": denials += 1)
    var charge: float = p.gear.special
    var board: int = p.gear.durability[p.Mode.SKATE]
    await shot("lodo")
    await tap("ride")
    await shot("bloqueado")
    await tap("equip_skate")
    await tap("special")
    check(denials == 1 and icon.flash > 0.0 and p.state == p.State.MOVE and not is_instance_valid(p.cast)
        and p.gear.special == charge and p.gear.durability[p.Mode.SKATE] == board,"F, 1 e C em sequência geram um aviso sem gasto nem arremesso")
    await ticks(28)
    await tap("special")
    check(denials == 2 and icon.flash > 0.0 and not is_instance_valid(p.cast),
        "Novo aviso depois do intervalo da política")
    var ctrl = p.idle_controller
    check(not ctrl._available(ctrl.FLIP) and not ctrl._available(ctrl.SHOVE) and ctrl._available(ctrl.LOOK),
        "Repouso mantém gestos sem manobras de skate")
    var x: float = p.position.x
    Input.action_press("move_right")
    await tap("ride")
    await ticks(10)
    Input.action_release("move_right")
    check(p.position.x > x+6 and p.state == p.State.MOVE,"Bloqueio não cancela movimento")
    await tap("jump")
    check(p.velocity.y < 0,"Salto a pé")
    await ticks(44)
    await tap("punch")
    check(p.sprite.animation == &"combo_1","Soco disponível")
    await ticks(20)
    await tap("equip_bat")
    await tap("special")
    check(p.sprite.animation == &"special_bat","Especial do taco disponível")
    await ticks(34)
    await tap("cycle")
    await tap("special")
    check(p.sprite.animation == &"special_yoyo","Ciclo pula o skate e preserva o io-iô")
    await ticks(34)
    # A galeria de ensaio é seca. Instancie a zona real apenas neste teste.
    var water := preload("res://scenes/levels/water_zone.tscn").instantiate()
    water.position = p.position - Vector2(100,35)
    under.add_child(water)
    await ticks(9)
    await tap("ride")
    check(p.state == p.State.SWIM and p.sprite.animation == &"swim" and icon.flash > 0,"Nado continua ao tentar montar na água")
    print("Fim skate e bioma | verificacoes=",checks," | falhas=",failures)
    quit(0 if failures == 0 else 1)
