extends Control
## A engrenagem vive fora dos lutadores. O Master afeta música, rodas e impactos.
@export var menu_font: Font
const CREAM := Color("ffead4")
const PINK := Color("ff5274")
const CYAN := Color("69f3e8")
const DARK := Color("120e20")
const PANEL := Rect2(92, 46, 200, 124)
const CLOSE := Rect2(258, 46, 34, 32)
const SLIDER := Rect2(100, 98, 184, 32)
const SWITCH := Rect2(98, 133, 188, 34)
const GEAR := [
    ".....###.....", ".##..###..##.", ".###########.", "..#########..",
    "..###...###..", "####.....####", "####.....####", "####.....####",
    "..###...###..", "..#########..", ".###########.", ".##..###..##.", ".....###....."
]
@onready var controls := $"../Controls"
var preferences_path := "user://rasura_audio.cfg"
var opened := false
var volume := 100
var muted := false
var previous_volume := 100
var dragging := -1
var hovering := false
var gear_center: Vector2:
    get: return controls.gear_center if controls.touch else Vector2(366,17)

func _ready() -> void:
    controls.layout_changed.connect(queue_redraw)
    load_audio()
    if "--mudo" in OS.get_cmdline_user_args():
        muted = true
        _apply()

func load_audio() -> void:
    var file := ConfigFile.new()
    if file.load(preferences_path) == OK:
        var level = file.get_value("audio", "volume", 100)
        var silent = file.get_value("audio", "mute", false)
        volume = clampi(level, 0, 100) if level is int else 100
        muted = silent if silent is bool else false
        previous_volume = volume if volume > 0 else 100
    _apply()

func _save() -> void:
    var file := ConfigFile.new()
    file.set_value("audio", "volume", volume)
    file.set_value("audio", "mute", muted)
    if file.save(preferences_path) != OK:
        push_warning("Não foi possível gravar as preferências de áudio.")

func _apply() -> void:
    AudioServer.set_bus_volume_linear(0, volume / 100.0)
    AudioServer.set_bus_mute(0, muted or volume == 0)
    queue_redraw()

func _mute() -> void:
    if volume == 0:
        volume = previous_volume
        muted = false
    else:
        muted = not muted
    _apply()
    _save()

func _volume(value: int) -> void:
    volume = clampi(value, 0, 100)
    if volume > 0:
        previous_volume = volume
    muted = false
    _apply()

func _release_slider() -> void:
    if dragging >= 0:
        dragging = -1
        _save()

func _toggle() -> void:
    if not opened and get_tree().paused:
        return
    _release_slider()
    InputRouter.clear_all_inputs(false)
    opened = not opened
    if opened:
        AudioManager.set_skate_rolling(false)
    get_tree().paused = opened
    queue_redraw()

func _exit_tree() -> void:
    _release_slider()
    if opened:
        get_tree().paused = false

func _notification(what: int) -> void:
    if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
        _release_slider()

func _input(event: InputEvent) -> void:
    if TransitionRouter.is_transitioning:
        return
    if event is InputEventKey and event.pressed:
        match event.keycode:
            KEY_ESCAPE:
                if not event.echo: _toggle()
            KEY_M:
                if not event.echo: _mute()
            KEY_LEFT, KEY_RIGHT:
                if not opened: return
                _volume(volume + (5 if event.keycode == KEY_RIGHT else -5))
                _save()
            _:
                return
        get_viewport().set_input_as_handled()
        return
    # O Android pode entregar um clique sintético depois do mesmo toque.
    if event.device == InputEvent.DEVICE_ID_EMULATION:
        return
    var mouse := event is InputEventMouseButton or event is InputEventMouseMotion
    if not mouse and not (event is InputEventScreenTouch or event is InputEventScreenDrag):
        return
    var point: Vector2 = event.position
    var over_gear: bool = point.distance_to(gear_center) <= (controls.button_radius if controls.touch else 13.0)
    if event is InputEventMouseMotion and hovering != over_gear:
        hovering = over_gear
        queue_redraw()
    if not opened and (not over_gear or (event is InputEventScreenTouch and not event.pressed)):
        return
    if event is InputEventMouseButton and event.button_index != MOUSE_BUTTON_LEFT:
        return
    var finger: int = 0 if mouse else event.index + 1
    if event is InputEventMouseButton or event is InputEventScreenTouch:
        if not event.pressed:
            if dragging == finger: _release_slider()
            return
        if dragging >= 0:
            return
        if not opened or CLOSE.has_point(point) or not PANEL.has_point(point):
            _toggle()
        elif SWITCH.has_point(point):
            _mute()
        elif SLIDER.has_point(point):
            dragging = finger
    if dragging == finger:
        _volume(roundi((point.x - 112) * 100 / 160))
    get_viewport().set_input_as_handled()

func _draw() -> void:
    var center := gear_center
    var silent := muted or volume == 0
    draw_rect(Rect2(center-Vector2(11,11), Vector2(22,22)), DARK)
    draw_rect(Rect2(center-Vector2(11,11), Vector2(22,22)), CYAN if hovering else Color("554057"), false, 1)
    for y in GEAR.size():
        for x in GEAR[y].length():
            if GEAR[y][x] == "#":
                draw_rect(Rect2(center+Vector2(x-6,y-6),Vector2.ONE), CYAN if hovering else CREAM)
    if silent:
        draw_rect(Rect2(center+Vector2(6,6), Vector2(5,5)), PINK)
    if not opened:
        return
    draw_rect(Rect2(Vector2.ZERO, size), Color("080612a8"))
    draw_rect(PANEL.grow(3), Color("080615"))
    draw_rect(PANEL.grow(1), Color("866278"))
    draw_rect(PANEL, DARK)
    draw_rect(Rect2(92,46,200,2), PINK)
    draw_rect(Rect2(93,48,198,27), Color("2b1a31"))
    draw_string(menu_font,Vector2(106,68),"ÁUDIO",HORIZONTAL_ALIGNMENT_LEFT,-1,21,CREAM)
    for sign_y in [-1,1]:
        draw_line(Vector2(270,62-5*sign_y),Vector2(280,62+5*sign_y),CREAM,2)
    draw_string(menu_font,Vector2(107,96),"Volume",HORIZONTAL_ALIGNMENT_LEFT,-1,18,CREAM)
    draw_string(menu_font,Vector2(223,96),str(volume)+"%",HORIZONTAL_ALIGNMENT_RIGHT,54,18,CYAN)
    var fill := roundf(160.0 * volume / 100.0)
    draw_rect(Rect2(112,111,160,6), Color("46314d"))
    draw_rect(Rect2(112,111,fill,6), Color("625668") if silent else CYAN)
    for x in range(120,272,8):
        draw_rect(Rect2(x,111,1,6), DARK)
    draw_rect(Rect2(109+fill,107,6,14), CREAM)
    draw_rect(Rect2(105,131,174,1), Color("403146"))
    draw_string(menu_font,Vector2(107,156),"Silenciar",HORIZONTAL_ALIGNMENT_LEFT,-1,18,CREAM)
    draw_rect(Rect2(246,142,30,15), PINK if silent else Color("50415b"))
    draw_rect(Rect2(263 if silent else 248,144,11,11), CREAM)
