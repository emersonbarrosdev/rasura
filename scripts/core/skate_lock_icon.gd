extends Node2D
## Prancha riscada em pixels de tela. Não recebe nem consome input.
@onready var player: CharacterBody2D = $"../../Fighters/Player"
var flash := 0.0

func _ready() -> void:
    var gate: SkateGate = player.skate_gate
    gate.skate_blocked.connect(_on_blocked)
    gate.availability_changed.connect(_on_availability)
    _on_availability(gate.can_mount_skate())

func _on_availability(allowed: bool) -> void:
    visible = not allowed
    if allowed:
        flash = 0.0
    queue_redraw()

func _on_blocked(_reason: StringName) -> void:
    flash = 0.32
    AudioManager.play_sfx("hit_block", 0.0, -12.0)
    queue_redraw()

func _process(delta: float) -> void:
    if flash > 0.0:
        flash = maxf(flash - delta, 0.0)
        queue_redraw()

func _draw() -> void:
    var ink := Color("15111f")
    var board := Color("a0abc7").lerp(Color.WHITE, flash / 0.32)
    var slash := Color("ff4060").lerp(Color("ffedab"), flash / 0.32)
    draw_rect(Rect2(-10,-2,20,5),ink)
    draw_rect(Rect2(-9,-1,18,2),board)
    for side in [-1,1]:
        draw_rect(Rect2(9*side-1,-4,3,4),ink)
        draw_rect(Rect2(9*side-1,-3,2,3),board)
        draw_rect(Rect2(6*side-2,1,5,5),ink)
        draw_rect(Rect2(6*side-1,2,3,3),board)
    for i in range(-7,8):
        draw_rect(Rect2(i-2,-i-2,5,5),ink)
    for i in range(-7,8):
        draw_rect(Rect2(i-1,-i-1,3,3),slash)
