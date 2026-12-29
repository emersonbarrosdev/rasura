class_name RasuraJoystick
extends Control
## O Godot 4.8 já possui uma classe nativa chamada VirtualJoystick.
## A janela entrega os eventos no espaço do CanvasLayer, inclusive fora da área do stick.
signal direction_changed(direction: Vector2)
const I := preload("res://game/simbolos_87.gd")
@export_range(6.0,24.0) var max_radius := 16.0
@export_range(0.0,0.8) var deadzone := 0.2
@onready var stick_base: TextureRect = $StickBase
@onready var stick_knob: TextureRect = $StickKnob
var touch_index := -1
var direction := Vector2.ZERO
var pressed := {}

func _ready() -> void:
    stick_base.texture = _disc(48,false)
    stick_knob.texture = _disc(20,true)
    reset_stick()

func _disc(side: int, knob: bool) -> Texture2D:
    var img := Image.create(side,side,false,Image.FORMAT_RGBA8)
    var r := side*0.5
    for y in side:
        for x in side:
            var p := Vector2(x+0.5-r,y+0.5-r)
            var length := p.length()
            if length > r: continue
            var color := Color("160e19ac")
            if knob:
                color = I.OSSO if length >= r-1.3 else I.VINHO if length >= r-3 else I.ROSA
                if p.y < -3 and length < 6: color = Color("ff8592")
            elif length >= r-1: color = Color("dba6a6ac")
            elif length >= r-6 and absf(wrapf(p.angle()+PI/8,0,PI/4)-PI/8) < 0.085:
                color = I.OSSO
            img.set_pixel(x,y,color)
    return ImageTexture.create_from_image(img)

func handle_touch(event: InputEvent) -> bool:
    if not is_visible_in_tree() or not (event is InputEventScreenTouch or event is InputEventScreenDrag): return false
    var point: Vector2 = get_global_transform_with_canvas().affine_inverse()*event.position
    if event is InputEventScreenTouch:
        if event.pressed and not event.canceled:
            if touch_index >= 0 or point.distance_to(size*0.5)>size.x*0.5: return false
            touch_index = event.index
        elif event.index == touch_index:
            reset_stick()
            return true
    if event.index != touch_index: return false
    var offset := (point-size*0.5).limit_length(max_radius)
    stick_knob.position = (size*0.5+offset-stick_knob.size*0.5).round()
    var axis := Vector2.ZERO
    if offset.length() > max_radius*deadzone:
        axis = Vector2.from_angle(snappedf(offset.angle(),PI/4)).snapped(Vector2.ONE*0.0001)
    _apply(axis,offset.length()/max_radius)
    return true

func reset_stick() -> void:
    touch_index = -1
    stick_knob.position = (size-stick_knob.size)*0.5
    _apply(Vector2.ZERO,0)

func _apply(axis: Vector2, strength: float) -> void:
    # A força radial define o ritmo. As duas componentes da diagonal têm o mesmo peso.
    var x := signf(axis.x)*strength
    var y := signf(axis.y)*strength
    _action(&"move_left",-x)
    _action(&"move_right",x)
    _action(&"move_up",-y)
    _action(&"move_down",y)
    _action(&"down",y)
    _action(&"up",-y)
    _action(&"run",1.0 if absf(x)>0.8 else 0.0)
    _action(&"esquerda",-x)
    _action(&"direita",x)
    _action(&"correr",1.0 if absf(x)>0.8 else 0.0)
    _action(&"agachar",y if x==0 else 0.0)
    if axis != direction:
        direction = axis
        direction_changed.emit(axis)

func _action(action: StringName, value: float) -> void:
    if not InputMap.has_action(action): return
    if value > 0:
        if pressed.get(action,0.0) != value: Input.action_press(action,value)
        pressed[action] = value
    elif pressed.erase(action):
        Input.action_release(action)

func _exit_tree() -> void:
    reset_stick()
