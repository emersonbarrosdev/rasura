extends CharacterBody2D
## Um Borrador por sala. Nenhum Timer, await ou instância extra por morte.
enum State { PATROL, WINDUP, STRIKE, HURT, DEAD, RESPAWN_WAIT }

signal impact(contact: Vector2, direction: int, lethal: bool)
signal died(contact: Vector2, direction: int)
signal respawned

@export var player: CharacterBody2D
@export_range(1, 300) var max_hp := 48
@export_range(0.0, 30.0, 0.05) var respawn_delay := 3.0
@export var sight := 128.0
@export var pursuit_speed := 66.0
@export_range(0.08, 1.0, 0.01) var windup_time := 0.29
@export_range(0.04, 0.35, 0.005) var strike_time := 0.115
@export var damage := 25
@export var knockback := 155.0

@onready var spawn_origin := global_position
@onready var sprite: AnimatedSprite2D = $Creature
@onready var hurtbox: Area2D = $Hurtbox
@onready var hitbox := $Hitbox
var hp: int
var state := State.PATROL
var remaining := 0.0
var recovery := 0.0
var facing := -1
var connected := false
var flash_left := 0.0

func _ready() -> void:
    _restore()

func _restore() -> void:
    global_position = spawn_origin
    reset_physics_interpolation()
    velocity = Vector2.ZERO
    facing = -1
    remaining = 0.0
    recovery = 0.0
    connected = false
    hp = max_hp
    hurtbox.collision_layer = 4
    _flash(0.0)
    _enter(State.PATROL, 0.0)
    show()

func _enter(next: State, duration: float) -> void:
    state = next
    remaining = duration
    sprite.flip_h = facing < 0
    match state:
        State.PATROL:
            sprite.play(&"enemy_patrol", 1.0)
        State.WINDUP:
            velocity.x = 0
            connected = false
            # A terceira pose aponta a garra para a frente.
            sprite.play(&"enemy_attack", 0.2 / windup_time)
        State.STRIKE:
            sprite.set_frame_and_progress(2, 0)
            sprite.speed_scale = 1.0
        State.HURT, State.DEAD:
            sprite.stop()
            sprite.play(&"enemy_hurt_ko", 1.0 if next == State.DEAD else 0.45)
        State.RESPAWN_WAIT:
            sprite.stop()
            hide()
    queue_redraw()

func is_targetable() -> bool:
    return state not in [State.DEAD, State.RESPAWN_WAIT]

func board_reaction(_direction: int) -> StringName:
    return &"contact"

func _flash(seconds: float) -> void:
    flash_left = seconds
    sprite.material.set_shader_parameter(&"flash_amount", 1.0 if seconds > 0 else 0.0)

func take_hit(amount: int, direction: int, knock := false) -> void:
    if not is_targetable() or amount <= 0:
        return
    hp = maxi(0, hp - amount)
    facing = -direction
    _flash(0.016)
    if hp == 0:
        velocity = Vector2.ZERO
        hurtbox.collision_layer = 0
        _enter(State.DEAD, respawn_delay)
        died.emit(global_position + Vector2.UP * 20, direction)
    else:
        # Os elos intermediários do especial mantêm o alvo ao alcance.
        var linked: bool = (player.state in [player.State.THROW, player.State.COMBO] or player.attack == &"combo_2") and not knock
        var push := 30.0 if linked else knockback * (1.5 if knock else 1.0)
        velocity.x = direction * push
        _enter(State.HURT, 0.21)
    impact.emit(global_position + Vector2(-direction * 8, -21), direction, hp == 0)

func _patrol(delta: float) -> void:
    var gap := player.global_position - global_position
    var distance := absf(gap.x)
    var speed := 23.0
    if recovery > 0.0:
        # Um recuo curto e depois uma janela para o contra-ataque.
        velocity.x = -facing * 107.0 if recovery > 0.29 else 0.0
        return
    if distance <= sight and absf(gap.y) < 58 and player.gear.hp > 0:
        if distance > 0.5:
            facing = int(signf(gap.x))
        if distance < 19:
            velocity.x = -facing * 80.0
            if not is_on_wall():
                return
        if distance < 33.0 and absf(gap.y) < 25.0:
            _enter(State.WINDUP, windup_time)
            return
        speed = pursuit_speed
    else:
        if absf(global_position.x - spawn_origin.x) >= 34:
            facing = 1 if global_position.x < spawn_origin.x else -1
    sprite.flip_h = facing < 0
    sprite.speed_scale = 1.2 if speed == pursuit_speed else 0.65
    velocity.x = move_toward(velocity.x, facing * speed, 850.0 * delta)

func _physics_process(delta: float) -> void:
    remaining = maxf(0.0, remaining - delta)
    recovery = maxf(0.0, recovery - delta)
    if flash_left > 0.0:
        _flash(maxf(0.0, flash_left - delta))
    if not is_targetable():
        # A dissipação está incluída no cooldown, mesmo com atrasos curtos.
        if remaining <= 0.00001:
            _restore()
            respawned.emit()
        elif state == State.DEAD and respawn_delay - remaining >= 0.26:
            _enter(State.RESPAWN_WAIT, remaining)
        return

    match state:
        State.PATROL:
            _patrol(delta)
        State.WINDUP:
            if remaining <= 0:
                _enter(State.STRIKE, strike_time)
        State.STRIKE:
            velocity.x = facing * 68.0
            if not connected:
                for area in hitbox.contacts(Vector2(facing * 19, -19), Vector2(31, 24)):
                    if area.get_parent() == player:
                        connected = true
                        player.take_damage(damage, global_position)
                        break
            if remaining <= 0:
                recovery = 0.49
                _enter(State.PATROL, 0.0)
        State.HURT:
            velocity.x = move_toward(velocity.x, 0.0, 810.0 * delta)
            if remaining <= 0:
                recovery = 0.0
                _enter(State.PATROL, 0.0)
    velocity.y = minf(velocity.y + 1500.0 * delta, 480)
    move_and_slide()
    queue_redraw()

func _draw() -> void:
    if state == State.WINDUP:
        var t := 1.0 - remaining / windup_time
        draw_rect(Rect2(0 if facing > 0 else -34, -2, 34, 2), Color("ff315961"))
        draw_rect(Rect2(0 if facing > 0 else -34*t, -2, 34*t, 1), Color("ffae76"))
    elif state == State.STRIKE:
        var t := remaining / strike_time
        draw_arc(Vector2(0, -20), 30, -0.65 if facing > 0 else PI-0.65,
            0.65 if facing > 0 else PI+0.65, 9, Color(Color("ff7946"), t), 2)
