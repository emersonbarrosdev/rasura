extends SceneTree
const Play := preload("res://scenes/playground.tscn")
const Lab := preload("res://scenes/levels/combat_lab.tscn")
var scene: Node2D
var p
var sprite: AnimatedSprite2D
func _initialize() -> void:
    run.call_deferred()

func step(n := 1) -> void:
    for i in n: await physics_frame

func tap(action: StringName, n := 1) -> void:
    Input.action_press(action)
    await step(n)
    Input.action_release(action)

func setup(room: PackedScene, x: float, y := -1.0) -> void:
    if scene: scene.free()
    for action in InputMap.get_actions():
        if Input.is_action_pressed(action): Input.action_release(action)
    scene = room.instantiate()
    p = scene.get_node("Player")
    p.position.x = x
    if y > 0: p.position.y = y
    root.add_child(scene)
    sprite = p.visual.sprite
    await step(5)

func report(desc: String) -> void:
    print(desc," pos=",p.position," vel=",p.velocity," piso=",p.is_on_floor()," coyote=%.4f"%p.coyote_left," supersaldo=",p.air_jumps_left," pose=",sprite.animation,"/",sprite.frame," %0.1f"%sprite.frame_progress)

var failures := 0
var checks := 0
func verify(ok: bool, desc: String) -> void:
    checks += 1
    print("OK " if ok else "FALHA ",desc)
    if not ok:
        failures += 1
        report("estado")

func release_motion() -> void:
    for action in ["move_left","move_right","run","jump","dash"]:
        Input.action_release(action)

func gait(room: PackedScene) -> void:
    await setup(room,200 if room == Lab else -300)
    var base_y: float = scene.get_node("Camera2D").get_screen_center_position().y
    var can_idle: bool = p.is_on_floor() and sprite.animation == &"idle"
    Input.action_press("move_right")
    await step(10)
    var walks: bool = p.velocity.x == p.walk_speed and sprite.animation == &"walk"
    Input.action_press("run")
    await step(12)
    var fast: bool = p.velocity.x == p.run_speed and sprite.animation == &"run"
    Input.action_release("move_right")
    Input.action_press("move_left")
    var turn := []
    var flips := 0
    var previous := sprite.flip_h
    for i in 20:
        await step()
        if sprite.flip_h != previous:
            flips += 1
            previous = sprite.flip_h
        if turn.is_empty() or turn.back()!=sprite.animation: turn.append(sprite.animation)
    verify(can_idle and walks and fast and flips==1 and sprite.flip_h and not "idle" in turn and p.velocity.x == -p.run_speed,"Repouso, marcha, sprint e inversao %s" % str(turn))
    var sequence := []
    var max_delta := 0.0
    Input.action_press("jump")
    for i in 44:
        await step()
        max_delta = maxf(max_delta, absf(base_y - scene.get_node("Camera2D").get_screen_center_position().y))
        if sequence.is_empty() or sequence.back() != sprite.animation:
            sequence.append(sprite.animation)
    var expected := [&"run",p.visual.rise_clip,&"apex",&"fall",&"land_step",&"run"]
    verify(expected == sequence and max_delta < 0.1,"Pouso correndo, camera dy=%.2f, %s"%[max_delta,str(sequence)])
    release_motion()
    await step(16)
    verify(is_zero_approx(p.velocity.x) and sprite.animation == &"idle","Freio completo")

func jump_trajectory(room: PackedScene) -> void:
    var heights := []
    var good := true
    for n in [2,4,6,8,12,24]:
        await setup(room,80)
        var start: float = p.position.y
        var peak := start
        Input.action_press("jump")
        var order := []
        for i in 50:
            if n == i: Input.action_release("jump")
            await step()
            peak = minf(peak,p.position.y)
            if i > 0 and (order.is_empty() or order.back()!=sprite.animation): order.append(sprite.animation)
        var h := start-peak
        good = good and (heights.is_empty() or h >= heights.back() - 0.01) and p.is_on_floor()
        good = good and order == [p.visual.rise_clip,&"apex",&"fall",&"land",&"idle"]
        heights.append(h)
    verify(good and (heights.back()-heights.front()>20),"Alturas de toque a salto completo %s"%str(heights))
    for n in [6,13,19]:
        await setup(room,80)
        await tap("jump",n)
        await step()
        var dust: Vector2 = p.visual.dust.global_position
        var issued: Array[int] = []
        var recording := func():
            if sprite.animation == p.visual.rise_clip:
                issued.append(sprite.frame)
        sprite.frame_changed.connect(recording)
        Input.action_press("jump")
        await step(2)
        var jumped: bool = p.velocity.y < -360 and p.air_jumps_left==0
        var poses := {}
        for i in 13:
            if sprite.animation == p.visual.rise_clip: poses[sprite.frame]=true
            await step()
        verify(jumped and dust==p.visual.dust.global_position and poses.size()>1 and (poses.has(0) or issued.has(0)),"Duplo no passo %d, poses observadas %s, transicoes %s, poeira preservada"%[n,str(poses.keys()),str(issued)])
        Input.action_release("jump")
        await step()
        await tap("jump",2)
        verify(p.velocity.y > -90 and p.air_jumps_left==0,"Sem terceiro impulso")
    var duration := 0
    for n in [0,7,8,11]:
        await setup(room,80)
        p.double_jump_enabled=false
        Input.action_press("jump")
        await step(2)
        if n==0:
            while not p.is_on_floor() and duration<55:
                duration += 1
                await step()
            continue
        await step(duration-n-2)
        Input.action_release("jump")
        await step()
        Input.action_press("jump")
        await step(n+1)
        var contact: bool = p.is_on_floor()
        await step()
        var bounced: bool = p.velocity.y < -300
        verify(contact and bounced == (n < 8) and p.buffer_left == 0,"Buffer %d passos %.1f ms, pulou=%s"%[n,n*1000.0/60,bounced])

func edge_tests() -> void:
    for double in [true,false]:
        for n in [1,7,8,10]:
            await setup(Lab,785,144)
            p.double_jump_enabled=double
            Input.action_press("move_right")
            for i in 30:
                if not p.is_on_floor(): break
                await step()
            var support: Vector2 = p.last_support
            await step(n-1)
            await tap("jump",2)
            var normal: bool = is_equal_approx(p.velocity.y,-p.jump_speed)
            var extra: bool = is_equal_approx(p.velocity.y,-p.air_jump_speed)
            var ok: bool = (normal and p.air_jumps_left==int(double) and support == p.visual.dust.global_position) if n < 8 else (extra == double and not normal and p.air_jumps_left==0)
            verify(ok,"Coyote %.1f ms, duplo=%s, velocidade=%.1f"%( [n*1000.0/60,double,p.velocity.y] ))
    for enabled in [true,false]:
        await setup(Lab,84)
        p.double_jump_enabled = enabled
        await step(2)
        await tap("ride",3)
        await tap("jump",15)
        await tap("ride",2)
        await tap("jump",2)
        var vy: float = p.velocity.y
        await step(6)
        await tap("jump",2)
        verify(p.air_jumps_left==0 and (is_equal_approx(vy,-p.air_jump_speed) if enabled else vy > -180) and p.velocity.y>-160,"Desmontar no ar, duplo=%s, v2=%.1f, v3=%.1f"%[enabled,vy,p.velocity.y])
func dash_tests(room: PackedScene) -> void:
    for side in [-1,1]:
        await setup(room,215 if room==Lab else -220)
        var start: float = p.position.x
        p.facing=side
        Input.action_press("dash")
        await step(2)
        Input.action_release("dash")
        var trail_positions := {}
        var hues := {}
        var stable := true
        var ticks := 0
        for i in 38:
            if sprite.animation == &"dash":
                ticks+=1
            if i==3:
                Input.action_press("move_left" if side>0 else "move_right")
            for copy in p.trail.copies:
                if not copy.visible: continue
                if not copy in trail_positions: trail_positions[copy]=copy.global_transform
                stable = stable and trail_positions[copy] == copy.global_transform and copy.flip_h == (side<0)
                hues[copy.modulate.to_html(false)] = true
            if p.dash_left <=0 and sprite.animation==&"dash":
                var travel: float = (p.position.x-start)*side
                verify(absf(travel-p.dash_duration*p.dash_speed)<0.02 and sprite.flip_h==(side<0) and p.facing==-side,"Dash para %d, %d ticks, alcance %.2f px, orientacao respeita a cauda desenhada"%[side,ticks,travel])
            await step()
        verify(sprite.flip_h == (side>0) and p.velocity.x*side<0,"Orientacao e deslocamento invertidos apos dash")
        if room == Lab:
            verify(trail_positions.size()==4,"Quatro ecos no dash do treino")
        verify(stable and trail_positions.size()>=3 and hues.size()>=2 and p.trail.copies.all(func(item): return not item.visible) and not p.visual.streaks.emitting,"Ecos globais %d, cores %s, dissipacao completa"%[trail_positions.size(),str(hues.keys())])
    await setup(room,199 if room==Lab else -102)
    await tap("jump",8)
    await tap("dash",2)
    var y0: float = p.position.y
    var still := true
    for i in 18:
        if p.dash_left<=0: break
        await step()
        still = still and absf(p.position.y-y0)<0.1
    await step()
    verify(still and p.air_jumps_left==1 and p.air_dash_used and sprite.animation==&"fall","Dash aereo horizontal e saida em queda")
    await tap("jump",3)
    await tap("dash",2)
    verify(p.dash_left==0 and p.air_jumps_left==0,"Duplo disponivel apos dash, novo dash negado ate pouso")
    for i in 50:
        if p.is_on_floor(): break
        await step()
    verify(p.is_on_floor() and not p.air_dash_used and p.air_jumps_left==1 and p.cooldown_left==0,"Pouso renova os dois recursos")

func run() -> void:
    print("Motor ",Engine.get_version_info().string," passo fisico ",Engine.physics_ticks_per_second)
    for room in [Play,Lab]:
        print("Cena ",room.resource_path)
        await gait(room)
        await jump_trajectory(room)
        await dash_tests(room)
    await edge_tests()
    scene.free()
    print("Verificacoes ",checks," falhas ",failures)
    quit(int(failures>0))
