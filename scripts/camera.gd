extends Camera2D
## A altura da lente toma o piso de saída como referência, inclusive no vão.
@export var target: CharacterBody2D
# Com a inversão mais curta, limite o avanço antes da frenagem.
@export_range(0.0, 60.0) var lead := 18.0
@export_range(0.6, 0.86, 0.01) var floor_ratio := 0.80
var start_floor := 0.0
var ahead := 0.0
var previous_speed := 0.0

func _ready() -> void:
    start_floor = target.global_position.y
    global_position.x = target.global_position.x
    get_viewport().size_changed.connect(_frame_floor)
    _frame_floor()

func _frame_floor() -> void:
    # Converta a altura da tela para o mundo sem aplicar escala à personagem.
    var height := get_viewport_rect().size.y / zoom.y
    global_position.y = roundf(start_floor - (floor_ratio - 0.5) * height)
    reset_smoothing()

func _physics_process(delta: float) -> void:
    # Limite o avanço pelo deslocamento real. Ao frear ou virar, o filtro
    # interno da Camera2D suaviza o retorno sem arrastar o olhar anterior.
    var speed := target.get_position_delta().x / delta
    var magnitude := absf(speed)
    var distance := minf(1.0, magnitude / 168.0) * lead
    var deceleration := (previous_speed - magnitude) / delta
    if deceleration > 0.0:
        # Durante a freada, mire no máximo até o ponto de parada estimado.
        # O corpo freia antes de cada movimento. Desconte meio passo da integral.
        var stop := 0.5 * magnitude * (magnitude / deceleration - delta)
        distance = minf(distance, maxf(stop, 0.0))
    previous_speed = magnitude
    var destination := signf(speed) * distance
    ahead = lerpf(ahead, destination, 1.0 - exp(-6.0 * delta))
    ahead = clampf(ahead, minf(0.0, destination), maxf(0.0, destination))
    global_position.x = target.global_position.x + ahead
