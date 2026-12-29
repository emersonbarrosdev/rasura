class_name DynamicCamera
extends Camera2D
## A câmera compartilha o SubViewport do Herói. A HUD fica fora do zoom.
@export var normal_zoom := Vector2(0.76,0.76)
@export var boss_arena_zoom := Vector2(0.646,0.646)
@export_range(0.5,10.0) var zoom_speed := 2.5
@export_range(0.0,0.3) var look_ahead := 0.165
## Fração da altura útil reservada para as vigas e a água sob o piso principal.
@export_range(0.15,0.20,0.005) var bottom_margin := 0.185
@export_range(0.15,0.20,0.005) var touch_bottom_margin := 0.20
const ARENA := Vector2(662,339)
var _locked_to_arena := false
var _arena_center := Vector2.ZERO
var _entry_zoom := Vector2.ONE
var _progress := 0.0
var _framing := Vector2.ZERO
var _shake := Vector2.ZERO

func _ready() -> void:
    process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
    exit_boss_arena()

func exit_boss_arena() -> void:
    _locked_to_arena = false
    zoom = normal_zoom
    position_smoothing_speed = 7.0
    position_smoothing_enabled = true
    drag_horizontal_enabled = true
    drag_vertical_enabled = false
    drag_left_margin = 0.04
    drag_right_margin = 0.02

func set_shake(displacement: Vector2) -> void:
    _shake = displacement
    offset = _framing + _shake

func use_training_view() -> void:
    # Os treinos de Bigorna e Quebra-Mar já fornecem o centro completo.
    position_smoothing_enabled = false
    limit_enabled = false
    _framing = Vector2.ZERO
    offset = _shake

func _frame_floor(ground: float, view_height: float, mobile: bool) -> void:
    var margin := touch_bottom_margin if mobile else bottom_margin
    _framing.y = (margin - 0.5) * view_height
    # A Camera2D aplica o offset depois dos limites. Compensar só o
    # enquadramento aqui deixa o tremor livre sem mudar a referência do chão.
    var bottom := ground + margin * view_height
    limit_bottom = ceili(bottom - _framing.y)
    limit_enabled = true
    offset = _framing + _shake

func follow_player(hero: CharacterBody2D, front: float, size: Vector2, mobile: bool, snap := false) -> void:
    if _locked_to_arena: return
    var view := size/normal_zoom
    var half_width := view.x*0.5
    var ahead := clampf(front+view.x*look_ahead,half_width,2570.0)
    var ground := lerpf(132.0,118.0,smoothstep(580.0,1080.0,front))
    _frame_floor(ground,view.y,mobile)
    # Saltos no piso comum não sacodem o quadro. Abra espaço acima da rota alta.
    var headroom := 84.0 + clampf(-hero.velocity.y*0.085,0.0,23.0)
    var top_limit := hero.position.y + view.y*0.5 - headroom
    var target := Vector2(ahead,minf(ground,top_limit - _framing.y))
    if snap:
        exit_boss_arena()
        drag_horizontal_enabled = false
        global_position = target
        reset_smoothing()
        force_update_scroll()
        drag_horizontal_enabled = true
    else:
        global_position = target

func enter_boss_arena(arena_center_pos: Vector2, instant := false) -> void:
    _arena_center = arena_center_pos
    _locked_to_arena = true
    _entry_zoom = normal_zoom
    _progress = 1.0 if instant else 0.0
    # A sala fica em outro trecho do mapa. Nunca atravessar o vazio com a câmera.
    drag_horizontal_enabled = false
    position_smoothing_enabled = false

func frame_arena(size: Vector2, mobile: bool, delta: float) -> Vector2:
    _progress = minf(1.0,_progress + zoom_speed*delta)
    var fit := minf(size.x/ARENA.x,size.y/ARENA.y)
    var target := boss_arena_zoom.min(Vector2.ONE*fit)
    zoom = _entry_zoom.lerp(target,smoothstep(0.0,1.0,_progress))
    _frame_floor(_arena_center.y,size.y/zoom.y,mobile)
    global_position = _arena_center
    force_update_scroll()
    return _framing
