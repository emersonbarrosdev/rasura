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


func press(code: Key, value: bool) -> void:
    var event := InputEventKey.new()
    event.keycode = code
    event.pressed = value
    Input.parse_input_event(event)
    Input.flush_buffered_events()

func run() -> void:
    for damage in [0, 1, 1000]:
        await setup(Lab,450)
        Input.action_press("down")
        await step(3)
        Input.action_press("move_right")
        await step(47)
        Input.action_release("down")
        await step(2)
        verify(p.state == p.State.CROUCH and p.capsule.shape.height == 29 and sprite.animation==&"crawl","Duto, manter capsula baixa sem segurar S")
        var safe: Vector2 = p.last_safe
        var y0: float = p.position.y
        var y_range := [y0,y0]
        if damage:
            p.take_damage(damage)
            for i in 42:
                await step()
                y_range[0] = minf(p.position.y,y_range[0])
                y_range[1] = maxf(p.position.y,y_range[1])
            print("Dano ",damage," faixa y=",y_range," capsula ",p.capsule.shape.height," animacao ",sprite.animation)
            if damage == 1: verify(p.state==p.State.CROUCH and p.capsule.shape.height==29,"Dano sem morte, retorna agachado")
            if damage == 1000:
                verify(y_range[1] < 240.2 and p.capsule.shape.height==29,"Morte sob o duto preserva a altura disponivel e o apoio")
                Input.action_release("move_right")
                await step(35)
                verify(p.state==p.State.MOVE and p.position.distance_to(safe)<1 and p.capsule.shape.height==40,"Morte sob o duto retorna ao apoio seguro")
                continue
        await step(95)
        verify(p.state==p.State.MOVE and p.capsule.shape.height==40 and p.position.x>575 and sprite.animation==&"walk","Duto, saida restaura altura e marcha")
    await setup(Lab,710,144)
    await tap("ride",2)
    Input.action_press("move_right")
    var support: Vector2 = p.position
    for i in 50:
        if not p.is_on_floor(): break
        support = p.position
        await step()
    await tap("ride",2)
    await tap("jump",2)
    verify(is_equal_approx(p.velocity.y,-p.jump_speed) and p.visual.dust.global_position.distance_to(support)<0.1,"Poeira da borda ao desmontar no ar, apoio %s, emissao %s"%[str(support),str(p.visual.dust.global_position)])
    await setup(Lab,659)
    press(KEY_W,true)
    await step(20)
    press(KEY_W,false)
    await step(3)
    var hold: Vector2 = p.position
    var frame := sprite.frame
    await step(21)
    verify(p.state==p.State.CLIMB and hold==p.position and frame==sprite.frame and sprite.animation==&"climb" and p.collision_mask==1,"Escada, W antes do salto, pausa em y=%.2f"%hold.y)
    press(KEY_W,true)
    await step(53)
    press(KEY_W,false)
    await step(3)
    verify(p.state==p.State.MOVE and absf(p.position.y-144)<1 and p.is_on_floor() and p.collision_mask==9,"Escada, chega ao alto na plataforma")
    press(KEY_S,true)
    await step(80)
    press(KEY_S,false)
    await step(4)
    verify(p.state==p.State.MOVE and absf(p.position.y-240)<1 and p.is_on_floor() and p.collision_mask==9,"Escada, desce e solta no chao")
    await setup(Lab,855)
    await tap("move_right",86)
    var safe: Vector2 = p.last_safe
    var depth: float = p.position.y - 246
    verify(p.state==p.State.SWIM and absf(depth-12)<1 and sprite.animation==&"swim","Boiando %.2f px"%depth)
    var low := -1
    var drown := -1
    var exit := -1
    var tick := 0
    Input.action_press("down")
    for i in 500:
        await step()
        tick += 1
        if low<0 and p.position.y-246>29: low=tick
        if drown<0 and p.state==p.State.DROWN: drown=tick
        if drown>0 and p.state==p.State.MOVE:
            exit=tick
            break
    Input.action_release("down")
    verify(low>0 and abs(drown-low-360)<=1 and abs(exit-drown-48)<=1 and p.position.distance_to(safe)<1 and p.gear.hp==p.gear.max_hp and p.oxygen==p.oxygen_seconds,"Afogamento, oxigenio por %s ticks, retorno em %s, ponto %s"%[drown-low,exit-drown,str(safe)])
    for side in [-1,1]:
        await setup(Lab,855 if side==1 else 1180)
        var command := "move_right" if side==1 else "move_left"
        Input.action_press(command)
        await step(175)
        var swimming: bool = p.state==p.State.SWIM
        verify(swimming and sprite.global_position.x >= 927.0 and sprite.global_position.x <= 1101.0, "Braçada contida na margem %d"%side)
        await tap("jump",2)
        await step(40)
        verify(swimming and is_zero_approx(sprite.position.x) and p.is_on_floor() and p.state==p.State.MOVE and not p.in_water and ((p.position.x>1128) if side>0 else (p.position.x<900)), "Piscina, saida em direcao %d"%side)
    await setup(Lab,90)
    press(KEY_W,true)
    await step(3)
    press(KEY_W,false)
    verify(p.velocity.y < -320 and sprite.animation==&"jump","W inicia salto fora da escada")
    scene.free()
    print("Verificacoes ",checks," falhas ",failures)
    quit(int(failures>0))
