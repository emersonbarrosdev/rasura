extends Control
signal selected(symbol: int)
signal cancelled
@export var symbol_font: Font
const COLORS := [Color("76f4cf"),Color("ffcc75"),Color("ff7598")]
const PAPER := Color("ffe5bc")
const INK := Color("191527")
const CLOSE := Rect2(103,-86,40,40)
var puzzle
var gear
var choice := 0

func open(model, loadout, safe: Rect2) -> void:
    puzzle = model
    gear = loadout
    choice = 0
    fit_panel(safe)
    show()
    queue_redraw()

func fit_panel(safe: Rect2) -> void:
    position = safe.get_center().round()
    scale = Vector2.ONE * minf(1.0,minf(safe.size.x/296,safe.size.y/186))

func button(i: int) -> Rect2:
    return Rect2(-96+i*68,2,56,52)

func _input(event: InputEvent) -> void:
    if not visible or get_tree().paused:
        return
    var point: Vector2
    if event is InputEventScreenTouch and event.pressed and not event.canceled:
        point = event.position
    elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        if event.device == InputEvent.DEVICE_ID_EMULATION:
            return
        point = event.position
    elif event.is_pressed() and not event.is_echo() and (event is InputEventKey or event is InputEventJoypadButton):
        get_viewport().set_input_as_handled()
        if event is InputEventKey and event.keycode in [KEY_1,KEY_2,KEY_3]:
            _pick(event.keycode-KEY_1)
        elif event.is_action_pressed("ui_cancel"):
            cancelled.emit()
        elif event.is_action_pressed("ui_accept"):
            _pick(choice)
        elif event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
            choice = posmod(choice+(1 if event.is_action_pressed("ui_right") else -1),3)
        return
    else:
        return
    get_viewport().set_input_as_handled()
    var local := get_global_transform_with_canvas().affine_inverse() * point
    if CLOSE.has_point(local):
        cancelled.emit()
        return
    for i in 3:
        if button(i).has_point(local):
            _pick(i)
            return

func _pick(i: int) -> void:
    choice = i
    selected.emit(i)

func _label(text: String, y: int, color: Color, height: int) -> void:
    draw_string(symbol_font,Vector2(-132,y),text,HORIZONTAL_ALIGNMENT_CENTER,264,height,color)

func _symbol(id: int, p: Vector2, radius: float, color: Color) -> void:
    match id:
        0:
            draw_circle(p,radius,color,false,2)
            draw_circle(p,2,color)
        1:
            var top := p + Vector2.UP*radius
            draw_polyline(PackedVector2Array([top,p+Vector2.ONE*radius,p+Vector2(-radius,radius),top]),color,2)
        2:
            draw_line(p+Vector2.LEFT*radius,p+Vector2.RIGHT*radius,color,3)
            draw_line(p+Vector2.UP*radius,p+Vector2.DOWN*radius,color,3)

func _draw() -> void:
    if not visible or puzzle == null:
        return
    draw_rect(Rect2(-512,-300,1024,600),Color("090718bb"))
    draw_rect(Rect2(-144,-87,288,174),INK)
    draw_rect(Rect2(-141,-84,282,168),Color("a56b52"),false,1)
    _label("SELO DE RETORNO",-59,PAPER,20)
    for side in [-1,1]:
        draw_line(CLOSE.get_center()+Vector2(-5,side*5),CLOSE.get_center()+Vector2(5,-side*5),PAPER,2)
    var width: int = puzzle.sequence.size()
    for i in width:
        var x := (i-(width-1)*0.5)*31
        var color := COLORS[0] if i < puzzle.progress else PAPER
        _symbol(puzzle.sequence[i],Vector2(x,-35),7,color)
        if i == puzzle.progress:
            draw_rect(Rect2(x-6,-21,12,2),COLORS[0])
    for i in 3:
        var rect := button(i)
        draw_rect(rect,Color("31233b"))
        draw_rect(rect,COLORS[i] if i==choice else Color("695166"),false,1)
        var center := rect.get_center()
        _symbol(i,center+Vector2.UP*6,10,COLORS[i])
        draw_string(symbol_font,center+Vector2(-3,22),str(i+1),HORIZONTAL_ALIGNMENT_LEFT,-1,14,PAPER)
    var waiting: bool = puzzle.wait_left > 0
    var note := "Tente de novo" if waiting else "Repita a sequência"
    if waiting and puzzle.remaining == puzzle.max_attempts:
        note = "Selo rearmado"
    _label("%s   •   %d/%d   •   %d HP" % [note,puzzle.remaining,puzzle.max_attempts,gear.hp],
        74,COLORS[2] if waiting else PAPER,14)
    if waiting:
        draw_rect(Rect2(-96,57,192*puzzle.wait_left/puzzle.delay,2),COLORS[2])
