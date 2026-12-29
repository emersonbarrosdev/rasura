extends Node2D
## Efeitos separados das poses e do corpo físico.
var point := Vector2.ZERO
var spool: Texture2D
var grip := Vector2(9, -23)
var flares: Array[Dictionary] = []
var wave_point := Vector2.ZERO
var wave_radius := 0.0
var wave_age := 0.0
const WAVE_TIME := 0.24
@onready var actor := get_parent()

func line_to(p: Vector2) -> void:
    point = p

func clear_line() -> void:
    point = Vector2.ZERO

func burst(origin: Vector2, hue: Color) -> void:
    flares.append({"origin":to_global(origin),"hue":hue,"age":0.0})

func shockwave(center: Vector2, radius: float) -> void:
    wave_point = center
    wave_radius = radius
    wave_age = WAVE_TIME

func _process(delta: float) -> void:
    wave_age = maxf(0,wave_age-delta)
    for i in range(flares.size()-1,-1,-1):
        flares[i].age += delta
        if flares[i].age > 0.19:
            flares.remove_at(i)
    queue_redraw()

func _draw() -> void:
    if wave_age>0:
        var k := wave_age/WAVE_TIME
        var center := to_local(wave_point)
        var radius := wave_radius*(1.0-k*k)
        for i in 8:
            var angle := TAU*i/8.0 + k*0.42
            draw_arc(center,radius,angle,angle+0.67,7,Color(1,0.13,0.26,k),4)
            draw_arc(center,radius*0.89,angle,angle+0.48,5,Color(1,0.83,0.65,k),2)
            var dir := Vector2.RIGHT.rotated(angle)
            draw_line(center+dir*radius,center+dir*(radius+10*k),Color(1,0.43,0.35,k),2)
    if point != Vector2.ZERO:
        draw_line(Vector2(grip.x*actor.facing,grip.y),point,Color("8ffffa"),1.0)
        if spool:
            draw_texture_rect(spool,Rect2(point-Vector2(8,8),Vector2(16,16)),false)
        else:
            draw_circle(point,8,Color("ff007f"))
            draw_circle(point,5,Color("162337"))
            draw_circle(point,3,Color("00f0ff"))
    for flare in flares:
        var p := to_local(flare.origin)
        var t: float = flare.age/0.19
        for i in 8:
            var r := Vector2.RIGHT.rotated(TAU*i/8.0 + 0.16)
            draw_line(p+r*18*t,p+r*(18*t+(1-t)*(13 if i%2==0 else 6)),flare.hue if i%2==0 else Color.WHITE,2)
