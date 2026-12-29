extends "res://tests/combat_lab.gd"

var clips_started: Array[StringName] = []
var flicks := 0

func check_round(mounted: bool) -> void:
    clips_started.clear()
    flicks = 0
    var ctrl = p.idle_controller
    ctrl.reset_cycle()
    var initial: Vector2 = p.global_position
    var durability: Array = p.gear.durability.duplicate()
    var charge: float = p.gear.special
    var selected: int = p.gear.mode
    var start := Engine.get_physics_frames()
    var started: Array[int] = []
    var gaps: Array[int] = []
    var last_end := 0
    var last := false
    var safe := true
    for n in 2400:
        await physics_frame
        var playing: bool = ctrl.is_active()
        if playing and not last:
            var tick := Engine.get_physics_frames()-start
            started.append(tick)
            if last_end: gaps.append(tick-last_end)
        if not playing and last: last_end = Engine.get_physics_frames()-start
        last = playing
        safe = safe and p.global_position.distance_to(initial)<0.05 and p.is_on_floor() and p.capsule.global_scale==Vector2.ONE and not p.locked
        if clips_started.size() == 4 and not playing: break
    print("Ciclo ",clips_started," em ",started," intervalos ",gaps)
    expect(started.size()==4 and started[0]==1200 and gaps==[120,120,120],"20 s antes da fila e 2 s entre ações")
    var prefix := "ride_" if mounted else "idle_"
    for suffix in ["kickflip","shove_it","nose_pick","look_around"]:
        expect(clips_started.count(StringName(prefix+suffix))==1,"Uma execução de "+prefix+suffix)
    expect(flicks==1 and not ctrl.is_active(),"Um peteleco por rodada completa")
    expect(safe and p.gear.mode==selected and p.gear.durability==durability and p.gear.special==charge,"Sem movimento, trava, troca ou custo")

# Injeta antes do próximo tick e confere o resultado após o corpo processá-lo.
func one_tick(command: StringName) -> void:
    await process_frame
    var before := Engine.get_physics_frames()
    Input.action_press(command)
    await physics_frame
    await process_frame
    Input.action_release(command)
    expect(Engine.get_physics_frames()==before+1, "Um único passo de física para "+command)

func run() -> void:
    await setup(84)
    var ctrl = p.idle_controller
    p.sprite.animation_changed.connect(func():
        if ctrl.is_active() and ctrl.current_action==p.sprite.animation:
            clips_started.append(p.sprite.animation))
    ctrl.screen_booger_splat.connect(func(): flicks+=1)
    await check_round(false)
    await tap("ride")
    await wait(16)
    await check_round(true)
    await tap("ride")
    await wait(16)
    ctrl.initial_wait_time = 0.1
    ctrl.between_tricks_delay = 0.1
    ctrl.idle_actions.assign([ctrl.FLICK])
    ctrl.reset_cycle()
    await wait(12)
    var key := InputEventKey.new()
    key.keycode = KEY_U
    key.pressed = true
    Input.parse_input_event(key)
    await wait(2)
    expect(not ctrl.is_active() and flicks==1,"Tecla livre interrompe o gesto sem gota")
    key.pressed = false
    Input.parse_input_event(key)
    await wait(10)
    expect(ctrl.is_active(),"Retoma a contagem após soltar a tecla")
    var point := InputEventScreenTouch.new()
    point.pressed = true
    ctrl.observe(point)
    expect(not ctrl.is_active(),"Toque interrompe sem esperar o fim")
    p.gear.durability[Mode.SKATE] = 0
    ctrl.idle_actions.assign([ctrl.FLIP,ctrl.SHOVE,ctrl.LOOK])
    await wait(10)
    expect(ctrl.current_action==ctrl.LOOK,"Prancha quebrada preserva apenas gestos sem skate")
    await one_tick("punch")
    expect(p.sprite.animation==&"punch" and not ctrl.is_active(),"Ataque no primeiro passo")
    await wait(28)
    p.gear.repair(Mode.SKATE,100)
    ctrl.idle_actions.assign([ctrl.FLIP])
    ctrl.reset_cycle()
    await wait(13)
    expect(ctrl.current_action==ctrl.FLIP,"Prancha reparada retoma manobras")
    await one_tick("jump")
    expect(p.velocity.y<0 and not ctrl.is_active(),"Pulo no primeiro passo")
    print("Fim repouso | testes=",count," falhas=",failed)
    lab.free()
    await process_frame
    quit(int(failed>0))
