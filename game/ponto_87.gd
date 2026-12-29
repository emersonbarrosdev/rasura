extends Area2D
## Aro do io-iô. Os reparos ficam na cena de peça da Fase 1.
var pronto:=false
var tempo:=0.

func montar(d,p:Vector2) -> void:
 position=p
 collision_layer=0
 collision_mask=2
 monitoring=false
 monitorable=false
 z_index=3
 var forma:=CollisionShape2D.new()
 forma.shape=CircleShape2D.new()
 forma.shape.radius=10
 add_child(forma)
 add_to_group("argolas")
 d.add_child(self)
 d.h.arsenal.argolas.append(self)

func atualizar(h,dt:float) -> void:
 tempo+=dt
 pronto=h.corrente and (h.arsenal.argola_proxima()==self or h.balanco>0 and h.ancora==global_position)
 if absf(position.x-h.position.x)<520:queue_redraw()

func _draw() -> void:
 var luz:=Color("ffe5ac")
 var tinta:=Color("1a101b")
 var neon:=Color("ff476a")
 var c:=luz if pronto else Color("ff9165")
 draw_line(Vector2(0,-14),Vector2(0,-8),tinta,5)
 draw_line(Vector2(0,-14),Vector2(0,-8),c,2)
 draw_arc(Vector2.ZERO,8,0,TAU,12,tinta,6)
 draw_arc(Vector2.ZERO,8,0,TAU,12,c,3)
 draw_arc(Vector2.ZERO,8,tempo*3.,tempo*3.+1.4,6,luz,3)
 if pronto:
  for i in 4:
   var v:=Vector2.from_angle(i*PI*.5+tempo*2.)
   draw_line(v*12,v*16,neon,2)
