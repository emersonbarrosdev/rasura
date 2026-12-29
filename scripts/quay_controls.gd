extends "res://scripts/ui/touch_hud_safe_area.gd"
## A bancada, a cidade e o lodo usam o mesmo direcional fixo.
const Icons := preload("res://game/simbolos_87.gd")
const TOOLS := ["prancha", "ioio", "taco"]
@export var controls_only := false
@onready var hero := $"../../Fighters/Player"
@onready var previous_tool: int = hero.gear.mode
@onready var lock_icon := get_node_or_null("../SkateLock") as Node2D
var tool_hint := 0.0
var breath_visible: bool:
    get: return hero.state in [hero.State.SWIM, hero.State.DROWN] and hero.is_submerged()
var fingers := {}
var stick := -1
var axis := Vector2.ZERO
var skate_allowed := true
var _icon_origin := Vector2.ZERO

func _ready() -> void:
    InputRouter.attach(hero)
    InputRouter.inputs_cleared.connect(release_controls)
    hero.skate_gate.availability_changed.connect(set_skate_allowed)
    set_skate_allowed(hero.skate_gate.can_mount_skate())
    if lock_icon:
        _icon_origin = lock_icon.position
    layout_changed.connect(_layout_changed)
    super()

func set_skate_allowed(allowed: bool) -> void:
    skate_allowed = allowed
    queue_redraw()

func _layout_changed() -> void:
    release_controls()
    if lock_icon:
        lock_icon.position = _icon_origin + hud_offset

var _hp := -1
var _adrenaline := -1

func _process(delta: float) -> void:
    if _hp != hero.gear.hp or _adrenaline != hero.gear.adrenaline:
        _adrenaline = hero.gear.adrenaline
        _hp = hero.gear.hp
        queue_redraw()
    if previous_tool != hero.gear.mode:
        previous_tool = hero.gear.mode
        tool_hint = 0.85
    if tool_hint > 0.0:
        tool_hint = maxf(0, tool_hint - delta)
        queue_redraw()
    if breath_visible or _showing_breath:
        _showing_breath = breath_visible
        queue_redraw()

var _showing_breath := false

func _input(event: InputEvent) -> void:
    if not touch:
        return
    if event is InputEventScreenTouch:
        var point: Vector2 = event.position
        if not event.pressed or event.canceled:
            _release(event.index)
        elif not safe_rect.has_point(point) or event.index == stick or fingers.has(event.index):
            return
        elif point.distance_to(stick_center) <= pad_radius and stick == -1:
            stick = event.index
            _steer(point)
        else:
            for action: StringName in buttons:
                if point.distance_to(buttons[action][0]) <= button_radius:
                    fingers[event.index] = action
                    InputRouter.set_touch(action, true)
                    break
        queue_redraw()
    elif event is InputEventScreenDrag and event.index == stick:
        _steer(event.position)
        queue_redraw()

func _steer(point: Vector2) -> void:
    axis = ((point - stick_center) / pad_radius).limit_length()
    InputRouter.set_touch(&"move_left", axis.x < -0.22)
    InputRouter.set_touch(&"move_right", axis.x > 0.22)
    InputRouter.set_touch(&"down", axis.y > 0.68)
    InputRouter.set_touch(&"run", absf(axis.x) > 0.82)

func _release(index: int) -> void:
    if index == stick:
        _steer(stick_center)
        stick = -1
    if fingers.has(index):
        var action: StringName = fingers[index]
        fingers.erase(index)
        if not fingers.values().has(action):
            InputRouter.set_touch(action, false)

func _exit_tree() -> void:
    release_controls()
    InputRouter.detach(hero)

func release_controls() -> void:
    stick = -1
    axis = Vector2.ZERO
    fingers.clear()
    InputRouter.cancel_touch()
    queue_redraw()

func _draw_status() -> void:
    # Um balão com o traço de pulso. Não simula mensagens pendentes.
    draw_rect(Rect2(7, 7, 63, 16), Color("100d1dee"))
    if tool_hint > 0.0:
        Icons.pintar(self, TOOLS[previous_tool], Vector2(9, 8), 14)
    else:
        var cyan := Color("6bf3ed")
        draw_rect(Rect2(10, 10, 13, 9), cyan, false, 1)
        draw_rect(Rect2(12, 19, 2, 2), cyan)
        draw_polyline(PackedVector2Array([Vector2(12,15),Vector2(14,15),Vector2(16,12),
            Vector2(17,17), Vector2(19,14),Vector2(21,14)]), cyan, 1)
    for i in 4:
        var lit: bool = hero.gear.hp * 4 > i * hero.gear.max_hp
        var x := 27 + i * 10
        draw_rect(Rect2(x, 11, 8, 8), Color("ff456d") if lit else Color("4a2942"))
        if lit:
            draw_rect(Rect2(x, 11, 8, 1), Color("ffb495"))
            draw_rect(Rect2(x, 18, 8, 1), Color("bd2655"))
    # Quatro reservas. Cada divisão acesa sustenta um chute.
    draw_rect(Rect2(7,22,63,6),Color("100d1dee"))
    for i in 4:
        var left := 10 + 14*i
        var units := clampi(_adrenaline - 25*i, 0, 25)
        draw_rect(Rect2(left,23,13,3),Color("43243e"))
        var color := Color("ffb449") if units == 25 else Color("f05b69")
        draw_rect(Rect2(left,23,floorf(13.0*units/25.0),3),color)
    if breath_visible:
        var ratio := clampf(hero.oxygen / maxf(hero.oxygen_seconds, 0.001), 0, 1)
        draw_rect(Rect2(7, 28, 63, 7), Color("100d1dee"))
        draw_rect(Rect2(11, 30, 55, 3), Color("25404d"))
        draw_rect(Rect2(11, 30, roundf(55*ratio), 3), Color("65eee9") if ratio > 0.25 else Color("ff785c"))

func _draw() -> void:
    if not controls_only:
        draw_set_transform(hud_offset)
        _draw_status()
        draw_set_transform(Vector2.ZERO)
    if not touch:
        return
    var ink := Color("100727ca")
    var rim := Color("ffefdaa7")
    draw_circle(stick_center, pad_radius, ink)
    draw_arc(stick_center, pad_radius-1, 0, TAU, 40, rim, 1)
    for dir in [-1,1]:
        var tip := stick_center + Vector2(dir * pad_radius * 0.76,0)
        var base := tip - Vector2(dir * 6,0)
        var tint := Color("6affff") if axis.x * dir > 0.22 else Color("ffefda")
        draw_line(base + Vector2.UP*6,tip,tint,2)
        draw_line(base + Vector2.DOWN*6,tip,tint,2)
    draw_circle(stick_center + axis * (pad_radius - 11), 10, Color("ffe5cec0"))
    var touched := fingers.values()
    for action: StringName in buttons:
        var pos: Vector2 = buttons[action][0]
        var blocked := action == &"ride" and not skate_allowed
        var fill := Color("9b314eca") if touched.has(action) else ink
        draw_circle(pos, button_radius, Color("302439dc") if blocked else fill)
        draw_arc(pos, button_radius-1, 0, TAU, 32, Color("ff6584") if blocked else rim, 1)
        if action == &"jump":
            draw_polyline(PackedVector2Array([pos+Vector2(-7,3),pos+Vector2(0,-5),pos+Vector2(7,3)]), Color("ffc6ac"), 3)
        elif action == &"dash":
            for dx in [-5, 2]:
                draw_polyline(PackedVector2Array([pos+Vector2(dx,-6),pos+Vector2(dx+5,0),pos+Vector2(dx,6)]), Color("6affff"), 2)
        else:
            Icons.pintar(self, buttons[action][1], pos-Vector2(8,8), 16)
        if blocked:
            # O botão continua recebendo a tentativa para o aviso do SkateGate.
            draw_line(pos+Vector2(-10,10), pos+Vector2(10,-10), Color("190c20"), 5)
            draw_line(pos+Vector2(-10,10), pos+Vector2(10,-10), Color("ff5377"), 3)
