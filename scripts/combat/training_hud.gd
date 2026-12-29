extends Control
## Quatro medidores compactos. O oxigênio aparece só na piscina.
const ICONS := [preload("res://art/icons/life.png"), preload("res://art/icons/stamina.png"),
    preload("res://art/icons/special.png"), preload("res://art/icons/repair.png")]
const TOOLS := [preload("res://art/icons/skate.png"),preload("res://art/icons/yoyo.png"),preload("res://art/icons/bat.png")]
const OXYGEN := preload("res://art/icons/oxygen.png")
const JACKET := preload("res://art/icons/red_jacket.png")
const COLORS := ["ff3759","ffe600","ff007f","00f0ff"]
@onready var actor := $"../../Player"

func _process(_delta: float) -> void:
    queue_redraw()

func _meter(p: Vector2,icon: Texture2D,fraction: float,color: Color) -> void:
    draw_texture(icon,p)
    draw_rect(Rect2(p+Vector2(13,4),Vector2(37,4)),Color("334054"))
    var bar := roundf(37*fraction)
    draw_rect(Rect2(p+Vector2(13,4),Vector2(bar,4)),color)
    draw_rect(Rect2(p+Vector2(13,4),Vector2(bar,1)),color.lightened(0.36))

func _draw() -> void:
    var gear = actor.gear
    var values := [float(gear.hp)/gear.max_hp,gear.stamina/100.0,gear.special/100.0,gear.durability[gear.mode]/100.0]
    draw_rect(Rect2(6,6,130,28),Color("0d0d1bf2"))
    draw_rect(Rect2(6,6,1,28),Color("ff007f"))
    for i in 4:
        _meter(Vector2(10+54*(i%2),8+12*floori(i/2.0)),ICONS[i],values[i],Color(COLORS[i]))
    draw_texture(TOOLS[gear.mode],Vector2(120,14))
    if gear.durability[gear.mode] == 0:
        draw_line(Vector2(120,26),Vector2(132,14),Color("ff2244"),2)
    if actor.has_red_jacket:
        draw_texture(JACKET,Vector2(139,8))
        draw_rect(Rect2(140,22,10,2),Color("ff2244") if actor.jacket_overdrive_charges>0 else Color("41435a"))
    if is_instance_valid(actor.water):
        _meter(Vector2(10,35),OXYGEN,actor.oxygen/actor.oxygen_seconds,Color("82fff5"))
