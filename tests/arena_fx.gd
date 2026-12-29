extends SceneTree
## Exercita os sinais reais do cais, inclusive na pausa e com o relógio já alterado.
const Burst := preload("res://scripts/fx/ink_burst.gd")
var room
var checks := 0
var failures := 0
var deaths := 0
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

func effects() -> Array:
    return room.get_children().filter(func(n): return n is Burst)

func run() -> void:
    change_scene_to_file("res://scenes/stage_01.tscn")
    await scene_changed
    room = current_scene
    await ticks(6)
    var original_scale := Engine.time_scale
    Engine.time_scale = 0.75
    await player_hit()
    await enemy_hit()
    room.enemy.take_hit(room.enemy.max_hp, 1)
    check(room.freeze_left > 0 and effects().size() == 1, "Descarga da sala iniciada durante o impacto")
    room.queue_free()
    await process_frame
    await process_frame
    check(not is_instance_valid(room) and Engine.time_scale == 0.75 and not paused,
        "Sair durante a explosão preserva a escala de tempo e a pausa")
    Engine.time_scale = original_scale
    if DisplayServer.get_name() != "headless":
        var start := Time.get_ticks_msec()
        while Time.get_ticks_msec() - start < 120:
            await process_frame
    print("Fim tinta e câmera | verificacoes=",checks," | falhas=",failures)
    quit(1 if failures else 0)

func player_hit() -> void:
    var hero = room.hero
    var rig = room.camera
    var origin: Vector2 = hero.global_position
    var source := origin + Vector2.RIGHT * 16
    check(hero.take_damage(25, source) and not hero.take_damage(25, source), "Dano aceito uma vez durante imunidade")
    check(effects().size() == 1, "hurt produz exatamente um respingo")
    if effects().is_empty():
        return
    var fx: Burst = effects()[0]
    check(fx.pigment == Color("00d6d4") and fx.core_particles.amount == 4 and fx.splat_particles.amount == 10,
        "Respingos pequenos em ciano")
    check(fx.ink.global_scale == Vector2.ONE and fx.ink.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST,
        "O respingo pequeno preserva o tamanho do texel")
    check(room.freeze_left > 0 and not room.fighters.can_process() and rig.trauma > 0 and rig.offset.x < 0,
        "Retenção só dos lutadores e impulso na direção do dano")
    room.propagate_notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT)
    check(room.freeze_left == 0 and room.fighters.can_process() and rig.offset == Vector2.ZERO and rig.trauma == 0,
        "Perder o foco durante o golpe libera lutadores e limpa câmera")
    room.propagate_notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_IN)
    var start := fx.global_position
    await ticks(10)
    check(fx.global_position == start and hero.global_position != origin and not fx.ground.is_finite(),
        "O recuo não arrasta a tinta e o dano não cria poça")
    if photos:
        await RenderingServer.frame_post_draw
        root.get_texture().get_image().save_png("res://build/qa/cais_hurt.png")
        check(fx.field.get_texture().get_image().get_used_rect().has_area(), "GPU desenhou a tinta do Rasura")
        await check_outline(fx)
    await ticks(27)
    check(effects().is_empty(), "Fim do respingo de dano")

func enemy_hit() -> void:
    var foe = room.enemy
    var rig = room.camera
    var menu = room.get_node("Overlay/Settings")
    foe.died.connect(func(_at: Vector2, _dir: int): deaths += 1)
    foe.take_hit(1, 1)
    check(effects().size() == 1 and deaths == 0 and rig.trauma > 0 and rig.trauma < 1,
        "Impacto leve sem morte")
    menu._toggle()
    check(paused and room.freeze_left == 0 and rig.trauma == 0, "A pausa limpa a retenção mesmo com a janela ativa")
    room.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
    check(paused and room.freeze_left == 0 and rig.offset == Vector2.ZERO, "Trocar foco preserva a pausa do menu")
    room.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
    menu._toggle()
    check(room.fighters.can_process(), "Retomar o menu devolve o controle")
    await ticks(34)
    for cycle in 2:
        foe.take_hit(foe.max_hp, 1)
        foe.take_hit(foe.max_hp, -1)
        check(effects().size() == 1 and deaths == cycle + 1, "Uma explosão por morte, inclusive após reaparecer")
        if effects().is_empty():
            return
        var fx: Burst = effects()[0]
        check(fx.core_particles.amount == 7 and fx.splat_particles.amount == 24 and rig.trauma == 1.0,
            "Baixa dispara núcleo, gotas e tremor forte")
        var stable := true
        for i in 12:
            var before: float = rig.trauma
            await ticks(1)
            stable = stable and rig.trauma <= before and rig.offset.length() <= room.hero.tuning.shake_pixels + 0.001
            stable = stable and rig.position.y == 135 and absf(rig.position.x - 240.0) <= 6
        check(stable and rig.trauma == 0 and rig.offset == Vector2.ZERO and room.fighters.can_process(),
            "Tremor decai até zero com enquadramento limitado e sem deriva")
        check(fx.ground.is_finite() and absf(fx.ground.y - 216) < 1.0, "Poça apoiada no piso")
        await ticks(55)
        check(fx.field.render_target_update_mode == SubViewport.UPDATE_DISABLED, "SubViewport para de desenhar após o jato")
        await ticks(190)
        check(foe.is_targetable() and effects().is_empty(), "Borrador voltou e a poça foi liberada")

func check_outline(fx: Burst) -> void:
    # Prova do shader real a 1:1. Um quadrado de 4x4 deve ocupar 6x6 com a borda.
    var probe := SubViewport.new()
    probe.transparent_bg = true
    probe.disable_3d = true
    probe.size = Vector2i(16, 16)
    probe.render_target_update_mode = SubViewport.UPDATE_ALWAYS
    var mask := Image.create(16, 16, false, Image.FORMAT_RGBA8)
    mask.fill_rect(Rect2i(6, 6, 4, 4), Color.WHITE)
    var sprite := Sprite2D.new()
    sprite.centered = false
    sprite.texture = ImageTexture.create_from_image(mask)
    sprite.material = fx.ink.material
    sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    probe.add_child(sprite)
    root.add_child(probe)
    await RenderingServer.frame_post_draw
    await RenderingServer.frame_post_draw
    var result := probe.get_texture().get_image()
    var dark := 0
    for y in 16:
        for x in 16:
            var pixel := result.get_pixel(x, y)
            if pixel.a > 0.9 and pixel.v < 0.1:
                dark += 1
    check(result.get_used_rect() == Rect2i(5, 5, 6, 6) and dark == 20, "Shader gerou contorno escuro de um pixel nos quatro lados")
    probe.queue_free()
