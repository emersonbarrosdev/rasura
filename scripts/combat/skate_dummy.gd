extends "res://scripts/combat/training_target.gd"
## Corpo exclusivo do ensaio. A hurtbox e a colisão com o piso são independentes.
var evading := false

func board_reaction(dir: int) -> StringName:
    if evading:
        velocity.x = dir*105.0
        retreat = 0.18
        return &"dodge"
    return &"contact"

func _drop(_kind: String, _dx: int) -> void:
    # A coleta deve ser deliberada para o teste de quebra.
    pass

func _draw() -> void:
    var light := Color("ff007f") if evading else Color("00f0ff")
    var steel := Color("637392")
    var shade := Color("242c46")
    var ink := Color("0b0f1f")
    if flash > 0:
        steel = Color.WHITE
        shade = Color("fff0bd")
    var flip := -1 if home.x > global_position.x else 1
    var angle := 0.0
    if down>0:
        angle = flip*PI*0.5*clampf(minf(2.15-down,down)/0.16,0.0,1.0)
    draw_set_transform(Vector2(0,-9*absf(sin(angle))),angle)
    for side in [-1,1]:
        draw_rect(Rect2(side*5-3,-14,6,13),ink)
        draw_rect(Rect2(side*5-2,-13,4,8),steel)
        draw_rect(Rect2(side*5-4,-5,8,5),shade)
        draw_rect(Rect2(side*5-4,-2,8,1),light)
        draw_rect(Rect2(side*9-3,-24,6,12),ink)
        draw_rect(Rect2(side*9-2,-23,4,7),steel)
    draw_rect(Rect2(-8,-26,16,14),ink)
    draw_rect(Rect2(-7,-25,14,10),steel)
    draw_rect(Rect2(-6,-24,12,9),shade)
    draw_rect(Rect2(-3,-23,6,6),light)
    draw_rect(Rect2(-1,-21,2,2),ink)
    draw_rect(Rect2(-8,-38,16,12),ink)
    draw_rect(Rect2(-7,-37,14,10),steel)
    draw_rect(Rect2(-7,-34,12,5),ink)
    draw_rect(Rect2(-6,-33,9,2),light)
    draw_rect(Rect2(-6,-37,9,1),Color("c1cdec"))
    if down<=0:
        for i in 5:
            draw_rect(Rect2(-12+i*5,-45,4,2),light if hp>i*12 else shade)
        if blocks_attack():
            draw_arc(Vector2(0,-20),22,0,TAU,16,Color("00f0ff"),2)
            draw_arc(Vector2(0,-20),25,2.25,4.04,6,Color("ffffff"),2)
        if evading:
            for x in [0,5]:
                draw_polyline(PackedVector2Array([Vector2(x-4,-56),Vector2(x,-53),Vector2(x-4,-50)]),light,2)
