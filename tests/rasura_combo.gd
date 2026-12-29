extends "res://tests/single_screen.gd"
## Exercita o mesmo InputRouter da arena. Nunca seta o quadro para simular um golpe.
var actions: Array[StringName] = []

func run() -> void:
    change_scene_to_file("res://scenes/sandbox/playground_combate.tscn")
    await scene_changed
    room = root.get_node("PlaygroundCombate")
    hero = room.hero
    foe = room.enemy
    foe.set_physics_process(false)
    ui = room.get_node("Overlay/Controls")
    await ticks(6)
    await low_walk()
    hero.sprite.animation_changed.connect(_record)
    await chain()
    await interruptions()
    await art()
    room.queue_free()
    await ticks(6)
    print("Fim combo | verificacoes=",checks," | falhas=",failures)
    quit(int(failures>0))

func _record() -> void:
    var clip: StringName = hero.sprite.animation
    if clip in [&"combo_1",&"combo_2",&"kick"]:
        actions.append(clip)

func low_walk() -> void:
    Input.action_press("move_right")
    await ticks(10)
    check(hero.sprite.animation == &"walk","Passada antes de abaixar")
    Input.action_press("down")
    await ticks(5)
    var ok := true
    for direction in ["move_right","move_left"]:
        Input.action_press(direction)
        await ticks(6)
        var poses := {}
        var x: float = hero.position.x
        for i in 24:
            poses[hero.sprite.frame] = true
            ok = ok and hero.sprite.animation==&"crouch_walk" and hero.sprite.flip_h==(direction=="move_left")
            ok = ok and hero.capsule.global_scale == Vector2.ONE and hero.capsule.shape.height == 29
            await ticks(1)
        check(poses.size()==24 and absf(absf(hero.position.x-x)-30.4)<0.1,
            "Passo baixo, 24 poses em 30,4 px %s"%direction)
        await photo("baixo_"+direction)
        Input.action_release(direction)
    check(ok,"Pivô e cápsula independentes nos dois sentidos")
    Input.action_release("down")
    await ticks(10)
    check(hero.sprite.animation==&"idle" and hero.capsule.shape.height==40,"Volta à guarda")
    hero.facing = 1

func beat(mobile: bool) -> void:
    if mobile:
        touch(3,ui.buttons[&"punch"][0],true)
        touch(3,Vector2.ZERO,false)
    else:
        key(KEY_J,true)
        Input.flush_buffered_events()
    await ticks(1)
    if not mobile:
        key(KEY_J,false)
        Input.flush_buffered_events()

func chain() -> void:
    hero.gear.adrenaline = 50
    await tap("punch",32)
    check(actions == [&"combo_1"] and not hero.action_locked,"Segurar não repete")
    actions.clear()
    hero.gear.adrenaline = 0
    for i in 3:
        await beat(false)
        await ticks(5)
    await ticks(33)
    check(actions == [&"combo_1",&"combo_2"] and hero.gear.adrenaline==0,"Sem carga, só dois socos %s"%[actions])
    actions.clear()
    hero.gear.stamina = 100
    hero.gear.adrenaline = 25
    for i in 3:
        await beat(false)
        await ticks(2)
    await ticks(55)
    check(actions==[&"combo_1",&"combo_2",&"kick"] and hero.gear.adrenaline==0,"Três batidas rápidas em 100 ms")
    actions.clear()
    hero.gear.stamina = 100
    hero.gear.adrenaline = 50
    ui.touch = true
    check(not ui.buttons.has(&"kick"),"Um só botão de ataque")
    await beat(true)
    await ticks(6)
    await beat(true)
    await ticks(9)
    await beat(true)
    await ticks(18)
    await photo("combo_toque")
    await beat(true)
    await ticks(18)
    await beat(true)
    await ticks(52)
    var full := [&"combo_1",&"combo_2",&"kick",&"combo_1",&"kick"]
    check(actions==full and hero.gear.adrenaline==0 and not hero.action_locked,"Alternância por toque e custo único %s"%[actions])
    ui.touch = false
    actions.clear()
    hero.gear.stamina = 100
    hero.gear.adrenaline = 25
    foe.position = hero.position+Vector2(30,0)
    foe.set_physics_process(true)
    await beat(false)
    await ticks(4)
    check(room.freeze_left>0 and foe.hp==36,"Primeiro soco e retenção local")
    await beat(false)
    await ticks(17)
    await beat(false)
    await ticks(39)
    check(actions==[&"combo_1",&"combo_2",&"kick"] and foe.hp==0 and hero.gear.adrenaline==20,
        "Contato real, 12+18+18, com entrada no hitstop. HP %d, carga %d"%[foe.hp,hero.gear.adrenaline])
    foe.set_physics_process(false)
    await ticks(16)

func interruptions() -> void:
    actions.clear()
    hero.gear.stamina = 100
    hero.gear.adrenaline = 50
    await beat(false)
    await ticks(3)
    await beat(false)
    hero.inputs.notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT)
    await ticks(8)
    hero.inputs.notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_IN)
    await ticks(13)
    await beat(false)
    await ticks(30)
    check(actions == [&"combo_1",&"combo_1"],"Foco descarta fila e elo anterior")
    actions.clear()
    await tap("kick")
    check(actions.is_empty(),"Ação antiga não fura a sequência")
    await beat(false)
    await ticks(3)
    await beat(false)
    hero.take_damage(10,hero.position+Vector2.RIGHT*20)
    check(hero.sprite.animation==&"hurt","Reação de dano a pé")
    await ticks(38)
    check(actions==[&"combo_1"] and hero.can_start_action(),"Dano cancela fila sem prender o canal")
    var saved: Dictionary = hero.gear.snapshot()
    hero.gear.adrenaline = 0
    hero.gear.restore(saved)
    check(hero.gear.adrenaline==50,"Carga preservada na transferência")

func art() -> void:
    var bank: SpriteFrames = hero.sprite.sprite_frames
    var tool = load("res://tools/slice_rasura_sheets.gd")
    var ok := true
    var drift := 0.0
    for clip in tool.ACTIONS:
        ok = ok and bank.has_animation(clip) and bank.get_frame_count(clip)>0
        var atlas := (bank.get_frame_texture(clip,0) as AtlasTexture).atlas
        ok = ok and atlas.resource_path == "res://assets/rasura/sheets/%s.png"%clip
        var sheet := atlas.get_image()
        for i in bank.get_frame_count(clip):
            var t := bank.get_frame_texture(clip,i) as AtlasTexture
            var frame := sheet.get_region(Rect2i(t.region))
            ok = ok and t.has_meta(&"jacket_mask") and frame.get_size()==tool.CELL and frame.get_pixel(0,0).a==0 and frame.get_used_rect().has_area()
            if clip=="crouch_walk":
                ok = ok and frame.get_used_rect().end.y==100 and frame.get_used_rect().position.y>=42
                # A ponta de apoio recua em sentido oposto ao avanço do corpo.
                var x := 140
                while x>48 and frame.get_pixel(x,99).a<0.25:
                    x-=1
                var toe := x*0.5 + (i%12)*76.0/60.0
                drift = maxf(drift,absf(toe-60.0))
    check(drift<0.65,"Desvio máximo da ponta apoiada %.3f px"%drift)
    check(ok and hero.sprite.offset==Vector2(0,-48),"19 folhas com máscara e pés sem corte")
    var pic := Image.create(12,12,false,Image.FORMAT_RGBA8)
    pic.fill(Color("222226"))
    pic.fill_rect(Rect2i(3,2,5,5),Color("00c3ef"))
    pic.set_pixel(5,4,Color("222226"))
    tool.clear_background(pic)
    pic.fill_rect(Rect2i(0,8,12,4),Color("008acf"))
    tool.clear_swim_band(pic)
    check(pic.get_pixel(5,4).a==1 and pic.get_pixel(4,3).a==1 and pic.get_pixel(1,1).a==0 and pic.get_pixel(6,8).a==0,
        "Fundo e faixa de nado removidos, jaqueta e interior preservados")
    var balloon := Control.new()
    balloon.hide()
    room.add_child(balloon)
    var face := preload("res://scenes/combat/rasura_portrait.tscn").instantiate()
    face.bubble = balloon
    room.add_child(face)
    var idle: bool = face.animation==&"portrait_idle" and not face.is_playing()
    balloon.show()
    var speaking: bool = face.animation==&"portrait_talk" and face.is_playing()
    balloon.hide()
    check(idle and speaking and not face.is_playing() and face.animation==&"portrait_idle","Retrato só fala durante o balão")
