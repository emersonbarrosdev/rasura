extends Node2D
## O contorno e as partículas acompanham a abertura. O sensor permanece fixo.
const TEAL := Color("72fff4")
const ROSE := Color("ff4177")
const INK := Color("0c0822")
var clock := 0.0

func _process(delta: float) -> void:
    if not is_visible_in_tree():
        return
    clock += delta
    queue_redraw()

func _draw() -> void:
    var pulse := sin(clock * 3.2)
    for row in 46:
        var t := row/45.0
        var bend := roundf(sin(8*t+0.3)*2.4 + sin(20*t)*1.3)
        var spread := 1.0 + floorf((6.6 + pulse * 0.7) * sin(PI*t))
        var left := Vector2(bend-spread,-row-1)
        var right := Vector2(bend+spread,-row-1)
        for i in 4:
            var halo := Vector2(i*2,0)
            draw_rect(Rect2(left-halo,Vector2(2,1)), Color(TEAL,0.23-0.05*i))
            draw_rect(Rect2(right+halo,Vector2(2,1)), Color(ROSE,0.23-0.05*i))
        draw_rect(Rect2(left,Vector2(2*spread,1)), INK)
        draw_rect(Rect2(left,Vector2(1+int(row%9<3),1)), TEAL)
        draw_rect(Rect2(right,Vector2(1,1)), ROSE)
        if row%5 == 0:
            draw_rect(Rect2(left+Vector2(2,0),Vector2(spread*0.7,1)), Color("383468"))
    for i in 12:
        var f := fposmod(clock*0.46+i*0.37,1.0)
        var x := roundf((10+sin(i*9+f*5)*4)*(-1 if i%2 else 1))
        draw_rect(Rect2(x,-roundf(f*47),1,2),Color(TEAL if x<0 else ROSE, sin(f*PI)))
    for i in 3:
        var y := roundf(-27+i*5+sin(clock*3))
        draw_polyline(PackedVector2Array([Vector2(-3,y),Vector2(0,y+2),Vector2(3,y)]),
            Color("fef2c5",0.7+0.3*sin(clock*5-i*1.8)),1.4)
    draw_rect(Rect2(-9,-1,18,1),TEAL)
