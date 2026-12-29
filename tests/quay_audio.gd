extends SceneTree

var failures := 0
var checks := 0
var menu
var ui
var room

func _initialize() -> void:
    run.call_deferred()

func check(success: bool, label: String) -> void:
    checks += 1
    if not success:
        failures += 1
    print("OK " if success else "FALHA ", label)

func ticks(n := 2) -> void:
    for i in n:
        await process_frame

func photo(id: String) -> void:
    if "--foto" in OS.get_cmdline_user_args():
        await RenderingServer.frame_post_draw
        root.get_texture().get_image().save_png("res://build/qa/audio_" + id + ".png")

func key(code: Key) -> void:
    for down in [true,false]:
        var event := InputEventKey.new()
        event.keycode = code
        event.pressed = down
        root.push_input(event, true)

func click(point: Vector2, pressed := true) -> void:
    var event := InputEventMouseButton.new()
    event.position = point
    event.button_index = MOUSE_BUTTON_LEFT
    event.pressed = pressed
    root.push_input(event,true)

func finger(id: int, point: Vector2, pressed := true) -> void:
    var event := InputEventScreenTouch.new()
    event.index = id
    event.pressed = pressed
    event.position = point
    root.push_input(event, true)

func run() -> void:
    change_scene_to_file("res://scenes/stage_01.tscn")
    await scene_changed
    room = current_scene
    ui = room.get_node("Overlay/Controls")
    menu = room.get_node("Overlay/Settings")
    # Arquivo de ensaio único. O teste nunca escreve a preferência do usuário.
    menu.preferences_path = "user://qa_audio_%d.cfg" % OS.get_process_id()
    menu._volume(100)
    await ticks(6)
    check(not menu.opened and not paused and not ui.breath_visible, "HUD seca ao entrar")
    click(menu.gear_center)
    click(menu.gear_center, false)
    var position_before: Vector2 = room.enemy.position
    await ticks(8)
    check(paused and menu.opened and room.enemy.position == position_before, "Engrenagem congela a luta")
    click(Vector2(152,114))
    check(menu.volume == 25 and is_equal_approx(AudioServer.get_bus_volume_linear(0),0.25), "Clique altera o Master")
    var drag := InputEventMouseMotion.new()
    drag.position = Vector2(216,114)
    root.push_input(drag,true)
    click(Vector2(302,128),false)
    check(menu.volume == 65 and menu.dragging == -1, "Arraste ajusta o nível e solta fora do controle")
    await photo("volume")
    click(Vector2(259,149))
    click(Vector2(259,149), false)
    check(AudioServer.is_bus_mute(0) and menu.volume == 65, "Mute preserva a posição")
    await photo("mudo")
    menu._volume(100)
    menu.load_audio()
    check(menu.muted and menu.volume == 65 and AudioServer.is_bus_mute(0), "Volume e mute recuperados do arquivo")
    key(KEY_M)
    check(not AudioServer.is_bus_mute(0) and is_equal_approx(AudioServer.get_bus_volume_linear(0),0.65), "M volta ao volume anterior")
    key(KEY_LEFT)
    check(menu.volume == 60, "Teclado ajusta em 5 pontos")
    click(Vector2(112,114))
    click(Vector2(112,114), false)
    check(menu.volume == 0 and AudioServer.is_bus_mute(0), "Volume zero silencioso")
    key(KEY_M)
    check(menu.volume == 60 and not AudioServer.is_bus_mute(0), "M também sai de zero")
    key(KEY_ESCAPE)
    await ticks(3)
    check(not paused and room.enemy.position != position_before, "Esc devolve a luta")
    key(KEY_M)
    check(not paused and AudioServer.is_bus_mute(0), "Mute direto durante o jogo")
    key(KEY_ESCAPE)
    check(paused and menu.opened, "Esc abre o áudio")
    click(Vector2(275,62))
    click(Vector2(275,62),false)
    check(not paused, "Fechar pelo X")
    ui.touch = true
    await ticks()
    await photo("toque")
    finger(0, ui.stick_center + Vector2(30,0))
    finger(1, menu.gear_center)
    finger(1, menu.gear_center, false)
    check(menu.opened and ui.stick == -1 and not root.get_node("InputRouter").held(&"move_right"), "Abrir por toque libera analógico")
    finger(0,ui.stick_center,false)
    finger(1, Vector2(117,114))
    var motion := InputEventScreenDrag.new()
    motion.index = 1
    motion.position = Vector2(240,120)
    root.push_input(motion, true)
    finger(1, motion.position, false)
    check(menu.volume == 80 and not AudioServer.is_bus_mute(0), "Arrastar com o dedo ajusta o volume")
    finger(2,Vector2(252,149))
    finger(2,Vector2(252,149),false)
    check(AudioServer.is_bus_mute(0), "Silenciar por toque")
    finger(3, Vector2(40,88))
    finger(3, Vector2(40,88),false)
    check(not paused and not menu.opened and ui.fingers.is_empty(), "Fechar fora sem disparar golpe")
    ui.touch = false
    await breath()
    key(KEY_ESCAPE)
    # Desmontar ainda no painel também precisa liberar a pausa e os canais
    # antes da saída do executável, inclusive com renderização acelerada.
    var temp_config := ProjectSettings.globalize_path(menu.preferences_path)
    room.queue_free()
    await ticks(3)
    check(not paused and not is_instance_valid(room), "Fechar a cena libera o menu e a pausa")
    if DisplayServer.get_name() != "headless":
        var start := Time.get_ticks_msec()
        while Time.get_ticks_msec() - start < 120:
            await process_frame
    DirAccess.remove_absolute(temp_config)
    print("Fim áudio e HUD | verificacoes=",checks," | falhas=",failures)
    quit(1 if failures else 0)

func breath() -> void:
    # Zona sintética só para testar os limiares. A baía do cais é decorativa.
    var hero = room.hero
    var water := Area2D.new()
    room.add_child(water)
    hero.set_physics_process(false)
    hero.set_water(water,true)
    hero.machine.change(hero.State.SWIM)
    water.global_position = hero.global_position - Vector2(0, 29)
    check(not ui.breath_visible, "Superfície sem barra")
    water.position.y -= 1
    hero._swim(0,0,0.1)
    check(ui.breath_visible and hero.oxygen < hero.oxygen_seconds, "Fôlego acompanha a mesma profundidade que consome oxigênio")
    hero.oxygen = 1.2
    await ticks()
    await photo("folego")
    water.position.y += 1
    check(not ui.breath_visible and hero.oxygen < hero.oxygen_seconds, "Barra some ao emergir mesmo antes da recarga")
    hero.set_water(water,false)
    water.queue_free()
