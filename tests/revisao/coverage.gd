extends SceneTree
const Play := preload("res://scenes/playground.tscn")
const Lab := preload("res://scenes/levels/combat_lab.tscn")
var scene: Node2D
var p
var sprite: AnimatedSprite2D
func _initialize() -> void:
    run.call_deferred()

func step(n := 1) -> void:
    for i in n:
        await physics_frame
        if is_instance_valid(sprite): inspect()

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
    last_observed = p.position
    p.respawned.connect(func(_point): did_respawn=true)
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


var clips := {}
var states := {}
var last_observed: Vector2
var did_respawn := false
var safety := []
var attack_hits := []
var max_delta_pos := 0.0
var consecutive := 0
var max_locked := 0
func inspect() -> void:
    var desc := "%s/%d"%[sprite.animation,sprite.frame]
    if not clips.has(sprite.animation): clips[sprite.animation]={}
    var clip: Dictionary = clips[sprite.animation]
    clip[sprite.frame] = clip.get(sprite.frame,0)+1
    states[p.State.keys()[p.state]]=true
    if p.state==p.State.RIDE and absf(p.velocity.x)>1.0 and sprite.flip_h!=(p.velocity.x<0):
        safety.append(["inversao de skate",desc,p.velocity])
    if p.locked: consecutive += 1
    else: consecutive=0
    max_locked=max(max_locked,consecutive)
    var step_len: float = 0.0 if did_respawn else p.position.distance_to(last_observed)
    last_observed = p.position
    did_respawn = false
    max_delta_pos=maxf(max_delta_pos,step_len)
    if p.capsule.global_scale!=Vector2.ONE or not sprite.visible or not p.position.is_finite() or step_len>11 or p.gear.stamina<0 or p.gear.special<0:
        safety.append(["transform",desc,p.position,step_len])
    if p.locked and (p.buffer_left>0 or p.dash_buffer_left>0 or p.dash_left>0):
        safety.append(["lock",desc,p.buffer_left,p.dash_buffer_left,p.dash_left])
    if p.state!=p.State.CLIMB and p.collision_mask!=9: safety.append(["mask",desc,p.collision_mask])
    if sprite.animation!=p.visual.state: safety.append(["visual",desc,p.visual.state])
    if p.is_on_floor() and sprite.animation==&"idle" and absf(p.velocity.x)>25: safety.append(["idle",desc,p.velocity])

func moves(x: float, action: StringName, count: int, tool := "") -> void:
    await setup(Lab,x)
    if tool!="": await tap(tool,3)
    scene.get_node("Contact").struck.connect(func(damage,down): attack_hits.append([sprite.animation,sprite.frame,damage,down]))
    await tap(action,3)
    if p.locked:
        var before := [p.gear.mode,p.gear.durability.duplicate(),p.gear.stamina]
        await tap("equip_yoyo",2)
        await tap("jump",2)
        await tap("dash",2)
        await tap("special",2)
        var after := [p.gear.mode,p.gear.durability.duplicate(),p.gear.stamina]
        verify(before==after and p.velocity.y==0 and p.dash_left==0,"Bloqueio durante %s/%s"%[action,tool])
    await step(count)
    verify(not p.locked and p.can_start_action() and p.is_on_floor() and sprite.animation==&"idle","Retorno de %s/%s"%[action,tool])

func run() -> void:
    await setup(Lab,94)
    p.idle_controller.initial_wait_time = 0.1
    p.idle_controller.between_tricks_delay = 0.1
    await step(520)
    await tap("ride",2)
    await step(429)
    await tap("ride",2)
    await step(18)
    await setup(Lab,94)
    await step(67)
    Input.action_press("move_right")
    await step(27)
    Input.action_press("run")
    await step(30)
    Input.action_release("move_right")
    Input.action_press("move_left")
    await step(10)
    await tap("jump",11)
    await step(34)
    Input.action_release("move_left")
    Input.action_release("run")
    await step(13)
    await tap("jump",15)
    await step(31)
    await tap("dash",11)
    await step(30)
    await moves(194,"punch",25)
    await moves(194,"kick",31)
    await moves(194,"special",46,"equip_bat")
    await moves(137,"special",46,"equip_yoyo")
    await moves(90,"special",90)
    print("Contatos e pose lida antes de _process ",attack_hits)
    await setup(Lab,90)
    await tap("ride",4)
    await tap("move_right",13)
    await tap("jump",31)
    await step(17)
    await tap("kick",45)
    await step(24)
    verify(p.state==p.State.MOVE and not is_instance_valid(p.sliding_board),"Chute solta prancha e devolve controle")
    await setup(Lab,595)
    await tap("ride",2)
    await tap("move_right",65)
    verify(clips[&"skate_ride"].size()==24, "Remada, retorno do pé e deslize em 24 poses")
    await setup(Lab,620)
    await tap("ride",2)
    await step(16)
    await tap("move_right",9)
    await step(27)
    verify(clips.has(&"skate_brake") and sprite.animation==&"skate_ride" and sprite.frame==0 and is_zero_approx(sprite.speed_scale), "Frear recolhe o pé sem nova remada")
    await tap("move_right",13)
    await tap("move_left",29)
    verify(sprite.flip_h and p.velocity.x<0, "Prancha completa a inversão após a frenagem")
    await setup(Lab,406)
    await tap("ride",3)
    await tap("move_right",26)
    await step(46)
    verify(p.state==p.State.MOVE and p.gear.hp==84,"Tombo ao bater no duto")
    await setup(Lab,450)
    Input.action_press("down")
    await step(8)
    await tap("move_right",100)
    Input.action_release("down")
    await step(4)
    await setup(Lab,659)
    await tap("up",66)
    await tap("move_right",41)
    await step(40)
    verify(p.has_red_jacket,"Jaqueta recolhida no alto")
    p.gear.hp-=30
    p.collect_item("life")
    await step(42)
    await tap("dash",3)
    p.take_damage(1000)
    await step(60)
    verify(not p.locked and p.gear.hp==p.gear.max_hp,"Derrota interrompe dash, retorno ao controle")
    await setup(Lab,855)
    await tap("move_right",93)
    await tap("down",402)
    await step(60)
    print("Estados ",states.keys())
    var missing := []
    var partial := {}
    for clip in sprite.sprite_frames.get_animation_names():
        if not clips.has(clip): missing.append(clip)
        elif clips[clip].size()!=sprite.sprite_frames.get_frame_count(clip):
            partial[clip]=[clips[clip].size(),sprite.sprite_frames.get_frame_count(clip)]
    print("Clipes ",clips.keys())
    print("Exposicoes incompletas ",partial)
    verify(missing.is_empty() and states.size()==p.State.size(),"%d clipes e %d estados, ausentes=%s"%[clips.size(),states.size(),str(missing)])
    verify(safety.is_empty() and max_locked<90,"Invariantes de pose/colisao, travas maximas %d e deslocamento max %.4f, ocorrencias %d %s"%[max_locked,max_delta_pos,safety.size(),str(safety.slice(0,4))])
    scene.free()
    print("Verificacoes ",checks," falhas ",failures)
    quit(int(failures>0))
