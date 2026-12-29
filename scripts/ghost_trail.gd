extends Node2D
## As cópias ficam no mundo, livres do movimento seguinte da personagem.
const LIMIT := 8
const CYAN := Color("00f0ff")
const PINK := Color("ff007f")
@export_range(1.0, 32.0, 0.5) var spacing := 13.0
@export_range(0.05, 0.5, 0.01) var lifetime := 0.28
@export_range(0.1, 1.0, 0.01) var opacity := 0.87
var distance := 0.0
var step := 13.0
var next := 0
var copies: Array[Sprite2D] = []
var fades: Array[Tween] = []

func _ready() -> void:
    top_level = true
    global_transform = Transform2D.IDENTITY
    for i in LIMIT:
        var copy := Sprite2D.new()
        copy.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
        copy.use_parent_material = true
        copy.hide()
        add_child(copy)
        copies.append(copy)
        fades.append(null)

func begin(source: AnimatedSprite2D, length: float = INF) -> void:
    # Dashes curtos também deixam mais de uma amostra, sem criar novos nós.
    # Distribua até oito silhuetas pela distância, com pelo menos três no dash curto.
    step = clampf(spacing, length / LIMIT, length / 3.0) if is_finite(length) else spacing
    step = maxf(1.0, step)
    distance = 0.0
    _stamp(source)

func sample(source: AnimatedSprite2D, traveled: float) -> void:
    distance += traveled
    if distance >= step:
        distance = fmod(distance, step)
        _stamp(source)

func _stamp(source: AnimatedSprite2D) -> void:
    if not source.visible or not source.sprite_frames:
        return
    var frames := source.sprite_frames
    if not frames.has_animation(source.animation) or source.frame >= frames.get_frame_count(source.animation):
        return
    var texture := frames.get_frame_texture(source.animation, source.frame)
    if texture == null:
        return
    var copy := copies[next]
    if fades[next] and fades[next].is_valid():
        fades[next].kill()
    copy.texture = texture
    # Congele a transformação uma única vez. O deslocamento é local em pixels,
    # sem multiplicar pela escala do pulso nem inverter o pivô ao espelhar.
    copy.global_transform = source.global_transform
    copy.centered = source.centered
    copy.offset = source.offset
    copy.flip_h = source.flip_h
    copy.flip_v = source.flip_v
    # O slot pode ter sido usado em outro lado da tela no dash anterior.
    copy.reset_physics_interpolation()
    copy.modulate = Color(CYAN if next % 2 == 0 else PINK, opacity)
    copy.show()
    var fade := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
    fades[next] = fade
    next = (next + 1) % LIMIT
    # A silhueta continua legível nos primeiros quadros, inclusive nos dashes curtos.
    var hold := minf(0.033, lifetime * 0.2)
    fade.tween_interval(hold)
    fade.tween_property(copy, "modulate:a", 0.0, lifetime - hold).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    fade.tween_callback(copy.hide)
