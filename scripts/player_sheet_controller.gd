extends "res://scripts/player_combat.gd"
## Usa o corpo e a FSM de combate. Há um só relógio de movimento por tick.
# As células medem 192 × 104. A linha da sola e da roda é a mesma.
const FOOT_PIVOT := Vector2(96,100)
const BOARD_IMAGE := preload("res://art/sprites/player/skate_flight.tres")
const POSES := {
    &"bat_swing": &"special_bat", &"yoyo_cast": &"special_yoyo",
    &"board_throw": &"skate_throw", &"close_dash": &"dash",
    &"spin_combo": &"special_combo", &"sit_fall": &"bail"
}
# Posição da mão no recorte de cada pose, relativa ao apoio do jogador.
const GRIP := [Vector2(-15,-28),Vector2(15,-22),Vector2(19,-25),
    Vector2(20,-25),Vector2(17,-22),Vector2(13,-23)]

@onready var idle_controller := $PlayerIdleController
@onready var wheel_contact: Marker2D = $Visual/WheelContact
@onready var sprite: AnimatedSprite2D = $Visual/Silhouette
@onready var dust_particles: GPUParticles2D = $Dust
@onready var steps: GPUParticles2D = $FootDust
@onready var foam: GPUParticles2D = $Foam
@onready var bubbles: GPUParticles2D = $Bubbles
@onready var fx_particles: GPUParticles2D = $FxParticles

# Os sinais body_entered/exited das zonas chamam set_ladder e set_water
# na base. A referência e o lock têm uma só fonte de verdade.
var on_ladder: bool:
    get: return is_instance_valid(ladder)
var in_water: bool:
    get: return is_instance_valid(water)
var locked: bool:
    get: return action_locked
var pending_pickup: StringName
var pickup_left := 0.0
var presentation_time := 0.0
var step_recovery := 0.0

func _ready() -> void:
    super()
    var cell := sprite.sprite_frames.get_frame_texture(&"skate_ride",0)
    sprite.offset = cell.get_size() * 0.5 - FOOT_PIVOT
    sprite.position = wheel_contact.position
    # Reutiliza o emissor que o AnimationPlayer já aciona no pulo e no pouso.
    dust_particles.name = &"DustParticles"
    visual.dash_has_painted_trail = true
    effects.spool = preload("res://art/sprites/player/yoyo_flight.png")
    picked_up.connect(_on_pickup)
    action_changed.connect(_on_action)
    sprite.frame_changed.connect(_on_frame)
    idle_controller.setup(self,sprite)

func _pose(clip: StringName, rate := 1.0) -> void:
    super(POSES.get(clip,clip),rate)
    if clip == &"yoyo_cast":
        effects.grip = GRIP[0]

func _sync_climb(_vertical: float) -> void:
    # A altura real após a colisão guia os dois sentidos, inclusive em pausa.
    var height_px := ladder.global_position.y - global_position.y
    visual.sync_ladder(height_px,ladder.height,ladder.RUNG_PX)

# As duas transições reutilizam os mesmos desenhos em ordens opostas.
# Só ao inverter no meio da manobra é preciso espelhar o instante do clipe.
func _board_transition(clip: StringName) -> void:
    var reverse := sprite.animation in [&"skate_mount", &"skate_dismount"]
    var frame := sprite.frame
    var fraction := sprite.frame_progress
    _pose(clip)
    if reverse:
        sprite.set_frame_and_progress(sprite.sprite_frames.get_frame_count(clip)-1-frame, 1.0-fraction)

func _dismount() -> void:
    _board_transition(&"skate_dismount")

func _ride(axis: float, delta: float) -> void:
    if sprite.animation == &"skate_dismount":
        if inputs.pressed(&"ride"):
            _board_transition(&"skate_mount")
        elif not sprite.is_playing() or not is_on_floor():
            _finish()
        # Devolve o embalo ao passo normal se o direcional continuar pressionado.
        if not is_zero_approx(axis):
            facing = int(signf(axis))
            sprite.flip_h = facing < 0
        _accelerate(axis * (run_speed if inputs.held(&"run") else walk_speed),is_on_floor(),delta)
        _gravity(delta)
        return
    super(axis,delta)
    if state == State.AIR_KICK and is_instance_valid(sliding_board):
        var board: Sprite2D = sliding_board.get_node("Sprite2D")
        board.texture = preload("res://art/sprites/player/skate_slide.png")
        board.scale = Vector2(0.5,0.5)
        board.flip_h = facing < 0

func _ride_pose(_delta: float) -> void:
    # Na frenagem a prancha ainda aponta no sentido do deslocamento.
    # Só o desenho espera a velocidade cruzar zero. O input continua imediato.
    var speed := absf(velocity.x)
    var left := velocity.x < 0 if speed > 0.01 else sprite.flip_h
    var turning := sprite.flip_h != left
    if not is_on_floor() or velocity.y < 0:
        _pose(&"skate_flip")
    elif sprite.animation == &"skate_mount" and sprite.is_playing():
        # Quem já vem em movimento apoia o pé antes de retomar a remada.
        sprite.speed_scale = lerpf(1.0,1.55,minf(speed/ride_speed,1.0))
    elif speed > 0.01:
        _pose(&"skate_ride",speed / ride_speed)
        if turning:
            sprite.set_frame_and_progress(0,0.0)
    elif idle_controller.is_active():
        return
    elif sprite.animation == &"skate_brake" and sprite.is_playing():
        return
    elif sprite.animation == &"skate_ride" and sprite.frame > 0 and sprite.frame <= 6:
        # Volta pelo ar sem completar uma remada com a prancha parada.
        var entry: int = [0,3,1,0,0,1,3][sprite.frame]
        _pose(&"skate_brake")
        sprite.set_frame_and_progress(entry,0.0)
    else:
        var recovering := sprite.animation == &"skate_ride" and sprite.frame >= 7 and sprite.frame < 17
        _pose(&"skate_ride",1.0 if recovering else 0.0)
    sprite.flip_h = left

func _throw(delta: float) -> void:
    var launched := is_instance_valid(cast)
    super(delta)
    if not launched and is_instance_valid(cast):
        var board: Sprite2D = cast.get_node("Sprite2D")
        board.texture = BOARD_IMAGE
        board.scale = Vector2(0.42,0.42)
        board.flip_h = facing < 0

func _on_action(next: int) -> void:
    idle_controller.reset_cycle()
    if next == State.RIDE:
        _pose(&"skate_mount")
    if next == State.SWIM:
        var spray: GPUParticles2D = $WaterSplash
        spray.global_position = Vector2(global_position.x,water.global_position.y)
        spray.restart()
    if next in [State.SWIM,State.DROWN,State.KNOCKDOWN,State.DEATH]:
        pickup_left = 0.0

# As partículas ficam no contato registrado, mesmo se o jogador já virou.
func _spray(node: GPUParticles2D, origin: Vector2, drift: float) -> void:
    var particles := node.process_material as ParticleProcessMaterial
    particles.direction = Vector3((1.0 if sprite.flip_h else -1.0)*drift,-1,0).normalized()
    node.global_position = origin
    node.restart()

func _step_dust() -> void:
    if not is_on_floor() or step_recovery > 0.0 or absf(velocity.x) < 32.0:
        return
    var board := sprite.animation == &"skate_ride"
    var fast := sprite.animation == &"run"
    var dx := -7.0
    if not board:
        var key := &"run_heel" if fast else &"walk_heel"
        dx = float(sprite.sprite_frames.get_meta(key,0.0))
    step_recovery = 0.095
    steps.amount_ratio = 1.0 if board else (0.6 if fast else 0.4)
    var contact := wheel_contact.global_position if board else global_position
    _spray(steps,contact + Vector2((-1 if sprite.flip_h else 1)*dx,-1),1.06)

func _stroke() -> void:
    if not in_water or state != State.SWIM:
        return
    var surface: float = water.global_position.y
    var depth := global_position.y - surface
    if depth <= 24.0:
        if absf(velocity.x) > 8.0:
            _spray(foam,Vector2(sprite.global_position.x-facing*14,surface),1.0)
    else:
        _spray(bubbles,sprite.global_position + Vector2(facing*11,-12),0.18)

func _on_frame() -> void:
    match sprite.animation:
        &"walk",&"run":
            # Segundo intervalo após o contato do calcanhar em cada perna.
            var half := sprite.sprite_frames.get_frame_count(sprite.animation) >> 1
            if half > 2 and not visual.gait.transferring and sprite.frame % half == 2:
                _step_dust()
        &"skate_ride":
            if sprite.frame == 6:
                _step_dust()
        &"swim":
            if sprite.frame in [1,7]:
                _stroke()
        &"special_yoyo":
            effects.grip = GRIP[mini(sprite.frame,GRIP.size()-1)]
            if sprite.frame == 3:
                _burst(Vector2(114,-23), Color("00f0ff"))
        &"special_bat":
            if sprite.frame == 3:
                _burst(Vector2(30,-28),Color("ff963f"))
        &"special_combo":
            if sprite.frame in [1,4]:
                _burst(Vector2(21,-22),Color("ff007f"))
        &"skate_throw":
            if sprite.frame == 2:
                _burst(Vector2(15,-21),Color("00f0ff"))
        &"powerup_burst":
            if sprite.frame == 2:
                _burst(Vector2(0,-17),Color("ff4078"))

func _burst(local: Vector2, tint: Color) -> void:
    fx_particles.global_position = global_position + Vector2(local.x*facing,local.y)
    fx_particles.modulate = tint
    fx_particles.restart()

func _on_pickup(kind: StringName) -> void:
    var power := kind == &"red_jacket"
    _burst(Vector2(0,-18),Color("ff4060") if power else Color("62ffed"))
    if pickup_left > 0.0 and pending_pickup == &"powerup_burst":
        return
    pending_pickup = &"powerup_burst" if power else &"pickup_item"
    pickup_left = 0.45

func _on_zero_hp() -> void:
    # Mantém a cápsula baixa se a derrota aconteceu sob o duto.
    velocity = Vector2.ZERO
    _present(State.DEATH,&"death")

func _present(next: int, clip: StringName) -> void:
    machine.change(next)
    _pose(clip)
    var bank := sprite.sprite_frames
    presentation_time = bank.get_frame_count(clip) / bank.get_animation_speed(clip)

func _interrupt_pickup() -> bool:
    for key in [&"dash",&"jump",&"punch",&"kick",&"special",&"ride",&"cycle",
            &"equip_skate",&"equip_yoyo",&"equip_bat",&"up",&"down",&"move_left",&"move_right"]:
        if inputs.pressed(key):
            return true
    return false

func _fit_water_pose() -> void:
    # A braçada é mais larga que a cápsula em pé. Respeite as margens
    # só no desenho, sem deslocar o corpo, a câmera ou o pivô do atlas.
    if state in [State.SWIM, State.DROWN] and in_water:
        # O alcance máximo dos doze desenhos é 26,5 px do lado do tênis.
        var inset := minf(27.0,water.size.x * 0.5)
        var x := global_position.x - water.global_position.x
        sprite.position.x = clampf(x,inset,water.size.x-inset) - x
    else:
        sprite.position.x = 0.0

func _update_lean(delta: float) -> void:
    # A compressão de pouso deve terminar antes da inclinação de marcha.
    if not is_on_floor() or visual.effects.is_playing():
        visual.gait.last_speed = get_real_velocity().x
        sprite.skew = 0.0
        return
    sprite.skew = visual.gait.lean(sprite,get_real_velocity().x,delta)

func _physics_process(delta: float) -> void:
    # Ao sair do skate o próximo comando já pode pertencer ao movimento a pé.
    # Também vale no ar para preservar o pulo duplo após F.
    if state == State.RIDE and (dismount_requested or sprite.animation == &"skate_dismount"):
        for key in [&"jump",&"dash",&"punch",&"kick",&"special"]:
            if inputs.pressed(key):
                _finish()
                break
    step_recovery = maxf(0.0,step_recovery-delta)
    # Coleta comum só posa se houver uma parada breve. A jaqueta ganha o
    # destaque ao tocar o chão. Um novo comando sempre interrompe a celebração.
    if pickup_left > 0:
        pickup_left = maxf(0.0,pickup_left-delta)
        var stopped := absf(velocity.x) < 1.0
        if can_start_action() and is_on_floor() and (stopped or pending_pickup == &"powerup_burst") and not _interrupt_pickup():
            pickup_left = 0
            _present(State.COLLECT,pending_pickup)
    if state == State.COLLECT and (_interrupt_pickup() or in_water or not is_on_floor()):
        _finish()
    if state not in [State.COLLECT,State.DEATH]:
        super(delta)
        _fit_water_pose()
        _update_lean(delta)
        var mounted := state == State.RIDE
        var resting: bool = is_on_floor() and velocity.is_zero_approx() and dash_left <= 0.0 \
            and (mounted or can_start_action()) and not in_water \
            and (idle_controller.is_active() or sprite.animation == (&"skate_ride" if mounted else &"idle"))
        idle_controller.tick(delta,resting,mounted)
        return
    sprite.position.x = 0.0
    machine.tick(delta)
    cooldown_left = maxf(0.0,cooldown_left-delta)
    velocity.x = move_toward(velocity.x,0,braking*delta)
    _gravity(delta)
    move_and_slide()
    if machine.elapsed >= presentation_time:
        if state == State.DEATH:
            _respawn()
        else:
            _finish()
            _pose(&"idle")
