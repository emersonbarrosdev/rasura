extends Area2D
## A sombra ocupa somente a faixa de piso coberta. O recorte no solo marca a saída.
func instalar(fase:Node2D,esquerda:float,direita:float,piso:float) -> void:
 var tamanho:=Vector2(direita-esquerda,50)
 var forma:=CollisionShape2D.new()
 forma.shape=RectangleShape2D.new()
 forma.shape.size=tamanho
 position=Vector2((direita+esquerda)*.5,piso-tamanho.y*.5)
 collision_layer=0
 collision_mask=2
 monitorable=false
 add_to_group(&"shadow")
 add_child(forma)
 z_index=1
 fase.add_child(self)

func _draw() -> void:
 var largura:float=get_child(0).shape.size.x
 for i in 17:
  var p:=Vector2(-largura*.5+i*1.65,25-i*6)
  draw_rect(Rect2(p,Vector2(largura,6)),Color("0e0919",.57*(1.-smoothstep(7.,16.,i))))
 for i in 2:
  var x:=(-.5 if i==0 else .5)*largura
  for k in 3:
   draw_rect(Rect2(x+(k*3 if i==0 else -3-k*3),24,2,1),Color("ff9564ad"))
