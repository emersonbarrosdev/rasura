extends Node
## No PC injeta teclas. No Android passa pelo hit-test do controle de toque.
## O instante zero é a entrega do evento à Godot, antes da física do jogador.
@onready var arena := get_parent()
var hero
@onready var ui = arena.get_node("Overlay/Controls")
var sprite: AnimatedSprite2D
var mobile := OS.has_feature("android") or "--toque" in OS.get_cmdline_user_args()
var failures := 0
var isolated := true
var sprint_touch := false
var checks := 0
const KEYS := {&"move_right":KEY_D, &"move_left":KEY_A, &"run":KEY_SHIFT, &"ride":KEY_F, &"jump":KEY_SPACE}

func _ready() -> void:
    run.call_deferred()

func verify(ok: bool, label: String) -> void:
    checks += 1
    if not ok:
        failures += 1
    print("OK GM " if ok else "FALHA GM ", label)

func send(action: StringName, pressed: bool) -> void:
    if not mobile:
        var key := InputEventKey.new()
        key.keycode = KEYS[action]
        key.pressed = pressed
        Input.parse_input_event(key)
        Input.flush_buffered_events()
        return
    if action == &"run":
        return # O extremo do direcional aciona o sprint.
    var event := InputEventScreenTouch.new()
    event.pressed = pressed
    if action in [&"move_left", &"move_right"]:
        event.index = 0
        var factor := (0.95 if sprint_touch else 0.65) * (-1.0 if action == &"move_left" else 1.0)
        event.position = ui.stick_center + Vector2(ui.pad_radius * factor, 0)
    else:
        event.index = 1
        event.position = ui.buttons[action][0]
    get_viewport().push_input(event, true)

func ticks(n: int) -> void:
    for _i in n:
        await get_tree().physics_frame
        isolated = isolated and hero.capsule.global_scale == Vector2.ONE and sprite.position == Vector2.ZERO

# Centro da sola nos pixels opacos da linha de apoio da célula de 192 × 104.
func soles(clip: StringName) -> Dictionary:
    var bank := sprite.sprite_frames
    var atlas := (bank.get_frame_texture(clip,0) as AtlasTexture).atlas.get_image()
    var positions := {}
    var half := bank.get_frame_count(clip) >> 1
    for i in 2 * half:
        if i % half < 2 or i % half > (6 if clip == &"walk" else 4):
            continue
        var cell := bank.get_frame_texture(clip,i) as AtlasTexture
        var origin := Vector2i(cell.region.position)
        var left := 144
        var right := 0
        for x in range(48,144):
            if atlas.get_pixel(origin.x+x,origin.y+99).a > 0.45:
                left = mini(left,x)
                right = maxi(right,x)
        if right >= left:
            positions[i] = (left+right+1)*0.5 - hero.FOOT_PIVOT.x
    return positions

# Injetar antes de entrar no ciclo de física. O sinal physics_frame antecede
# o Player e o InputRouter. A amostra após um tick observa o primeiro efeito.
func before_step(action: StringName) -> void:
    await get_tree().process_frame
    send(action,true)
    await get_tree().physics_frame

func segment(sprinting: bool, direction: int) -> void:
    sprint_touch = sprinting
    var action := &"move_left" if direction < 0 else &"move_right"
    var clip := &"run" if sprinting else &"walk"
    var speed: float = hero.run_speed if sprinting else hero.walk_speed
    var anchors := soles(clip)
    var start_x: float = hero.position.x
    var first := 0
    var full := 0
    var spread := 0.0
    var samples := 0
    var planted := false
    var low := 0.0
    var high := 0.0
    var contacts := 0
    var half := sprite.sprite_frames.get_frame_count(clip) >> 1
    var side := -1
    if sprinting:
        send(&"run",true)
    await before_step(action)
    for i in range(1,37 if sprinting else 41):
        await ticks(1)
        if first == 0 and (hero.position.x - start_x) * direction > 0.01:
            first = i
        if full == 0 and is_equal_approx(hero.velocity.x, direction*speed):
            full = i
        if sprite.animation != clip or full == 0 or not anchors.has(sprite.frame):
            planted = false
            continue
        var x := sprite.to_global(Vector2(anchors[sprite.frame] * direction, 0)).x
        var foot := int(sprite.frame >= half)
        if not planted or side != foot:
            planted = true
            low = x
            high = x
            side = foot
            samples = 1
            continue
        samples += 1
        if samples == 2:
            contacts += 1
        low = minf(low,x)
        high = maxf(high,x)
        spread = maxf(spread,high-low)
    var end_x: float = hero.position.x
    send(action,false)
    if sprinting:
        send(&"run",false)
    var stopped := 0
    for i in range(1,12):
        await ticks(1)
        if is_zero_approx(hero.velocity.x):
            stopped = i
            break
    print("GM ",clip, " dir=",direction," primeiro=",first," cheio=",full," freio=",stopped,
        " distancia_freio=%.2f px apoios=%d deriva_max=%.3f px" % [absf(hero.position.x-end_x),contacts,spread])
    verify(first == 1 and full in range(1,9) and stopped in range(1,8), "Resposta de " + clip)
    verify(contacts >= 2 and spread <= 0.6, "Apoios de " + clip)
    await ticks(4)

func run() -> void:
    # No APK o filho entra na árvore antes de LevelRoot concluir o _ready.
    hero = arena.hero
    sprite = hero.sprite
    arena.enemy.set_physics_process(false)
    await ticks(10)
    print("GM ",OS.get_name()," toque=",mobile," hz=",Engine.physics_ticks_per_second)
    await segment(false,1)
    await segment(true,-1)
    await segment(true,1)
    await segment(false,-1)
    var support: Vector2 = hero.global_position
    await before_step(&"jump")
    await ticks(1)
    print("GM impulso ",hero.velocity," at=",hero.position," resp=",hero.sprite.animation," poeira=",hero.dust_particles.global_position," suporte=",support)
    verify(hero.velocity.y < 0 and hero.dust_particles.global_position.distance_to(support)<0.2,"Impulso no primeiro tick e poeira no apoio")
    var high := 1.0
    for i in 55:
        high = maxf(high,hero.visual.scale.y)
        if hero.is_on_floor():
            break
        await ticks(1)
    send(&"jump",false)
    var low: float = hero.visual.scale.y
    var anchor: Vector2 = hero.dust_particles.global_position
    var restored := 0
    for i in range(1,10):
        await ticks(1)
        low = minf(low,hero.visual.scale.y)
        if restored == 0 and hero.visual.scale.is_equal_approx(Vector2.ONE):
            restored = i
    print("GM salto_y=%.3f pouso_y=%.3f recuperacao_ticks=%d" % [high,low,restored])
    verify(hero.is_on_floor() and high > 1.02 and high <= 1.05 and low >= 0.94 and low < 0.99 and restored in range(1,6),
        "Deformação contida e retorno ao repouso")
    verify(hero.global_position.distance_to(anchor)<0.2 and hero.dust_particles.global_position == anchor,"Poeira fixa no pouso")
    await before_step(&"jump")
    await ticks(3)
    send(&"jump",false)
    for i in 40:
        if hero.is_on_floor():
            break
        await ticks(1)
    await before_step(&"ride")
    await ticks(1)
    send(&"ride",false)
    var neutral := true
    for i in 24:
        neutral = neutral and hero.visual.scale.is_equal_approx(Vector2.ONE) and hero.state == hero.State.RIDE
        await ticks(1)
    verify(neutral and sprite.animation == &"skate_ride","Prancha sem escala ao montar logo após pousar")
    verify(isolated and sprite.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST,"Colisão, origem e Nearest")
    # Libere também a última amostra do mixer ao gravar com --write-movie.
    get_tree().root.get_node("AudioManager").stop_session()
    await ticks(4)
    print("Fim GM | verificacoes=",checks," | falhas=",failures)
    get_tree().quit(int(failures>0))
