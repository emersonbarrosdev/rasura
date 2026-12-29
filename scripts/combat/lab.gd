extends Node2D
## Estrutura modular do galpão. As chapas desenhadas seguem os retângulos sólidos.
func _ready() -> void:
    if get_tree().current_scene == self:
        get_window().title = "Rasura · Treino de combate"

func _draw() -> void:
    draw_rect(Rect2(-40,-160,1580,700),Color("10111f"))
    for x in range(0,1500,108):
        var lamp := Color("ff397c") if x%324==0 else Color("16cfd9")
        draw_rect(Rect2(x+6,22,96,167),Color("23223a"))
        draw_rect(Rect2(x+9,25,90,160),Color("131b30"))
        for y in range(30,185,18):
            draw_rect(Rect2(x+10,y,88,2),Color("242b41"))
        draw_line(Vector2(x+7,49),Vector2(x+99,139),Color("242b41"),5)
        draw_rect(Rect2(x-3,-50,9,300),Color("383448"))
        draw_rect(Rect2(x-2,-50,6,300),Color("222139"))
        for j in 7:
            draw_rect(Rect2(x,8+j*36,2,2),Color("70718c"))
        draw_rect(Rect2(x+16,31,76,7),Color("100f24"))
        draw_rect(Rect2(x+18,34,72,2),lamp)
        draw_colored_polygon(PackedVector2Array([Vector2(x+18,36),Vector2(x+90,36),
            Vector2(x+129,210),Vector2(x-21,210)]),Color(lamp,0.038))
        for j in 6:
            draw_rect(Rect2(x+16+j*13,211,7,2),Color(lamp,0.25))
    draw_rect(Rect2(0,191,1500,4),Color("34364a"))
    for child in $Structure.get_children() + $Deck.get_children():
        var size: Vector2 = child.shape.size
        var p: Vector2 = child.position-size*0.5
        draw_rect(Rect2(p,size),Color("191a2a"))
        draw_rect(Rect2(p,Vector2(size.x,2)),Color("fff1ce"))
        draw_rect(Rect2(p+Vector2(0,2),Vector2(size.x,3)),Color("bf5153"))
        for x in range(0,int(size.x)-8,16):
            draw_rect(Rect2(p+Vector2(x,6),Vector2(14,3)),Color("37364e"))
            if size.y > 18:
                draw_rect(Rect2(p+Vector2(x+4,13),Vector2(2,2)),Color("7d6173"))
        if size.y > 30:
            for x in range(0,int(size.x)-40,48):
                draw_rect(Rect2(p+Vector2(x,18),Vector2(46,66)),Color("111321"))
                draw_rect(Rect2(p+Vector2(x+3,19),Vector2(42,3)),Color("303449"))
                draw_line(p+Vector2(x+5,24),p+Vector2(x+42,80),Color("25253b"),5)
    for x in [857,1146]:
        for i in 3:
            draw_line(Vector2(x+i*9,238),Vector2(x+5+i*9,232),Color("ffd05d"),3)
