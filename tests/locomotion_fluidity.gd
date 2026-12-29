extends "res://tests/single_screen.gd"
## A arena usa velocidades diferentes das do treino. Meça a transferência
## do peso, os comandos rápidos e a poeira também no Player do F5.

var contacts := 0
var wrong_contact := false
var peak_lean := 0.0

func track_step() -> void:
    var sprite: AnimatedSprite2D = hero.sprite
    if sprite.animation not in [&"walk",&"run"]:
        return
    if hero.step_recovery < 0.094:
        return
    var half := sprite.sprite_frames.get_frame_count(sprite.animation) >> 1
    if sprite.frame % half != 2:
        return
    contacts += 1
    var side := -1 if sprite.flip_h else 1
    var dx := 4.5 if sprite.animation == &"walk" else 0.5
    var sole: Vector2 = hero.global_position + Vector2(side * dx,-1)
    if not hero.is_on_floor() or hero.steps.global_position.distance_to(sole) > 0.15:
        wrong_contact = true

func segment(clip: StringName, speed: float, frames: int) -> void:
    var actor: AnimatedSprite2D = hero.sprite
    var gait = hero.visual.gait
    var nominal := 155.0 if clip == &"walk" else 220.0
    var stride := 53.6 if clip == &"walk" else 61.2
    var planted := contacts
    var start_x: float = hero.global_position.x
    var phase: float = gait.phase(actor)
    var represented := 0.0
    var stable := true
    var unique := {}
    var prev_frame := -1
    var uninterrupted := true
    for i in frames:
        await physics_frame
        unique[actor.frame] = true
        if prev_frame >= 0:
            uninterrupted = uninterrupted and actor.frame == (prev_frame+1)%actor.sprite_frames.get_frame_count(clip)
        prev_frame = actor.frame
        var now: float = gait.phase(actor)
        represented += fposmod(now - phase,1.0) * stride
        phase = now
        peak_lean = maxf(peak_lean,absf(rad_to_deg(actor.skew)))
        stable = stable and actor.animation == clip and actor.flip_h == (speed < 0)
        stable = stable and is_equal_approx(hero.velocity.x,speed) and absf(actor.speed_scale - absf(speed)/nominal)<0.001
        stable = stable and hero.capsule.global_scale == Vector2.ONE and actor.position == Vector2.ZERO
    var distance := absf(hero.global_position.x-start_x)
    check(uninterrupted, "%s sem repetir nem saltar quadros a %.0f px/s"%[clip,speed])
    check(stable and unique.size()==actor.sprite_frames.get_frame_count(clip),
        "%s em %.0f px/s com %d poses, orientação e pivô estáveis"%[clip,speed,unique.size()])
    check(absf(represented-distance)<1.0, "%s %.2f px de fase para %.2f px de movimento"%[clip,represented,distance])
    check(absf(contacts-planted-distance*2.0/stride)<1.05, "%s com %d apoios em %.2f px"%[clip,contacts-planted,distance])

func run() -> void:
    change_scene_to_file("res://scenes/stage_01.tscn")
    await scene_changed
    room = root.get_node("Stage01")
    hero = room.hero
    room.enemy.set_physics_process(false)
    hero.sprite.frame_changed.connect(track_step)
    await ticks(8)
    Input.action_press("move_right")
    await ticks(8)
    await segment(&"walk",134,34)
    var gait = hero.visual.gait
    var before: float = gait.phase(hero.sprite)
    Input.action_press("run")
    await physics_frame
    var delta_phase := fposmod(gait.phase(hero.sprite)-before,1.0)
    check(hero.sprite.animation == &"run" and delta_phase < 0.08,"Troca de marcha preserva o pé de apoio")
    await ticks(5)
    await segment(&"run",204,31)
    Input.action_release("move_right")
    Input.action_press("move_left")
    await physics_frame
    check(hero.sprite.animation == &"turn" and hero.sprite.flip_h,"Inversão imediata com pose própria")
    await ticks(10)
    await segment(&"run",-204,31)
    Input.action_release("run")
    await ticks(6)
    await segment(&"walk",-134,34)
    Input.action_release("move_left")
    await ticks(12)
    var count := contacts
    await ticks(15)
    check(contacts == count and not wrong_contact and not hero.steps.emitting,"Poeira só no apoio, sem repetição ao frear")
    check(peak_lean > 1.0 and peak_lean <= 6.51 and is_zero_approx(hero.sprite.skew) and hero.sprite.animation==&"idle",
        "Inclinação estável até %.2f graus e retorno ao repouso"%peak_lean)
    room.queue_free()
    await process_frame
    await process_frame
    print("Fim locomoção | verificacoes=",checks," | falhas=",failures)
    quit(int(failures>0))
