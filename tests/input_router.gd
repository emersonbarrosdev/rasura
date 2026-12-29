extends "res://tests/single_screen.gd"
## As coordenadas são locais ao HUD. As margens simuladas estão em pixels do aparelho.
var router
var menu
var gate_icon

func run() -> void:
    change_scene_to_file("res://scenes/sandbox/playground_combate.tscn")
    await scene_changed
    router = root.get_node("InputRouter")
    room = root.get_node("PlaygroundCombate")
    hero = room.hero
    ui = room.get_node("Overlay/Controls")
    menu = room.get_node("Overlay/Settings")
    room.enemy.set_physics_process(false)
    await ticks(6)
    ui.touch = true
    check(is_equal_approx(router.jump_buffer_sec,0.12) and is_equal_approx(router.attack_buffer_sec,0.10),
        "Janelas de 120 ms e 100 ms na bancada")
    await area()
    await mixed()
    await focus()
    await timing()
    await parity()
    change_scene_to_file("res://scenes/levels/submundo.tscn")
    await scene_changed
    hero = root.get_node("Submundo").hero
    ui = root.get_node("Submundo/Indicators/Controls")
    ui.touch = true
    gate_icon = root.get_node("Submundo/Indicators/SkateLock")
    await ticks(5)
    touch(2, ui.buttons[&"ride"][0], true)
    touch(3, ui.buttons[&"punch"][0], true)
    await ticks(2)
    check(not ui.skate_allowed and gate_icon.visible and gate_icon.flash > 0 and hero.sprite.animation == &"combo_1",
        "Botão de skate riscado e soco simultâneo no lodo")
    await photo("entrada_submundo")
    touch(2,Vector2.ZERO,false)
    touch(3,Vector2.ZERO,false)
    await ticks(17)
    touch(4,ui.buttons[&"jump"][0],true)
    await ticks(2)
    check(hero.velocity.y < 0 and not hero.action_locked,"Pulo por toque continua disponível no lodo")
    touch(4,Vector2.ZERO,false)
    print("Fim entrada | verificacoes=",checks," | falhas=",failures)
    quit(int(failures > 0))

func area() -> void:
    var transform := Transform2D(Vector2(5,0),Vector2(0,5),Vector2(240,0))
    var canvas := Rect2(0,0,384,216)
    var screen: Transform2D = root.get_screen_transform()
    var physical: Rect2 = screen * Rect2(12, 8, 360, 196)
    check(ui.logical_safe_area(physical, ui._hud_to_screen()).is_equal_approx(Rect2(12, 8, 360, 196)),
        "Escala real da janela e barras do Viewport aplicadas no HUD")
    check(ui.logical_safe_area(Rect2(128,0,2272,1080),transform).is_equal_approx(canvas),
        "Recorte fora do canvas em 20:9 sem margem duplicada")
    var bounds: Rect2 = ui.logical_safe_area(Rect2(310,60,1720,975),transform)
    check(bounds.is_equal_approx(Rect2(14,12,344,195)), "Transformação física para unidades lógicas")
    ui.fit_controls(bounds)
    await ticks(2)
    var centers: Array[Vector2] = [ui.gear_center]
    var clear := true
    var responsive := true
    for action: StringName in ui.buttons:
        var pos: Vector2 = ui.buttons[action][0]
        for center in centers:
            clear = clear and center.distance_to(pos) > 2*ui.button_radius
        centers.append(pos)
        for side in [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP]:
            var edge: Vector2 = pos + side*(ui.button_radius-0.25)
            touch(5,edge,true)
            responsive = responsive and ui.fingers.get(5)==action
            touch(5,Vector2.ZERO,false)
    for p in centers:
        clear = clear and bounds.grow(-ui.button_radius).has_point(p)
    check(clear and bounds.grow(-ui.pad_radius).has_point(ui.stick_center),
        "Alvos separados e contidos no recorte")
    check(responsive and ui.fingers.is_empty(),"24 bordas de botões disparam apenas a ação esperada e soltam fora")
    ui.release_controls()
    touch(6,Vector2(380,210),true)
    check(ui.fingers.is_empty() and ui.stick == -1, "Recorte externo ignorado")
    await photo("entrada_area")
    touch(6,ui.stick_center+Vector2(30,0),true)
    root.size_changed.emit()
    check(ui.stick == -1 and not router.held(&"move_right"), "Redimensionar cancela o dedo antigo")

func mixed() -> void:
    touch(0,ui.stick_center+Vector2(3,0),true)
    check(router.axis(&"move_left",&"move_right")==0.0, "Zona morta central")
    touch(0,Vector2.ZERO,false)
    Input.action_press("move_right")
    touch(0,ui.stick_center+Vector2(28,0),true)
    touch(0,Vector2.ZERO,false)
    await ticks(2)
    check(hero.velocity.x>0 and Input.is_action_pressed("move_right"), "Soltar toque não cancela tecla")
    Input.action_release("move_right")
    await ticks(12)
    var pos: Vector2 = ui.buttons[&"jump"][0]
    touch(0,pos,true)
    touch(1,pos,true)
    touch(0,Vector2.ZERO,false)
    await ticks(1)
    check(router.held(&"jump") and hero.velocity.y < 0, "Dois dedos no mesmo botão conservam o último")
    touch(1,Vector2.ZERO,false)
    await ticks(42)
    touch(0,ui.buttons[&"punch"][0],true)
    touch(0,Vector2.ZERO,false)
    await ticks(1)
    check(hero.attack==&"combo_1", "Toque curto entre passos de física é registrado")
    await ticks(20)

func focus() -> void:
    touch(0,ui.stick_center+Vector2(33,0),true)
    touch(1,ui.buttons[&"ride"][0],true)
    Input.action_press("jump")
    hero.buffer_left = 0.1
    hero.dash_buffer_left = 0.1
    room.enemy.take_hit(1,1)
    router.notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT)
    router.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
    router.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
    var at: Vector2 = hero.position
    var sample := 0.0
    var tween: Tween = hero.create_tween()
    tween.tween_property(hero.sprite,"modulate:a",0.5,0.05)
    sample = hero.sprite.modulate.a
    await ticks(8)
    check(paused and hero.position==at and room.freeze_left==0 and hero.sprite.modulate.a==sample,
        "Foco pausa luta e tween, libera hitstop e mantém o apoio")
    check(ui.fingers.is_empty() and ui.stick==-1 and not router.held(&"ride") and not router.held(&"jump")
        and hero.buffer_left==0 and hero.dash_buffer_left==0, "Limpeza de gesto, tecla e buffers")
    tween.kill()
    router.notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_IN)
    check(paused, "Foco parcial não reativa a simulação")
    router.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
    check(paused, "Foco volta sem adiantar a retomada do aplicativo")
    router.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
    await ticks(6)
    check(not paused and hero.state==hero.State.MOVE and hero.position.distance_to(at)<0.1,
        "Retoma sem pulo, deslocamento ou montagem fantasma")
    menu._toggle()
    router.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
    router.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
    check(paused and menu.opened, "Preserva a pausa escolhida pelo jogador")
    menu._toggle()
    await ticks(3)

func timing() -> void:
    await tap("punch")
    await ticks(8)
    await tap("punch",1)
    await ticks(5)
    check(hero.attack==&"combo_2" and hero.action_locked, "Soco antecipado entra na primeira janela livre")
    await ticks(26)
    await tap("punch")
    check(hero.attack==&"combo_1", "Janela expirada volta ao primeiro elo")
    await ticks(24)
    room.enemy.take_hit(1,1)
    touch(1,ui.buttons[&"jump"][0],true)
    await ticks(6)
    check(hero.velocity.y<0, "Pulo durante hitstop chega após a retenção")
    touch(1,Vector2.ZERO,false)
    await ticks(40)

func parity() -> void:
    var peaks: Array[float] = []
    var start: float = hero.position.y
    for device in 3:
        var event := InputEventJoypadButton.new()
        event.button_index = JOY_BUTTON_A
        event.pressed = true
        if device==0: key(KEY_SPACE,true)
        elif device==1: Input.parse_input_event(event)
        else: touch(9,ui.buttons[&"jump"][0],true)
        var peak := 0.0
        for i in 41:
            await physics_frame
            peak = maxf(peak,start-hero.position.y)
        peaks.append(peak)
        if device==0: key(KEY_SPACE,false)
        elif device==1:
            event.pressed = false
            Input.parse_input_event(event)
        else: touch(9,Vector2.ZERO,false)
        await ticks(7)
    check(peaks.min()>50 and peaks.max()-peaks.min()<0.2 and hero.capsule.global_scale==Vector2.ONE,
        "Alturas de salto em px, teclado, controle e toque %s" % [peaks])
