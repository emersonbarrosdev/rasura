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


var effects := []
var poses := []
var start_tick := 0
var deaths := []
func on_ink(fx: Node2D) -> void:
    effects.append(fx)
    print("Tinta no passo ", Engine.get_physics_frames()-start_tick, " em ",fx.global_position)

func pair(lethal: bool) -> Array:
    # Mesmo alinhamento entre os relogios de desenho e fisica nos dois ensaios.
    await process_frame
    await physics_frame
    await setup(Lab,194)
    var target := scene.get_node("Contact")
    if not lethal: target.hp = 120
    scene.get_node("InkDeaths").ink_started.connect(on_ink)
    var hits := []
    target.struck.connect(func(n, _down): hits.append(n))
    target.defeated.connect(func(feet): deaths.append(feet))
    effects.clear()
    deaths.clear()
    poses.clear()
    var sequence := []
    var hold := [0,0,0]
    var paused_while_active := false
    var valid := true
    var stains := []
    var removed := -1
    start_tick = Engine.get_physics_frames()
    for i in 245:
        match i:
            0,19: Input.action_press("punch")
            2,21: Input.action_release("punch")
            38: Input.action_press("equip_bat")
            40:
                Input.action_release("equip_bat")
                Input.action_press("special")
            42: Input.action_release("special")
            76:
                Input.action_press("move_right")
                Input.action_press("jump")
            84: Input.action_release("jump")
            86: Input.action_press("jump")
            96: Input.action_release("jump")
            100: Input.action_press("dash")
            103: Input.action_release("dash")
            140: Input.action_release("move_right")
        await step()
        valid = valid and not paused and Engine.time_scale==1.0
        if target.impact_pose>0: hold[hits.size()-1]+=1
        if sprite.animation not in poses: poses.append(sprite.animation)
        sequence.append([p.global_position,p.velocity,p.is_on_floor(),p.air_jumps_left,p.coyote_left,p.dash_left,p.cooldown_left,p.state,sprite.animation,sprite.frame,target.global_position,target.velocity,target.down])
        if not effects.is_empty():
            var fx = effects.front()
            if not is_instance_valid(fx):
                if removed<0: removed=i
            else:
                if fx.ground.is_finite() and not fx.ground in stains: stains.append(fx.ground)
                valid = valid and fx.global_position.distance_to(deaths.front()+Vector2.UP*18)<0.1
    verify(valid and hits == [12,12,40] and effects.size()==int(lethal) and deaths.size()==int(lethal),"Derrota=%s contatos=%s tintas=%s poses=%s"%[lethal,str(hits),effects.size(),str(poses)])
    verify(hold.all(func(n): return n==3),"Retenção por contato, em passos a 60 Hz " + str(hold))
    if lethal:
        verify(removed>0 and stains.size()==1 and absf(stains[0].y-240)<0.1,"Marca em %s descarte no passo %d"%[str(stains),removed])
    return sequence

func run() -> void:
    await step(26)
    var a := await pair(false)
    var b := await pair(true)
    var changes := []
    for i in a.size():
        if a[i]!=b[i]:
            print("Div ",i," Campos ",range(a[i].size()).filter(func(j): return a[i][j]!=b[i][j]))
            changes.append(i)
    if changes.size()>0: print("Primeira divergencia ",changes.front(),"\n",a[changes.front()],"\n",b[changes.front()])
    verify(changes.is_empty(),"Trajetoria, relogios, poses e colisoes identicos em %d de %d passos"%[b.size()-changes.size(),b.size()])
    await setup(Lab,194)
    effects.clear()
    scene.get_node("InkDeaths").ink_started.connect(on_ink)
    Engine.time_scale=0.75
    for actor in ["Contact","Dodge","Retreat"]:
        var body := scene.get_node(actor)
        body.take_hit(1000,1,false)
        body.take_hit(1000,1,false)
    await step(2)
    verify(effects.size()==3 and effects[0].ink.material != effects[1].ink.material and effects[1].ink.material != effects[2].ink.material and effects[0].core_particles.process_material!=effects[1].core_particles.process_material,"Tres derrotas simultaneas, uma emissao por alvo e materiais separados")
    paused=true
    var age: float = effects[0].age
    await step(12)
    verify(paused and is_equal_approx(Engine.time_scale,0.75) and effects[0].age==age,"Pausa externa respeitada e efeito suspenso")
    paused=false
    await step(230)
    verify(effects.all(func(item): return not is_instance_valid(item)) and is_equal_approx(Engine.time_scale,0.75),"Apos retomar, descarte sem interferir na escala externa")
    Engine.time_scale=1.0
    scene.free()
    print("Verificacoes ",checks," falhas ",failures)
    quit(int(failures>0))
