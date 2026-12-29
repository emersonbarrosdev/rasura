extends CharacterBody2D

const InputService := preload("res://scripts/core/input_router.gd")
@onready var inputs: InputService = get_node("/root/InputRouter")
## O corpo conserva escala unitária. O pivô do Visual fica nos pés.
@export_group("Movimento")
@export_range(1, 240) var walk_speed := 144.0
@export_range(1, 360) var run_speed := 185.0
@export_range(100, 6000) var acceleration := 2700.0
@export_range(100, 6000) var braking := 2700.0
@export_range(100, 8000) var turn_acceleration := 3600.0
@export_range(100, 6000) var air_acceleration := 1850.0
@export_range(100, 6000) var air_braking := 1550.0
## Opcional. X = diferença para a velocidade desejada, Y = resposta (ambos de 0 a 1).
@export var response_curve: Curve

@export_group("Salto")
@export var jump_speed := 395.0
## Um impulso extra por voo. Desmarque para testar o salto simples.
@export var double_jump_enabled := true
@export_range(1, 600) var air_jump_speed := 363.4
@export var gravity_up := 1280.0
@export var gravity_down := 1950.0
@export var terminal_speed := 550.0
@export_range(0.1, 1.0, 0.01) var jump_cut := 0.59
@export_range(0, 0.25, 0.005) var coyote_time := 0.12
@export_range(0, 0.25, 0.005) var jump_buffer := 0.13

@export_group("Dash")
@export var dash_speed := 390.0
@export_range(0.04, 0.30, 0.001) var dash_duration := 0.14
@export_range(0, 1, 0.01) var dash_cooldown := 0.30
@export_range(0.05, 0.2, 0.005) var dash_brake_time := 0.11
@export_range(0.0, 0.15, 0.005) var dash_buffer := 0.09

@onready var visual := $Visual
@onready var trail := $GhostTrail

var facing := 1
var dash_direction := 1
var coyote_left := 0.0
var buffer_left := 0.0
var dash_left := 0.0
var dash_buffer_left := 0.0
var cooldown_left := 0.0
var releasing_dash := false
var last_support := Vector2.ZERO
var air_dash_used := false
var air_jumps_left := 0
var jumping := false
var jump_impulse := 0.0
var floor_probe := PhysicsRayQueryParameters2D.new()

func _ready() -> void:
    visual.fall_gravity = gravity_down
    visual.walk_base_speed = walk_speed
    visual.run_base_speed = run_speed
    floor_probe.exclude = [get_rid()]
    floor_probe.collision_mask = collision_mask

func _physics_process(delta: float) -> void:
    var grounded := is_on_floor()
    var axis := inputs.axis(&"move_left", &"move_right")
    # A velocidade desejada não determina a pose. O sprint exige comando explícito.
    var sprint := inputs.held(&"run") and not is_zero_approx(axis)
    var target := axis * (run_speed if sprint else walk_speed)
    var pressed := inputs.pressed(&"jump")
    if grounded:
        _on_support()
    buffer_left = maxf(buffer_left, inputs.take_jump_window(self, jump_buffer))

    # Guarde apenas um novo toque perto do fim da recarga, sem repetir ao segurar.
    if inputs.pressed(&"dash") and not air_dash_used:
        dash_buffer_left = maxf(delta, dash_buffer)
    # A silhueta vira imediatamente. Só o impulso iniciado conserva a direção.
    if not is_zero_approx(axis):
        facing = 1 if axis > 0.0 else -1
    if dash_left > 0.0:
        # Capture a pose já deformada do passo anterior, antes de mover o corpo.
        trail.sample(visual.sprite, absf(get_position_delta().x))
    else:
        _accelerate(target, grounded, delta)
        _vertical_motion(delta, grounded, pressed or buffer_left > 0.0)

    var dashing := dash_left > 0.0
    var normal_snap := floor_snap_length
    if dashing:
        # Sem aderência ao canto da borda durante o impulso horizontal.
        floor_snap_length = 0.0
        velocity.x = dash_direction * dash_speed * minf(1.0, dash_left / delta)
        velocity.y = 1.0 if grounded else 0.0

    var impact := velocity.y
    if impact < 0.0:
        _correct_corner(delta)
    move_and_slide()
    if dashing:
        floor_snap_length = normal_snap
        dash_left = maxf(0.0, dash_left - delta)
        if is_on_wall():
            dash_left = 0.0
        releasing_dash = dash_left <= 0.0 and not is_on_wall()
    cooldown_left = maxf(0.0, cooldown_left - delta)
    dash_buffer_left = maxf(0.0, dash_buffer_left - delta)

    # A velocidade real já inclui a resposta da parede e da rampa.
    var motion := Vector2(get_real_velocity().x, velocity.y)
    if not grounded and is_on_floor():
        # Tocar o solo renova o dash aéreo. Cruzar o vão com dash de chão mantém a recarga.
        if air_dash_used:
            cooldown_left = 0.0
        _on_support()
        jumping = false
        # Um contato raso ao sair do dash não é um pouso de salto.
        if not dashing and impact > 90.0:
            visual.land(impact, absf(motion.x) > 20.0)
    elif not grounded:
        coyote_left = maxf(0.0, coyote_left - delta)
    # O passo de contato também conta para a janela do próximo salto.
    buffer_left = maxf(0.0, buffer_left - delta)
    if is_on_ceiling():
        jumping = false

    # Uma leitura após a colisão. O relógio dos clipes fica com o Godot.
    if not is_on_floor() and not dashing and motion.y >= 0.0:
        visual.floor_y = _floor_below()
    visual.sync_motion(motion, facing, is_on_floor(), dashing,
        absf(target) if sprint else 0.0, not is_zero_approx(axis))

# A sala de combate pode testar folga lateral antes do movimento de subida.
func _correct_corner(_delta: float) -> void:
    pass

func _floor_below() -> float:
    # O piso da recuperação pode diferir do último apoio. O raio informa
    # só o tempo da animação, sem interferir no movimento ou no coyote time.
    floor_probe.from = global_position + Vector2.UP
    floor_probe.to = global_position + Vector2.DOWN * 512.0
    var hit := get_world_2d().direct_space_state.intersect_ray(floor_probe)
    return hit.position.y if not hit.is_empty() else last_support.y

func _on_support() -> void:
    last_support = global_position
    coyote_left = coyote_time
    air_jumps_left = 1 if double_jump_enabled else 0
    air_dash_used = false

func _accelerate(target: float, grounded: bool, delta: float) -> void:
    var reversing := target * velocity.x < 0.0
    if releasing_dash:
        # Dissipe o impulso em direção ao comando atual. Ao inverter, freie primeiro.
        var exit_speed := 0.0 if reversing else target
        if absf(velocity.x) > absf(exit_speed):
            # Menos força no final da frenagem, sem puxar de volta se o alvo mudar.
            var span := maxf(1.0, dash_speed - absf(exit_speed))
            var remaining := absf(velocity.x - exit_speed) / span
            var ease := lerpf(0.43, 1.07, smoothstep(0.0, 0.55, remaining))
            velocity.x = move_toward(velocity.x, exit_speed, span * ease * delta / dash_brake_time)
            releasing_dash = not is_equal_approx(velocity.x, exit_speed)
            return
        releasing_dash = false

    var rate := acceleration if grounded else air_acceleration
    if is_zero_approx(target):
        rate = braking if grounded else air_braking
    elif grounded and reversing:
        # Troque o apoio rapidamente, reduzindo a força ao cruzar o zero.
        var momentum := smoothstep(0.0, walk_speed * 0.5, absf(velocity.x))
        rate = lerpf(acceleration * 0.85, turn_acceleration, momentum)

    # Arranque firme e aproximação suave. O piso de força evita deriva no final.
    var gap := clampf(absf(target - velocity.x) / walk_speed, 0.0, 1.0)
    var response := smoothstep(0.0, 1.0, gap)
    if response_curve and response_curve.point_count >= 2:
        response = clampf(response_curve.sample_baked(gap), 0.0, 1.0)
    velocity.x = move_toward(velocity.x, target, rate * lerpf(0.34, 1.0, response) * delta)

func _vertical_motion(delta: float, grounded: bool, wants_jump: bool) -> void:
    # A borda ainda vale como chão. Cada comando consome um único impulso.
    var from_floor := grounded or coyote_left > 0.000001
    if wants_jump and (from_floor or (double_jump_enabled and air_jumps_left > 0)):
        _jump(not from_floor)
    elif dash_buffer_left > 0.0 and cooldown_left <= 0.000001 and not air_dash_used:
        _begin_dash(grounded)
    elif not grounded:
        var gravity := gravity_up if velocity.y < 0.0 else gravity_down
        velocity.y = minf(velocity.y + gravity * delta, terminal_speed)

    if jumping and not inputs.held(&"jump"):
        var cut_speed := -jump_impulse * jump_cut
        if velocity.y < cut_speed:
            velocity.y = cut_speed
            visual.shorten_rise(-velocity.y, gravity_up)
        jumping = false

func _jump(in_air: bool) -> void:
    buffer_left = 0.0
    coyote_left = 0.0
    if in_air:
        air_jumps_left -= 1
    jumping = true
    jump_impulse = air_jump_speed if in_air else jump_speed
    velocity.y = -jump_impulse
    visual.take_off(last_support, in_air, jump_impulse, gravity_up)

func _begin_dash(grounded: bool) -> void:
    jumping = false
    releasing_dash = false
    dash_buffer_left = 0.0
    dash_direction = facing
    dash_left = dash_duration
    cooldown_left = dash_duration + dash_cooldown
    coyote_left = 0.0
    air_dash_used = not grounded
    visual.start_dash(facing, dash_duration)
    trail.begin(visual.sprite, dash_duration * dash_speed)
