extends Control
## Apenas HP, estamina, especial e durabilidade. Dígitos de 3 × 5 sem fonte externa.
const JACKET := preload("res://art/icons/red_jacket.png")
const ICONS := [preload("res://art/icons/life.png"),preload("res://art/icons/stamina.png"),
    preload("res://art/icons/special.png"),preload("res://art/icons/repair.png")]
const COLORS := ["ff3264","ffe600","ff007f","00f0ff"]
const GLYPHS := ["75557","26227","71747","71717","55711","74717","74757","71111","75757","75717"]
@onready var player := $"../../Player"

func _process(_delta: float) -> void:
    queue_redraw()

func _number(p: Vector2, value: int, color: Color) -> void:
    var digits := str(value)
    p.x += (3-digits.length())*4
    for digit in digits:
        for y in 5:
            var bits := int(GLYPHS[int(digit)][y])
            for x in 3:
                if bits & (4>>x):
                    draw_rect(Rect2(p+Vector2(x,y),Vector2.ONE),color)
        p.x+=4

func _draw() -> void:
    var gear = player.gear
    var values := [gear.hp, int(gear.stamina), int(gear.special), gear.durability[0]]
    for i in 4:
        var p := Vector2(57+i*69,11)
        var broken: bool = i==3 and values[i]==0
        var light := Color("ff2244") if broken else Color(COLORS[i])
        draw_rect(Rect2(p-Vector2(2,2),Vector2(65,16)),Color("171b2e"))
        draw_texture(ICONS[i],p,Color("ff5366") if broken else Color.WHITE)
        draw_rect(Rect2(p+Vector2(14,5),Vector2(31,3)),Color("41435a"))
        draw_rect(Rect2(p+Vector2(14,5),Vector2(roundf(31.0*values[i]/(gear.max_hp if i==0 else 100.0)),3)),light)
        _number(p+Vector2(49,4),values[i],light if broken else Color("f8f6ff"))
        if broken:
            draw_line(p+Vector2(1,11),p+Vector2(11,1),Color("ff3251"),2)
            if player.blocked>0:
                draw_rect(Rect2(p-Vector2(2,2),Vector2(65,16)),light,false,1)
    if player.has_red_jacket:
        draw_texture(JACKET,Vector2(37,10))
        draw_rect(Rect2(38,23,10,2),Color("ff2244") if player.jacket_overdrive_charges>0 else Color("41435a"))
