extends SceneTree
## Medição em tempo real. Rodar em janela, sem --fixed-fps ou Movie Maker.
const SAMPLES := 600
var frames := PackedFloat64Array()
var actor
var foe
var hits := 0
var returns := 0
var attack_down := false

func _initialize() -> void:
    run.call_deferred()

func drive() -> void:
    # Aproximar, golpear e deixar o Borrador completar o ciclo.
    var gap: float = foe.position.x - actor.position.x
    if attack_down:
        Input.action_release(&"punch")
        attack_down = false
    elif foe.is_targetable() and absf(gap) < 29 and actor.can_process() and actor.can_start_action():
        Input.action_press(&"punch")
        attack_down = true
    if not foe.is_targetable() or absf(gap) < 19:
        Input.action_release(&"move_right")
        Input.action_release(&"move_left")
    else:
        Input.action_release(&"move_left" if gap>0 else &"move_right")
        Input.action_press(&"move_right" if gap>0 else &"move_left")

func run() -> void:
    change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
    await scene_changed
    var arena := root.get_node("Stage01")
    actor = arena.hero
    foe = arena.enemy
    foe.impact.connect(func(_at,_dir,_lethal): hits += 1)
    foe.respawned.connect(func(): returns += 1)
    frames.resize(SAMPLES)
    for i in 90:
        await process_frame
    physics_frame.connect(drive)
    var last := Time.get_ticks_usec()
    var sum := 0.0
    var long_frames := 0
    for i in SAMPLES:
        await process_frame
        var now := Time.get_ticks_usec()
        var ms := (now-last)/1000.0
        sum += ms
        frames[i] = ms
        if ms > 33.34:
            long_frames += 1
        last = now
    physics_frame.disconnect(drive)
    frames.sort()
    print("janela=%s amostras=%d FPS=%.2f p50=%.2f ms p95=%.2f ms p99=%.2f ms max=%.2f ms acima_33ms=%d impactos=%d retornos=%d" % [
        root.size, SAMPLES, 1000.0*SAMPLES/sum, frames[299], frames[569], frames[593], frames[-1], long_frames, hits, returns])
    arena.queue_free()
    for i in 10:
        await process_frame
    quit(int(hits == 0 or returns == 0))
