extends SceneTree
## Usa a cena inicial e a física reais. A travessia do vão usa ações do jogador.
var failures := 0
var peak_deformation := 0.0
var stable_collision := true
var player: CharacterBody2D
var pose: AnimatedSprite2D
var room: Node2D
var camera: Camera2D
var photo := "--foto" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless"

func _initialize() -> void:
    run_tests.call_deferred()

func wait_ticks(ticks: int) -> void:
    for i in ticks:
        await physics_frame

func check(result: bool, label: String) -> void:
    print("OK  " if result else "FALHA  ", label)
    if not result:
        failures += 1

func capture(label: String) -> void:
    if not photo:
        return
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/qa"))
    await RenderingServer.frame_post_draw
    var frame := root.get_texture().get_image()
    check(frame.save_png("res://build/qa/"+label+".png")==OK, "Imagem "+label)
    var bg := frame.get_pixel(20,20)
    check(bg.to_html(false) == "141418", "Fundo #"+bg.to_html(false))

func press_jump() -> void:
    Input.action_press(&"jump")
    await wait_ticks(1)
    check(Input.is_action_just_pressed(&"jump"), "Comando de salto recebido")
    await wait_ticks(1)

func jump_height(hold: int) -> float:
    var ground := player.position.y
    Input.action_press(&"jump")
    var height := 0.0
    var seen := {&"jump":{}, &"apex":{}, &"fall":{}}
    var clips: Array[StringName] = []
    var saw_rise := false
    var saw_fall := false
    var saw_apex := false
    var saw_scale := false
    for tick in 64:
        if tick == hold:
            Input.action_release(&"jump")
        await physics_frame
        if not player.is_on_floor():
            if clips.is_empty() or clips.back()!=pose.animation: clips.append(pose.animation)
            if seen.has(pose.animation): seen[pose.animation][pose.frame]=true
        saw_rise = saw_rise or pose.animation == &"jump"
        saw_fall = saw_fall or pose.animation == &"fall"
        saw_apex = saw_apex or pose.animation == &"apex"
        saw_scale = saw_scale or pose.get_parent().scale.y > 1.005
        if tick==3:
            var dust := player.get_node("DustParticles") as GPUParticles2D
            check(absf(dust.global_position.y - ground) < 0.2 and dust.emitting, "Poeira ancorada no chão ao saltar")
            if hold>4: await capture("salto")
        height = maxf(height, ground - player.position.y)
        if player.is_on_floor() and tick > 2: break
    Input.action_release(&"jump")
    check(player.is_on_floor() and absf(player.position.y-ground)<0.2,"Volta ao mesmo piso")
    check(saw_rise and saw_apex and saw_fall and pose.animation == &"land","Subida, ápice, queda e pouso")
    print("Ar ",hold," ",clips," ",seen)
    check(clips==[&"jump",&"apex",&"fall"] and seen[&"jump"].size()==2 and seen[&"apex"].size()==1 and seen[&"fall"].size()>=2,"Variação das poses no salto, pressão %d"%hold)
    check(saw_scale and player.scale == Vector2.ONE,"Só o visual estica")
    await wait_ticks(2)
    check(pose.get_parent().scale.y < 0.997,"Amortecimento visual no chão")
    if hold>4: await capture("pouso")
    await wait_ticks(13)
    check(pose.get_parent().scale.is_equal_approx(Vector2.ONE),"Escala restaurada")
    return height

func track_pulse() -> void:
    if not is_instance_valid(pose):
        return
    var stretch: Vector2 = (pose.get_parent().scale - Vector2.ONE).abs()
    peak_deformation = maxf(peak_deformation, maxf(stretch.x, stretch.y))
    var shape := player.get_node("CollisionShape2D") as CollisionShape2D
    stable_collision = stable_collision and shape.global_scale.is_equal_approx(Vector2.ONE)

func run_tests() -> void:
    var main := String(ProjectSettings.get_setting("application/run/main_scene"))
    check(main=="res://scenes/stage_01.tscn","Entrada no cais com o mesmo skatista")
    if change_scene_to_file("res://scenes/playground.tscn")!=OK:
        quit(1)
        return
    await scene_changed
    room = current_scene
    player = room.get_node("Player")
    camera = room.get_node("Camera2D")
    pose = player.get_node("Visual/Silhouette")
    physics_frame.connect(track_pulse)
    check_atlas()
    await wait_ticks(8)
    check(root.get_node_or_null("AudioManager")!=null and root.get_node_or_null("SaveManager")!=null,"Serviços únicos de áudio e salvamento")
    check(room.find_children("*","CanvasLayer").is_empty() and room.find_children("*","CharacterBody2D").size()==1, "Sem HUD e com um único corpo de personagem")
    check(player.is_on_floor() and pose.animation==&"idle" and pose.texture_filter==CanvasItem.TEXTURE_FILTER_NEAREST,"Repouso no chão, filtro Nearest")
    for action in [&"move_left",&"move_right",&"jump",&"dash",&"run"]:
        var events := InputMap.action_get_events(action)
        check(events.any(func(e): return e is InputEventKey) and events.any(func(e): return e is InputEventJoypadButton),"Teclado e controle para "+action)
    var keymap := {
        &"move_left": [KEY_A, KEY_LEFT], &"move_right": [KEY_D, KEY_RIGHT],
        &"run": [KEY_SHIFT], &"jump": [KEY_W, KEY_SPACE, KEY_UP], &"dash": [KEY_K, KEY_X]
    }
    for action in keymap:
        var keys := InputMap.action_get_events(action).filter(func(e): return e is InputEventKey)
        check(keys.all(func(e): return e.keycode in keymap[action]) and keys.size() == keymap[action].size(), "Teclas de "+action)
    await capture("repouso")
    await check_gap()
    var initial_y := camera.get_screen_center_position().y
    Input.action_press(&"move_right")
    await wait_ticks(14)
    await check_stride(&"walk", player.walk_speed)
    await capture("andar")
    Input.action_press(&"run")
    await wait_ticks(10)
    await check_stride(&"run", player.run_speed)
    check(camera.get_screen_center_position().x > 150 and absf(camera.get_screen_center_position().x-player.position.x)<35,"Câmera acompanha a corrida")
    await capture("correr")
    # A captura volta depois do desenho. Solte Shift antes da física nos dois modos.
    if photo: await physics_frame
    Input.action_release(&"run")
    await physics_frame
    check(pose.animation == &"walk" and player.velocity.x>0, "Soltar Shift troca para avanço sem interromper o movimento")
    Input.action_release(&"move_right")
    await wait_ticks(9)
    check(is_zero_approx(player.velocity.x) and pose.animation==&"idle","Freia e volta ao repouso")
    await check_short_steps()
    await check_jump_physics()
    var short := await jump_height(2)
    var full := await jump_height(32)
    check(short>12 and short<full-12 and full>54 and full<75, "Saltos curto %.2f e completo %.2f px"%[short,full])
    check(absf(camera.get_screen_center_position().y-initial_y)<0.1,"Câmera sem oscilação vertical")
    Input.action_press(&"move_left")
    await wait_ticks(6)
    Input.action_release(&"move_left")
    await wait_ticks(6)
    check(pose.flip_h,"Inversão do lado")
    var start:=player.position.x
    Input.action_press(&"dash")
    await wait_ticks(1)
    Input.action_release(&"dash")
    await wait_ticks(8)
    var ghosts := player.get_node("GhostTrail").get_children()
    check(ghosts.filter(func(c):return c.visible).size()>=3 and pose.animation==&"dash","Rastro presente no dash")
    await capture("dash")
    for i in 16:
        if player.dash_left <= 0.0: break
        await physics_frame
    check(absf(start-player.position.x-84.5)<0.25,"Dash à esquerda %.2f px"%(start-player.position.x))
    Input.action_press(&"dash")
    await wait_ticks(2)
    Input.action_release(&"dash")
    check(player.dash_left<=0.0,"Recarga bloqueia segundo dash imediato")
    await wait_ticks(18)
    check(ghosts.all(func(c):return not c.visible),"Sem rastro residual")
    check(start-player.position.x>84.5 and start-player.position.x<103.0 and is_zero_approx(player.velocity.x), "Dash à esquerda seguido de freio, %.2f px no total" % (start-player.position.x))
    # O percurso do vão terminou à direita. Isole também o limite exato do timer.
    # Isole a tolerância de borda sem crédito de salto aéreo.
    var configured: bool = player.double_jump_enabled
    player.double_jump_enabled=false
    await wait_ticks(2)
    var block := room.get_node("Ground/RightFloor")
    var support := player.global_position
    block.disabled = true
    await wait_ticks(7)
    check(not player.is_on_floor() and player.velocity.y > 0, "Sem apoio no momento do comando")
    # Pressionar no sinal physics_frame agenda o just_pressed para o próximo tick.
    await press_jump()
    check(player.velocity.y < -300 and is_zero_approx(player.coyote_left),"Salto após perder apoio")
    check(player.get_node("DustParticles").global_position.distance_to(support)<0.2, "Poeira no último apoio ao saltar da borda")
    Input.action_release(&"jump")
    # Espere o corpo ultrapassar a superfície antes de reativar o piso do ensaio.
    await wait_ticks(5)
    check(player.global_position.y < support.y - 1.0, "Salto tardio já passou acima da borda")
    block.disabled = false
    await wait_ticks(1)
    await press_jump()
    Input.action_release(&"jump")
    check(player.velocity.y > -240,"O salto consome o coyote time")
    await wait_ticks(32)
    block.disabled = true
    await wait_ticks(8)
    await press_jump()
    Input.action_release(&"jump")
    check(player.velocity.y>0,"Coyote time expirado")
    player.position.y=112
    player.velocity=Vector2.ZERO
    block.disabled=false
    await wait_ticks(30)
    check(player.is_on_floor(),"Comando antigo expira antes do pouso")
    Input.action_press(&"jump")
    await wait_ticks(14)
    Input.action_release(&"jump")
    for i in 40:
        if player.velocity.y>0 and player.position.y>139: break
        await physics_frame
    check(not player.is_on_floor(),"Entrada de salto antes do pouso")
    Input.action_press(&"jump")
    await wait_ticks(6)
    Input.action_release(&"jump")
    check(not player.is_on_floor() and player.velocity.y < -150, "Jump buffer executado na primeira oportunidade")
    await wait_ticks(36)
    player.double_jump_enabled = true
    await wait_ticks(1)
    Input.action_press(&"jump")
    await wait_ticks(12)
    Input.action_release(&"jump")
    Input.action_press(&"dash")
    await wait_ticks(2)
    Input.action_release(&"dash")
    var air_y := player.position.y
    await wait_ticks(5)
    check(player.air_dash_used and pose.animation == &"dash" and absf(air_y-player.position.y)<0.2, "Dash horizontal durante o salto")
    for i in 16:
        if player.dash_left <= 0.0: break
        await physics_frame
    await physics_frame
    check(pose.animation==&"fall" and player.velocity.y>0.0,"Saída aérea do dash sem ápice falso")
    check(player.air_jumps_left==1 and player.air_dash_used, "Dash aéreo não gasta o pulo duplo")
    await press_jump()
    Input.action_release(&"jump")
    check(player.air_jumps_left==0 and player.air_dash_used and pose.animation==&"jump","Pulo após dash sem recarregar dash")
    await wait_ticks(31)
    check(player.is_on_floor() and not player.air_dash_used, "Pouso libera o próximo dash")
    await check_double_jump()
    player.double_jump_enabled=configured
    # Segurar sprint nunca tem prioridade sobre subida, queda ou contato.
    Input.action_press(&"move_right")
    Input.action_press(&"run")
    await wait_ticks(12)
    await press_jump()
    var order: Array[StringName] = []
    for i in 50:
        if i==12: Input.action_release(&"jump")
        if order.is_empty() or order.back()!=pose.animation: order.append(pose.animation)
        if player.is_on_floor(): break
        await physics_frame
    check(order==[&"jump",&"apex",&"fall",&"land_step"],"Sprint no ar e pouso %s"%[order])
    check(player.is_on_floor() and player.velocity.x>150,"Contato preserva velocidade")
    var contacts: Array[int] = []
    var compressed := false
    for i in 5:
        if pose.animation==&"land_step": contacts.append(pose.frame)
        compressed = compressed or pose.get_parent().scale.y < 1.0
        await physics_frame
    check(contacts.size() in [2,3] and contacts.all(func(i): return i==0) and compressed, "Contato, absorção e troca de pé em movimento %s"%[contacts])
    check(pose.animation==&"run","Retoma sprint após absorver contato")
    Input.action_release(&"move_right")
    Input.action_press(&"move_left")
    var immediate := true
    var flips := 0
    var pivot_frames := []
    var camera_turn := true
    var was_flipped := pose.flip_h
    var turn_point := player.position.x
    var extra_camera := 0.0
    for i in 18:
        await physics_frame
        turn_point = maxf(turn_point,player.position.x)
        if player.velocity.x < 0.0:
            extra_camera = maxf(extra_camera,camera.get_screen_center_position().x-turn_point)
        if pose.flip_h != was_flipped:
            flips += 1
            was_flipped = pose.flip_h
        camera_turn = camera_turn and player.velocity.x * camera.ahead >= -0.01 and absf(camera.get_screen_center_position().y-initial_y)<0.05
        if pose.animation==&"turn": pivot_frames.append(pose.frame)
        immediate = immediate and pose.flip_h and pose.animation in [&"turn",&"run"]
    check(pivot_frames==[0,0,1,1] and pose.animation==&"run","Transferência de peso na virada %s" % [pivot_frames])
    check(immediate and flips == 1,"Inversão imediata sem cintilar durante o sprint")
    check(camera_turn and extra_camera<1.0, "Virada da câmera sem salto em Y, excesso em X %.2f px"%extra_camera)
    # Simule o instante exato de velocidade zero durante a inversão.
    var visual := pose.get_parent()
    visual.sync_motion(Vector2.ZERO,1,true,false,168.0,true)
    check(pose.animation==&"run" and not pose.flip_h, "Espelha apoio sem intercalar idle")
    Input.action_release(&"move_left")
    Input.action_release(&"run")
    await wait_ticks(12)
    await check_pose_machine()
    await check_dash_chain()
    await check_dash_reversal()
    await check_gait_threshold()
    await check_dash_exit(&"move_right", true, true)
    await check_dash_exit(&"move_left", true, false)
    await check_dash_exit(&"move_right", false, false)
    await check_dash_pulse(false)
    await check_dash_pulse(true)
    await check_air_dash_refresh()
    for sign_x in [-1,1]:
        player.position.x=sign_x*4050
        Input.action_press(&"move_right" if sign_x>0 else &"move_left")
        Input.action_press(&"dash")
        await wait_ticks(35)
        Input.action_release(&"dash")
        Input.action_release(&"move_right" if sign_x>0 else &"move_left")
        check(absf(player.position.x)<=4063 and player.is_on_floor() and pose.animation==&"idle", "Extremidade protegida %d"%sign_x)
    check(stable_collision and peak_deformation>0.01 and peak_deformation<=0.08001,
        "Cápsula unitária e pulso máximo de %.2f%%" % (100.0*peak_deformation))
    print("Passos de física ", Engine.get_physics_frames())
    print("Fim do playground | falhas=", failures)
    quit(int(failures>0))

# Percorra a sala com o Player real, sem deslocá-lo para montar cada caso.
func check_gap() -> void:
    var floor_y := player.position.y
    var center_y := camera.get_screen_center_position().y
    var viewport_height := root.get_visible_rect().size.y
    var ratio := (camera.get_canvas_transform() * player.position).y / viewport_height
    var left := room.get_node("Ground/LeftFloor") as CollisionShape2D
    var right := room.get_node("Ground/RightFloor") as CollisionShape2D
    var catch := room.get_node("Ground/Recovery") as CollisionShape2D
    var x1: float = left.global_position.x + left.shape.size.x * 0.5
    var x2: float = right.global_position.x - right.shape.size.x * 0.5
    var lower: float = catch.global_position.y - catch.shape.size.y * 0.5
    check(camera.zoom.is_equal_approx(Vector2(0.375,0.375)) and absf(ratio-0.8)<0.005,
        "Zoom %.3f e linha do chão em %.2f%% da tela" % [camera.zoom.x,ratio*100])
    check(x2-x1==72.0 and absf(lower-floor_y-14.0)<0.2, "Vão de 72 px com recuperação 14 px abaixo")
    var enabled: bool = player.double_jump_enabled
    player.double_jump_enabled = false
    await recover_gap(&"move_right",floor_y,lower)
    var dir := -1
    for mode in [&"full",&"tap",&"dash",&"dash",&"tap",&"full"]:
        await cross_gap(dir,mode,x1,x2,floor_y)
        dir = -dir
    await recover_gap(&"move_left",floor_y,lower)
    await cross_gap(1,&"edge",x1,x2,floor_y)
    check(absf(camera.get_screen_center_position().y-center_y)<0.05,"Altura da câmera preservada nos dois pisos")
    player.double_jump_enabled = enabled
    await wait_ticks(3)

func recover_gap(direction: StringName, upper: float, lower: float) -> void:
    Input.action_press(direction)
    var sequence: Array[StringName] = []
    for i in 130:
        await physics_frame
        if sequence.is_empty() or pose.animation!=sequence.back(): sequence.append(pose.animation)
        if player.is_on_floor() and player.position.y>upper+6.0: break
    var dust := player.get_node("DustParticles") as GPUParticles2D
    check(player.is_on_floor() and absf(player.position.y-lower)<5.0 and dust.global_position.distance_to(player.global_position)<0.2
        and sequence.has(&"fall") and not sequence.has(&"apex") and pose.animation in [&"land",&"land_step"],
        "Caminhar até o vão leva à recuperação com poeira no piso %s" % [sequence])
    check(absf(player.position.x - 196.0)<17.0, "Cair andando alcança a metade central da recuperação")
    # Salte no primeiro contato com o piso, longe das rampas e sem pulo duplo.
    var origin := player.position
    Input.action_press(&"jump")
    await wait_ticks(2)
    Input.action_release(&"jump")
    var elapsed := 2
    while not player.is_on_floor() and elapsed < 28:
        await physics_frame
        elapsed += 1
    check(player.is_on_floor() and absf(player.position.y-upper)<0.2 and elapsed<=23,
        "Saída direta de %s em %d passos com toque curto para %s" % [origin,elapsed,direction])
    await wait_ticks(19)
    Input.action_release(direction)
    await wait_ticks(10)

func leave_ramp(direction: StringName, upper: float) -> void:
    await wait_ticks(24)
    var depth := player.position.y - upper
    check(player.is_on_floor() and pose.animation==&"idle" and depth>5 and depth<9,
        "Rampa dá apoio estável a %.2f px do piso" % depth)
    Input.action_press(&"jump")
    await wait_ticks(2)
    Input.action_release(&"jump")
    await wait_ticks(34)
    Input.action_release(direction)
    await wait_ticks(10)
    check(player.is_on_floor() and absf(player.position.y-upper)<0.2,"Sai da recuperação com um toque curto para "+direction)

func cross_gap(dir: int, mode: StringName, x1: float, x2: float, floor_y: float) -> void:
    var direction := &"move_right" if dir>0 else &"move_left"
    var start := x1 if dir>0 else x2
    var end := x2 if dir>0 else x1
    var margin: float = {&"full":13.0, &"tap":10.0, &"dash":12.0, &"edge":-8.0}[mode]
    var action := &"dash" if mode==&"dash" else &"jump"
    var sequence: Array[StringName] = []
    var colors := {}
    var peak := 0
    var visible_peak := 0
    Input.action_press(direction)
    for tick in 80:
        if (start-player.position.x)*dir<=margin: break
        await physics_frame
    Input.action_press(action)
    await physics_frame
    var before := (start-player.position.x)*dir
    var deepest := 0.0
    for tick in 70:
        if tick==(26 if mode==&"full" else 2): Input.action_release(action)
        await physics_frame
        deepest = maxf(deepest,player.position.y-floor_y)
        if sequence.is_empty() or sequence.back()!=pose.animation: sequence.append(pose.animation)
        if mode==&"tap" and player.is_on_floor() and deepest>8.0:
            break
        if mode==&"dash" and player.position.x>x1 and player.position.x<x2:
            var bright := 0
            var ghosts := 0
            for copy in player.get_node("GhostTrail").copies:
                if copy.visible and copy.modulate.a>0.10: ghosts += 1
                if copy.visible and copy.modulate.a>0.45:
                    colors[copy.modulate.to_html(false)]=true
                    bright += 1
            peak = maxi(peak, bright)
            visible_peak = maxi(visible_peak,ghosts)
        if (player.position.x-end)*dir>=52 and player.is_on_floor(): break
    Input.action_release(action)
    if mode==&"tap":
        check(player.is_on_floor() and deepest>8 and sequence.has(&"apex") and sequence.has(&"fall"),
            "Pulo curto a %.1f px da borda cai no resgate, dir=%d" % [before,dir])
        await leave_ramp(direction, floor_y)
        return
    Input.action_release(direction)
    await wait_ticks(10)
    var ok := (player.position.x-end)*dir>0 and player.is_on_floor() and absf(player.position.y-floor_y)<0.2 and deepest<5.0
    if mode==&"dash":
        check(peak >= 2 and visible_peak >= 3,"Rastro desenhado com %d ecos visíveis, %d acima de 45%% de opacidade"%[visible_peak,peak])
        ok = ok and colors.has("00f0ff") and colors.has("ff007f") and not sequence.has(&"fall")
        ok = ok and is_equal_approx(player.floor_snap_length,3.0)
    else:
        ok = ok and sequence.has(&"jump") and sequence.has(&"apex") and sequence.has(&"fall") and sequence.has(&"land_step")
    check(ok,"Travessia %s dir=%d margem=%.1f px %s" % [mode,dir,before,sequence])

func check_short_steps() -> void:
    var valid := true
    for i in 4:
        var action := &"move_right" if i%2==0 else &"move_left"
        Input.action_press(action)
        for k in 3:
            await physics_frame
            valid = valid and pose.animation==&"walk" and pose.flip_h==(i%2!=0)
        Input.action_release(action)
        await physics_frame
        valid = valid and pose.animation==&"walk"
    await wait_ticks(8)
    check(valid and pose.animation==&"idle","Toques e inversões sem agachar, pousar ou piscar idle")

func check_atlas() -> void:
    var mixer := player.get_node("Visual/AnimationPlayer") as AnimationPlayer
    var single_owner := mixer.callback_mode_process==AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS
    for clip in [&"RESET",&"take_off",&"air_jump",&"land_squash",&"land_soft",&"dash_flash"]:
        if not mixer.has_animation(clip):
            single_owner = false
            continue
        var animation := mixer.get_animation(clip)
        if clip in [&"land_squash",&"land_soft"]:
            check(animation.length<=0.08,"Pouso de %.1f ms"%[animation.length*1000])
        var burst := false
        for index in animation.get_track_count():
            var path := animation.track_get_path(index)
            if animation.track_get_type(index) == Animation.TYPE_METHOD:
                burst = path==NodePath(".") and animation.method_track_get_name(index, 0)==&"dust_burst"
                single_owner = single_owner and burst
            else:
                single_owner = single_owner and path in [NodePath(".:scale"), NodePath(".:modulate")]
        single_owner = single_owner and burst == (clip in [&"take_off",&"land_squash",&"land_soft"])
    check(single_owner and pose.is_playing(), "Reprodução nativa e efeitos restritos a escala, cor e poeira")
    var bank := pose.sprite_frames
    var expected := {&"idle":8, &"walk":24, &"run":18, &"jump":2, &"apex":1, &"fall":4, &"land":1, &"land_step":1, &"dash":3, &"turn":2}
    check(bank==load("res://art/sprites/player/player_sheets.tres"),"Banco único do skatista")
    check(pose.centered and pose.offset==Vector2(0,-48) and pose.scale==Vector2.ONE*0.5 and pose.get_parent().position==Vector2.ZERO,"Pivô no pé em (96, 100)")
    for name in expected:
        var valid: bool = bank.has_animation(name) and bank.get_frame_count(name)==expected[name]
        valid = valid and bank.get_animation_loop(name)==(name in [&"idle",&"walk",&"run"])
        var distinct := {}
        if valid:
            for i in bank.get_frame_count(name):
                var tex := bank.get_frame_texture(name,i) as AtlasTexture
                if not tex or tex.get_size()!=Vector2(192,104):
                    valid = false
                    break
                distinct[tex.region] = true
        check(valid and distinct.size()==expected[name],"Quadros do treino em "+name)

func check_stride(clip: StringName, speed: float) -> void:
    var start := player.position.x
    var frames := {}
    var cycle: float = 53.6 if clip == &"walk" else 61.2
    var gait = pose.get_parent().gait
    var phase: float = gait.phase(pose)
    var steady := true
    var max_error := 0.0
    var traveled := 0.0
    for i in 60:
        var x: float = player.position.x
        await physics_frame
        frames[pose.frame] = true
        steady = steady and pose.animation == clip
        var next: float = gait.phase(pose)
        var drawn := fposmod(next-phase,1.0)*cycle
        # Uma exposição parcial pode atravessar dois pesos diferentes.
        # Confira a aproximação a cada tick e a distância acumulada.
        steady = steady and absf(drawn - (player.position.x-x)) < 0.5
        traveled += drawn
        max_error = maxf(max_error, absf(traveled - (player.position.x-start)))
        phase = next
    var distance := player.position.x-start
    check(absf(distance-speed)<0.25 and steady and max_error<0.75 and frames.size()==pose.sprite_frames.get_frame_count(clip),
        "%s por um segundo, %.2f px, %d poses, erro de fase máximo %.4f px"%[clip,distance,frames.size(),max_error])

func check_gait_threshold() -> void:
    Input.action_press(&"run")
    for fast in [false,true]:
        var expected := &"run" if fast else &"walk"
        Input.action_press(&"move_right",1.0 if fast else 0.58)
        await wait_ticks(12)
        var stable := pose.animation==expected
        # Deixe a aceleração levar a corrida até a faixa que estamos testando.
        Input.action_press(&"move_right", 123.0/player.run_speed)
        await wait_ticks(3)
        for i in 10:
            # Alterne as velocidades logo abaixo e acima da média de 123 px/s.
            Input.action_press(&"move_right",(119.0 if i%2==0 else 127.0)/player.run_speed)
            await physics_frame
            stable = stable and pose.animation==expected and absf(player.velocity.x-123.0)<6.0
        check(stable,"Oscilação do analógico mantém o ciclo de "+expected)
    Input.action_release(&"run")
    Input.action_release(&"move_right")
    await wait_ticks(15)

func check_dash_exit(action: StringName, running: bool, release: bool) -> void:
    var dir := 1.0 if action == &"move_right" else -1.0
    var target := 0.0 if release else float(player.run_speed if running else player.walk_speed)
    var label := "freio" if release else ("corrida" if running else "caminhada")
    var start_y := camera.get_screen_center_position().y
    Input.action_press(action)
    if running:
        Input.action_press(&"run")
    await wait_ticks(20)
    Input.action_press(&"dash")
    await physics_frame
    var start_x := player.position.x
    await physics_frame
    Input.action_release(&"dash")
    var ticks := 1
    while player.dash_left > 0.0 and ticks < 16:
        if release and player.dash_left <= 1.0 / 60.0:
            Input.action_release(action)
        await physics_frame
        ticks += 1
    var end_x := player.position.x
    var last_speed := player.velocity.x * dir
    check(ticks == 13 and absf((end_x-start_x)*dir-84.5)<0.25, "Impulso ativo de 84,5 px em 13 passos")
    check(absf(last_speed-390.0)<0.5 and absf(player.cooldown_left-0.30)<0.001, "Fim do impulso e recarga de 300 ms")
    var decreasing := true
    var settled := -1
    var extra := 0.0
    var stable_y := true
    var max_ahead := 0.0
    var clips: Array[StringName] = []
    var speeds := PackedInt32Array([roundi(last_speed)])
    for i in 24:
        await physics_frame
        var speed := player.velocity.x*dir
        if i<8: speeds.append(roundi(speed))
        if clips.is_empty() or clips.back()!=pose.animation: clips.append(pose.animation)
        decreasing = decreasing and speed <= last_speed+0.1 and speed >= target-0.1 and last_speed-speed <= 65.0
        if settled<0 and absf(speed-target)<0.1:
            settled=i+1
            extra=(player.position.x-end_x)*dir
        last_speed=speed
        var center := camera.get_screen_center_position()
        max_ahead = maxf(max_ahead,(center.x-player.position.x)*dir)
        stable_y = stable_y and absf(center.y-start_y)<0.05
    print("Saída ",label," ",speeds," | ",clips," | avanço %.2f px | câmera %.2f px" % [extra, max_ahead])
    check(decreasing and settled>=3 and settled<=8 and stable_y,"Saída gradual para "+label)
    if release:
        check(extra>0.0 and extra<=18.0 and clips == [&"walk",&"idle"],"Freio curto sem corrida forçada")
        check(max_ahead < 1.0,"Câmera sem ultrapassar o ponto de parada")
    else:
        check(clips == ([&"run"] if running else [&"walk"]), "Passada contínua até "+label)
    Input.action_release(action)
    Input.action_release(&"run")
    await wait_ticks(8)
    check(is_zero_approx(player.velocity.x) and pose.animation==&"idle","Freio normal após "+label)
    await wait_ticks(4)

# Compare a renderização sem o tingimento em duas metades da mesma textura.
func compare_pixels(copy: Sprite2D, original: Transform2D) -> void:
    if not photo: return
    var viewport := SubViewport.new()
    viewport.size = Vector2i(256,128)
    viewport.transparent_bg = true
    viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
    root.add_child(viewport)
    var reference := pose.duplicate() as AnimatedSprite2D
    var stamp := copy.duplicate() as Sprite2D
    viewport.add_child(reference)
    viewport.add_child(stamp)
    var shift := Vector2(64,96) - original.origin
    reference.global_transform = original.translated(shift)
    stamp.global_transform = copy.global_transform.translated(shift + Vector2(128,0))
    stamp.modulate = Color.WHITE
    await RenderingServer.frame_post_draw
    var pixels := viewport.get_texture().get_image()
    var a := pixels.get_region(Rect2i(0,0,128,128))
    var b := pixels.get_region(Rect2i(128,0,128,128))
    check(a.get_used_rect().size.y>20 and a.get_data()==b.get_data(),"Mesmos pixels na pose e no fantasma sem tingimento")
    viewport.queue_free()

func check_dash_pulse(on_landing: bool) -> void:
    var trail := player.get_node("GhostTrail")
    var dust := player.get_node("DustParticles") as GPUParticles2D
    var body := player.get_node("CollisionShape2D") as CollisionShape2D
    check(trail.z_index>room.get_node("Ground").z_index and trail.z_index<pose.get_parent().z_index, "Rastro entre o piso e a personagem")
    var collision := body.transform
    var foot := player.global_position
    var action := &"move_left" if on_landing else &"move_right"
    await press_jump()
    Input.action_release(&"jump")
    if on_landing:
        for i in 45:
            if player.is_on_floor(): break
            await physics_frame
        check(pose.animation==&"land" and player.is_on_floor(),"Pouso do salto curto")
        foot = player.global_position
    Input.action_press(action)
    Input.action_press(&"dash")
    await physics_frame
    var original := pose.global_transform
    var slot := int(trail.next)
    var contact := dust.global_position
    check(original.y.length()<0.4999 and original.x.length()>0.5001, "Compressão de saída ou pouso preservada ao iniciar dash")
    await physics_frame
    Input.action_release(&"dash")
    Input.action_release(action)
    var copy := trail.get_child(slot) as Sprite2D
    check(trail.top_level and trail.get_child_count()==8 and copy.visible, "Pool global de oito cópias")
    check(copy.global_transform.is_equal_approx(original) and copy.offset==pose.offset and copy.centered==pose.centered, "Pivô, deslocamento e escala do pulso")
    check(copy.flip_h==on_landing and copy.flip_h==pose.flip_h and copy.texture==pose.sprite_frames.get_frame_texture(&"dash",0), "Orientação e primeira pose do dash")
    check(copy.texture_filter==CanvasItem.TEXTURE_FILTER_NEAREST and collision==body.transform and body.global_scale.is_equal_approx(Vector2.ONE),"Nearest e cápsula sem deformação")
    await compare_pixels(copy,original)
    await wait_ticks(4)
    var lines := player.get_node("SpeedLines") as GPUParticles2D
    var direction := (lines.process_material as ParticleProcessMaterial).direction
    check(lines.emitting and not lines.local_coords and direction.x*player.dash_direction<0.0,"Riscos luminosos no espaço global atrás do skate")
    check(pose.get_parent().modulate.b > 1.0, "O brilho do dash acompanha a pose")
    var next := trail.get_child((slot+1)%8) as Sprite2D
    var color := Color("00f0ff" if slot%2==0 else "ff007f")
    check(Color(copy.modulate,1.0).is_equal_approx(color) and Color(next.modulate,1.0).is_equal_approx(Color("ff007f" if slot%2==0 else "00f0ff")), "Ciano e magenta alternados")
    check(copy.global_transform.is_equal_approx(original) and copy.modulate.a>0 and copy.modulate.a<trail.opacity, "Fantasma fixo no mundo com fade")
    check(contact.distance_to(foot)<0.2 and contact==dust.global_position,"Poeira fixa no contato durante o dash")
    await wait_ticks(29)
    check(not lines.emitting,"Emissão termina junto do dash")
    check(pose.get_parent().modulate.is_equal_approx(Color.WHITE), "Cor restaurada após o dash")
    check(pose.get_parent().scale.is_equal_approx(Vector2.ONE) and player.is_on_floor() and trail.get_children().all(func(c): return not c.visible), "Fim de pulso e rastro sem resíduos")

# Regressão da captura: comando segurado não equivale a deslocamento.
func check_pose_machine() -> void:
    var visual := pose.get_parent()
    var full := pose.sprite_frames
    visual.sync_motion(Vector2(168,0),1,true,false,168.0,true)
    check(pose.animation == &"run","Entrada explícita no sprint")
    var valid_cadence := true
    for speed in [1.0,72.0,120.0,144.0,288.0]:
        visual.sync_motion(Vector2(speed,0),1,true,false,0.0,true)
        valid_cadence = valid_cadence and is_equal_approx(pose.speed_scale,minf(speed/155.0,1.45))
    check(valid_cadence, "Cadência proporcional e limitada na saída do dash e nos toques curtos")
    var idle_frames := {}
    for i in 48:
        await physics_frame
        idle_frames[pose.frame] = true
    check(pose.animation == &"idle" and idle_frames.size()>=3,"Sem avanço por 48 ticks sai de run e respira")

    # A cópia curta nunca altera o SpriteFrames da cena.
    var small := full.duplicate() as SpriteFrames
    for name in small.get_animation_names():
        while small.get_frame_count(name)>1:
            small.remove_frame(name,small.get_frame_count(name)-1)
    small.add_frame(&"walk",full.get_frame_texture(&"walk",1))
    pose.sprite_frames=small
    visual.sync_motion(Vector2(168,0),1,true,false,168.0,true)
    check(pose.animation==&"walk","Sprint de um quadro usa passada animada")
    for vy in [-300.0,0.0,300.0]:
        visual.sync_motion(Vector2(168,vy),1,false,false,168.0,true)
        check(pose.frame==0 and pose.animation in [&"jump",&"apex",&"fall"],"Clipe aéreo de um quadro")
    small.remove_animation(&"fall")
    visual.sync_motion(Vector2(168,-280),1,false,false,168.0,true)
    visual.sync_motion(Vector2(168,300),1,false,false,168.0,true)
    check(pose.visible and pose.animation==&"idle","Queda ausente nunca conserva corrida")
    pose.sprite_frames=full
    await wait_ticks(10)

func check_jump_physics() -> void:
    var hz := float(Engine.physics_ticks_per_second)
    check(is_equal_approx(player.coyote_time,0.12) and is_equal_approx(player.jump_buffer,0.13),"Coyote de 120 ms e buffer de 130 ms")
    check(player.double_jump_enabled and player.air_jumps_left==1, "Pulo duplo ativado por padrão")
    await press_jump()
    var ticks := 0
    var up := 0.0
    var down := 0.0
    while not player.is_on_floor() and ticks<70:
        var before := player.velocity.y
        await physics_frame
        ticks += 1
        if before < -100.0: up = (player.velocity.y-before)*hz
        if before > 100.0 and not player.is_on_floor(): down = (player.velocity.y-before)*hz
    Input.action_release(&"jump")
    check(down>up and absf(up-player.gravity_up)<0.1 and absf(down-player.gravity_down)<0.1,
        "Gravidade medida %.1f na subida, %.1f na queda" % [up,down])
    await wait_ticks(12)
    # Desligue o segundo impulso para isolar o buffer.
    player.double_jump_enabled=false
    await wait_ticks(1)
    check(player.air_jumps_left==0,"Teste A/B sem crédito de salto no ar")
    # Repita o mesmo salto com o toque dos dois lados do limite de 130 ms.
    for early in [7,8]:
        await press_jump()
        await wait_ticks(ticks-early-2)
        Input.action_release(&"jump")
        await physics_frame
        Input.action_press(&"jump")
        await wait_ticks(early+1)
        check(player.is_on_floor() and pose.animation==&"land","Contato confirmado antes do salto em fila")
        await physics_frame
        var rebounded := not player.is_on_floor() and player.velocity.y<0 and pose.animation==&"jump"
        var expected: bool = float(early)/hz < player.jump_buffer
        check(rebounded==expected and player.buffer_left==0.0, "Fila %.1f ms, novo salto %s" % [1000.0*early/hz,rebounded])
        Input.action_release(&"jump")
        await wait_ticks(36)
    player.double_jump_enabled=true

func check_dash_reversal() -> void:
    Input.action_press(&"move_right")
    await wait_ticks(10)
    Input.action_press(&"dash")
    await wait_ticks(2)
    Input.action_release(&"dash")
    var direction := player.velocity.x
    Input.action_release(&"move_right")
    Input.action_press(&"move_left")
    await physics_frame
    check(player.facing==-1 and not pose.flip_h and direction>0 and player.velocity.x>0,"Inversão registrada sem espelhar o rastro pintado durante o dash")
    var clips: Array[StringName]=[]
    for i in 26:
        if clips.is_empty() or clips.back()!=pose.animation: clips.append(pose.animation)
        await physics_frame
    check(clips==[&"dash",&"walk"] and player.velocity.x<0 and pose.flip_h,"Saída invertida sem quadro de idle %s"%[clips])
    Input.action_release(&"move_left")
    await wait_ticks(16)

func check_double_jump() -> void:
    player.double_jump_enabled=true
    await wait_ticks(2)
    await press_jump()
    Input.action_release(&"jump")
    var dust := player.get_node("DustParticles") as GPUParticles2D
    var anchor := dust.global_position
    await wait_ticks(8)
    await press_jump()
    check(player.velocity.y < -320 and player.air_jumps_left==0 and not player.air_dash_used,"Segundo salto preserva o dash")
    check(dust.global_position==anchor and pose.animation==&"jump", "Novo impulso sem mover poeira")
    Input.action_release(&"jump")
    await wait_ticks(3)
    await press_jump()
    Input.action_release(&"jump")
    check(player.velocity.y > -220,"Sem terceiro salto")
    Input.action_press(&"dash")
    await wait_ticks(2)
    Input.action_release(&"dash")
    check(player.air_dash_used and player.air_jumps_left==0 and pose.animation==&"dash","Dash após pulo duplo sem repor impulso")
    # Sem crédito de salto, o toque perto do piso deve esperar o contato real.
    for tick in 40:
        if player.velocity.y>0 and player.position.y>140: break
        await physics_frame
    Input.action_press(&"jump")
    for tick in 8:
        await physics_frame
        if player.is_on_floor(): break
    check(player.is_on_floor() and player.air_jumps_left==1,"Pouso recarrega o salto aéreo")
    await physics_frame
    check(pose.animation==&"jump" and player.air_jumps_left==1 and player.buffer_left==0.0,
        "Salto em fila depois de gastar o duplo usa o chão e preserva o novo impulso")
    Input.action_release(&"jump")
    await wait_ticks(28)

func check_dash_chain() -> void:
    var duration:float=player.dash_duration
    player.dash_duration=0.05
    Input.action_press(&"dash")
    await wait_ticks(2)
    Input.action_release(&"dash")
    await wait_ticks(2)
    var copies:=player.get_node("GhostTrail").get_children()
    var colors := {}
    for ghost in copies:
        if ghost.visible and ghost.modulate.a>0.3:
            colors[ghost.modulate.to_html(false)] = true
    check(colors.has("00f0ff") and colors.has("ff007f"),"Dash curto deixa as duas cores visíveis")
    player.dash_duration=duration
    await wait_ticks(14)
    Input.action_press(&"dash")
    await wait_ticks(2)
    check(player.dash_left==0.0,"Segundo toque respeita a recarga")
    await wait_ticks(4)
    check(player.dash_left>0.0 and pose.animation==&"dash","Novo toque nos 90 ms finais encadeia o dash")
    await wait_ticks(32)
    check(player.dash_left==0.0 and pose.animation==&"idle","Segurar não repete o dash")
    Input.action_release(&"dash")
    await wait_ticks(3)

func check_air_dash_refresh() -> void:
    # Faça as duas arrancadas no piso longo, longe do vão.
    Input.action_press(&"move_right")
    await wait_ticks(5)
    Input.action_release(&"move_right")
    await press_jump()
    Input.action_release(&"jump")
    for i in 40:
        await physics_frame
        if player.velocity.y>0 and player.position.y>145.0:
            break
    Input.action_press(&"dash")
    await wait_ticks(2)
    Input.action_release(&"dash")
    check(not player.is_on_floor() and player.air_dash_used and player.cooldown_left>0,"Dash iniciado na queda")
    for i in 40:
        if player.is_on_floor(): break
        await physics_frame
    check(player.is_on_floor() and not player.air_dash_used and player.cooldown_left==0.0,"Pousar renova o dash aéreo")
    Input.action_press(&"dash")
    await wait_ticks(2)
    Input.action_release(&"dash")
    check(player.dash_left>0.0,"Novo dash aceito logo após aterrissar")
    await wait_ticks(38)
