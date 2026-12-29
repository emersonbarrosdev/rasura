extends "res://scripts/player_sheet_controller.gd"
## A mesma cena e o mesmo canal de ações do treino, com o perfil do cais.
const Tuning := preload("res://scripts/player/player_tuning.gd")
@export var tuning: Tuning = preload("res://scripts/player/player_tuning.tres")

signal hurt(contact: Vector2, direction: int)
@onready var origin := global_position
@onready var hitbox := $Hitbox
@onready var footstep := preload("res://game/som_wav.gd").carregar("passo")
@onready var vulnerable: CollisionShape2D = $Hurtbox/CollisionShape2D
var immunity := 0.0

@export_group("Sequência de ataque")
@export_range(0.04,0.30,0.01) var combo_grace := 0.14
const KICK_COST := 25
const PUNCH_GAIN := 10
const PUNCHES := [&"combo_1",&"combo_2"]
var _next := &"combo_1"
var _link_left := 0.0
var _confirmed := false
var _follow := false
var _board_fall := false
var _alternating := false
var _interrupted := false

func _ready() -> void:
    walk_speed = tuning.walk_speed
    run_speed = tuning.run_speed
    acceleration = tuning.acceleration
    braking = tuning.braking
    turn_acceleration = tuning.turn_acceleration
    air_acceleration = tuning.air_acceleration
    air_braking = tuning.air_braking
    coyote_time = tuning.coyote_time
    jump_buffer = tuning.jump_buffer
    super()
    sprite.animation_changed.connect(_motion_sound)
    hit_confirmed.connect(_on_hit_confirmed)
    inputs.inputs_cleared.connect(_break_chain)
    action_changed.connect(_check_interruption)
    respawned.connect(func(_point: Vector2): gear.adrenaline = 50)

func _break_chain() -> void:
    _next = &"combo_1"
    _link_left = 0.0
    _confirmed = false
    _follow = false
    _alternating = false
    _interrupted = true
    inputs.discard_attacks()

func _check_interruption(next: int) -> void:
    if next not in [State.MOVE,State.ATTACK] or (next == State.ATTACK and attack not in PUNCHES and attack != &"kick"):
        _break_chain()

func _basic_attack(command: StringName) -> void:
    if command != &"punch":
        return
    if not is_on_floor():
        _break_chain()
        if gear.adrenaline >= KICK_COST and gear.stamina >= 10:
            gear.adrenaline -= KICK_COST
            _strike(&"kick",10)
        else:
            _strike(&"combo_1",6)
        return
    _interrupted = false
    var next := _next
    if next == &"kick" and gear.adrenaline < KICK_COST:
        # A terceira batida não pode iniciar outra sequência de graça.
        _break_chain()
        return
    var cost := 10 if next == &"kick" else 6
    if gear.stamina < cost:
        _break_chain()
        return
    _link_left = 0.0
    _follow = next == &"combo_2" and _confirmed
    _confirmed = false
    if next == &"kick":
        gear.adrenaline -= KICK_COST
    _strike(next,cost)

func _board_attack_pressed() -> bool:
    if not inputs.pressed(&"punch") or gear.adrenaline < KICK_COST:
        return false
    gear.adrenaline -= KICK_COST
    return true

func _on_hit_confirmed() -> void:
    if state == State.ATTACK and attack in PUNCHES and not _confirmed:
        _confirmed = true
        gear.adrenaline = mini(100,gear.adrenaline+PUNCH_GAIN)

func _end_link() -> void:
    var last := attack
    _finish()
    if _interrupted or not is_on_floor() or flying_kick:
        _break_chain()
        return
    if last == &"kick":
        _alternating = true
        _next = &"combo_1"
    else:
        _next = &"combo_2" if last == &"combo_1" and not _alternating else &"kick"
    _link_left = combo_grace
    # Troca diretamente no mesmo tick, sem inserir idle na recuperação.
    _basic_attack(inputs.take_attack(self))

func _pose(clip: StringName, rate := 1.0) -> void:
    if clip == &"crawl":
        clip = &"crouch_walk"
        rate = absf(velocity.x) / 76.0
    elif clip == &"sit_fall" and not _board_fall:
        clip = &"hurt"
    super(clip,rate)

func _step_dust() -> void:
    var ready_for_step := step_recovery <= 0
    super()
    if ready_for_step and step_recovery > 0 and sprite.animation != &"skate_ride":
        var half := sprite.sprite_frames.get_frame_count(sprite.animation) >> 1
        AudioManager.play_sample(footstep, -20, 0.92 if sprite.frame < half else 1.02, &"passo")

func _motion_sound() -> void:
    match sprite.animation:
        &"dash": AudioManager.play_sfx("dash")
        &"land", &"land_step": AudioManager.play_sample(footstep, -13, 0.78, &"pouso")
        &"jump": AudioManager.play_sfx("skate_jump", 0.05, -14)
        &"special_yoyo": AudioManager.play_sfx("yoyo_throw")
        &"special_bat": AudioManager.play_sfx("bat_swing")

func _correct_corner(delta: float) -> void:
    if tuning.corner_pixels == 0:
        return
    var motion := velocity * delta
    var hit := KinematicCollision2D.new()
    if not test_move(global_transform, motion, hit) or hit.get_normal().y < 0.25:
        return
    # Procure a menor folga, sem atravessar paredes nem teletransportar o corpo.
    # A ponta curva da cápsula pode passar um quadro antes de o ombro
    # bater. Confirme o raio inteiro para não acumular correções sucessivas.
    var clearance := motion + Vector2.UP * float(capsule.shape.radius)
    var side := 1 if hit.get_normal().x > 0.0 else -1
    for px in range(1, tuning.corner_pixels + 1):
        for sign_x: int in [side, -side]:
            var shift := Vector2(px * sign_x, 0)
            if test_move(global_transform, shift):
                continue
            if not test_move(global_transform.translated(shift), clearance):
                move_and_collide(shift)
                return

func _physics_process(delta: float) -> void:
    immunity = maxf(0.0, immunity - delta)
    if _link_left > 0.0:
        _link_left = maxf(0.0,_link_left-delta)
        if _link_left == 0.0 or not is_on_floor() or dash_left > 0.0:
            _next = &"combo_1"
            _alternating = false
            _link_left = 0.0
            _confirmed = false
    super(delta)
    if state == State.CROUCH and sprite.animation == &"crouch_walk":
        # Contra a parede a entrada continua ativa, mas o pé não patina.
        sprite.speed_scale = clampf(absf(get_real_velocity().x) / 76.0,0.0,1.0)
    var crouched: bool = capsule.shape.height < STAND_HEIGHT
    vulnerable.position.y = -13 if crouched else -19
    vulnerable.shape.size.y = 24 if crouched else 36
    sprite.self_modulate = Color("ffabab") if immunity > 0 and int(immunity * 18) % 2 else Color.WHITE

    queue_redraw()

func _update_lean(delta: float) -> void:
    # O contrapeso do chute já está no atlas. Uma inclinação extra desloca a guarda.
    if state == State.ATTACK and attack in PUNCHES:
        var target := facing * lerpf(-0.065, 0.045, smoothstep(0.02, 0.10, machine.elapsed))
        sprite.skew = lerpf(sprite.skew, target, 1.0 - exp(-35.0 * delta)) if is_on_floor() else 0.0
    else:
        super(delta)

func _targets(center: Vector2, size: Vector2) -> Array[Node2D]:
    var bodies: Array[Node2D] = []
    for area in hitbox.contacts(Vector2(center.x * facing, center.y), size):
        var body := Hurtbox.resolve(area)
        if body and not bodies.has(body):
            var ray := PhysicsRayQueryParameters2D.create(global_position + Vector2.UP*20,
                body.global_position + Vector2.UP*20, 1)
            if get_world_2d().direct_space_state.intersect_ray(ray).is_empty():
                bodies.append(body)
    return bodies

func _attack(delta: float) -> void:
    if attack not in PUNCHES and attack != &"kick":
        super(delta)
        return
    var t := machine.elapsed
    # Um passo curto acompanha o recuo do alvo apenas após conectar o jab.
    if _follow and is_on_floor() and t <= 0.10:
        velocity.x = facing * 118.0
    else:
        velocity.x = move_toward(velocity.x, 0.0, braking * delta)
    _gravity(delta)
    if attack == &"kick":
        _kick_contact(flying_kick)
        if t + 0.00001 >= (FLYING_DURATION if flying_kick else KICK_DURATION) or (flying_kick and is_on_floor()):
            _end_link()
        return
    var cross := attack == &"combo_2"
    var start := 6.0/60.0 if cross else 4.0/60.0
    if t + 0.00001 >= start and t < (0.17 if cross else 0.15):
        _sweep(tuning.punch_center, tuning.punch_size, tuning.punch_damage + (6 if cross else 0))
    if t + 0.00001 >= 0.25:
        _end_link()

func _draw() -> void:
    if state == State.AIR_KICK or (state == State.ATTACK and attack == &"kick"):
        _draw_kick()
        return
    if state != State.ATTACK or attack not in PUNCHES:
        return
    var t := (machine.elapsed - 0.04) / 0.115
    if t < 0.0 or t >= 1.0:
        return
    # Linha afilada acompanha o punho, inclusive se o golpe errar.
    var root := Vector2(4 * facing, -25)
    var color := Color("61fffa")
    for i in 9:
        var u := float(i) / 9
        var angle := lerpf(0.36, -0.38, u * minf(1, t * 2.2))
        var p := root + Vector2(facing * cos(angle), sin(angle)) * 22.0
        draw_rect(Rect2(p.round(), Vector2(2, 1 + int(u * 2))), Color(color, (1-t)*u))

func _draw_kick() -> void:
    # A trilha nasce na ponta do pé recolhido e termina atrás da sola.
    var t := (machine.elapsed - 0.08) / 0.14
    if t < 0.0 or t >= 1.0:
        return
    var air := sprite.animation == &"air_kick"
    for i in 12:
        var u := float(i + 1) / 12.0 * minf(1.0, t * 2.1)
        var tip := Vector2(9, -9).bezier_interpolate(Vector2(15,-8), Vector2(21,-13),
            Vector2(22,-15 if air else -20), u)
        tip.x *= facing
        draw_rect(Rect2(tip.round(), Vector2(1, 1 + int(u * 1.9))), Color(1,0.33,0.56,u*(1.0-t)))

func take_damage(amount: int, source_pos := Vector2.ZERO, wear := -1) -> bool:
    if immunity > 0.0 or dash_left > 0.0 or state == State.SPECIAL_DASH:
        return false
    _board_fall = state in [State.RIDE,State.AIR_KICK]
    if not super(amount, source_pos, wear):
        return false
    var side := -facing if source_pos == Vector2.ZERO else (1 if global_position.x >= source_pos.x else -1)
    if state == State.KNOCKDOWN:
        velocity = Vector2(side * tuning.recoil, -110)
    immunity = tuning.invulnerable_time
    hurt.emit(global_position + Vector2.UP * 19, side)
    return true

func _respawn() -> void:
    last_safe = origin
    immunity = 1.1
    super()
    refill()

func refill() -> void:
    gear.stamina = 100
    gear.special = 100
    for slot in gear.durability.size():
        gear.repair(slot, 100)
