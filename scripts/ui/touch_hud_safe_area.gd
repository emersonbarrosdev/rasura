extends Control
## Todas as coordenadas abaixo pertencem ao canvas 384 × 216. O mesmo círculo
## serve ao desenho e ao toque, inclusive depois de girar a tela.
signal layout_changed
const PADDING := 6.0
var touch := OS.has_feature("mobile") or DisplayServer.is_touchscreen_available() or "--toque" in OS.get_cmdline_user_args():
    set(value):
        if touch == value:
            return
        touch = value
        if is_node_ready():
            _resize_hud()

var safe_rect := Rect2()
var gear_center := Vector2(357,27)
var button_radius := 21.0
var pad_radius := 34.0
var hud_offset := Vector2.ZERO
var stick_center := Vector2.ZERO
var buttons := {
    &"jump": [Vector2.ZERO, "up"],
    &"dash": [Vector2.ZERO, "dash"],
    &"punch": [Vector2.ZERO, "punho"],
    &"special": [Vector2.ZERO, "estrela"],
    &"cycle": [Vector2.ZERO, "elo"],
    &"ride": [Vector2.ZERO, "prancha"]
}

func _ready() -> void:
    get_viewport().size_changed.connect(_resize_hud)
    _resize_hud()

func _resize_hud() -> void:
    var bounds := Rect2(Vector2.ZERO, size)
    if touch and DisplayServer.get_name() != "headless":
        var safe := DisplayServer.get_display_safe_area()
        if safe.has_area():
            # No Android o Control pode informar identidade. Só o Viewport
            # inclui a ampliação e as barras laterais do stretch/aspect = keep.
            safe.position += DisplayServer.screen_get_position(get_window().current_screen)
            bounds = logical_safe_area(Rect2(safe), _hud_to_screen())
    fit_controls(bounds)

func _hud_to_screen() -> Transform2D:
    return get_viewport().get_screen_transform() * get_global_transform_with_canvas()

func logical_safe_area(physical: Rect2, to_screen: Transform2D) -> Rect2:
    var canvas := Rect2(Vector2.ZERO, size)
    if not physical.has_area() or is_zero_approx(to_screen.determinant()):
        return canvas
    var result := canvas.intersection(to_screen.affine_inverse() * physical)
    return result if result.has_area() else canvas

func fit_controls(bounds: Rect2) -> void:
    safe_rect = bounds
    hud_offset = bounds.position.ceil()
    var factor := minf(1.0, minf(bounds.size.x / 320.0, bounds.size.y / 196.0))
    button_radius = 21.0 * factor
    pad_radius = 34.0 * factor
    var edge := (bounds.end - Vector2.ONE * (PADDING + button_radius)).floor()
    var gap := 46.0 * factor
    gear_center = Vector2(edge.x, ceilf(bounds.position.y + button_radius + PADDING))
    stick_center = (bounds.position + Vector2(pad_radius + PADDING, bounds.size.y - pad_radius - PADDING)).round()
    buttons[&"jump"][0] = edge
    buttons[&"dash"][0] = edge - Vector2(gap,0)
    buttons[&"punch"][0] = edge - Vector2(gap*2,0)
    buttons[&"special"][0] = edge - Vector2(0,gap)
    buttons[&"cycle"][0] = gear_center - Vector2(gap,0)
    buttons[&"ride"][0] = gear_center - Vector2(gap*2,0)
    layout_changed.emit()
    queue_redraw()
