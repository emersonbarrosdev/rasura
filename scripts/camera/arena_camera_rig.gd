extends Camera2D
## A posição inicial fixa o centro da arena. O tremor usa apenas o offset.
const Player := preload("res://scripts/player/player_controller.gd")

@export var target: Player
@export_range(0.0, 80.0, 1.0) var dead_zone := 44.0
@export_range(0.0, 6.0, 0.5) var look_ahead := 3.0
@export_range(0.0, 6.0, 0.5) var max_pan := 6.0
@export_range(0.04, 0.25, 0.01) var shake_duration := 0.10

var trauma := 0.0
var _anchor: Vector2
var _lead := 0.0
var _phase := 0.0
var _amplitude := 0.0
var _impact_frame := -1

func _ready() -> void:
    _anchor = global_position

func _physics_process(delta: float) -> void:
    if is_instance_valid(target):
        var dx := target.global_position.x - _anchor.x
        var outside := signf(dx) * maxf(absf(dx) - dead_zone, 0.0)
        var speed := clampf(target.velocity.x / maxf(target.run_speed, 1.0), -1.0, 1.0)
        _lead = lerpf(_lead, speed * look_ahead, 1.0 - exp(-9.0 * delta))
        var pan := clampf(outside * 0.05 + _lead, -max_pan, max_pan)
        var center := lerpf(global_position.x, _anchor.x + pan, 1.0 - exp(-8.0 * delta))
        global_position = Vector2(center, _anchor.y)

    # O golpe pode chegar antes da câmera no mesmo passo de física.
    if trauma > 0.0 and _impact_frame != Engine.get_physics_frames():
        trauma = maxf(0.0, trauma - delta / shake_duration)
        _phase += delta * 110.0
        _apply_shake()

func add_trauma(direction: int, heavy: bool) -> void:
    if not is_instance_valid(target) or not can_process():
        return
    # Impulsos próximos se somam até o limite do perfil do jogador.
    trauma = minf(1.0, trauma + (1.0 if heavy else 0.82))
    _amplitude = target.tuning.shake_pixels * (-1.0 if direction < 0 else 1.0)
    _impact_frame = Engine.get_physics_frames()
    _phase = 0.0
    _apply_shake()

func _apply_shake() -> void:
    offset = Vector2(cos(_phase), sin(_phase) * 0.52) * _amplitude * trauma * trauma

func _notification(what: int) -> void:
    if what in [NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_PAUSED]:
        trauma = 0.0
        offset = Vector2.ZERO
        _lead = 0.0
