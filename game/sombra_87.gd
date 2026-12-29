extends RefCounted

# Reflexo da pose corrente, interrompido em tiras pela água no asfalto.
static func refletir(no:Node2D,s:AnimatedSprite2D,faixa:float,lado:int,tempo:float) -> void:
 var tex:=s.sprite_frames.get_frame_texture(s.animation,s.frame) as AtlasTexture
 if tex==null:return
 var escala:=absf(s.scale.x)
 no.draw_set_transform(Vector2(0,faixa+1),0,Vector2(escala*lado,-escala*.58))
 var andando:=s.animation in [&"87_andar",&"walk",&"free_walk"]
 var largura:=tex.region.size.x
 for k in (4 if andando else 9):
  var faixa_fonte:=Rect2(tex.region.position+Vector2(0,168-k*9),Vector2(largura,8))
  var onda:=sin(k*7+tempo*5)*(1+k*.8)
  var tinta:=Color(.85,.63,.87,(.13 if andando else .32)*(1-k*.11)*s.modulate.a)
  no.draw_texture_rect_region(tex.atlas,Rect2(-largura*0.5+onda,-8-k*9,largura,8),faixa_fonte,tinta)
 no.draw_set_transform(Vector2(0,faixa))

## Máscara de contato compartilhada. O recorte respeita a última borda do piso.
static var mancha:ImageTexture
static func desenhar(no:Node2D,base:float,raio:float,esq:float,dir:float) -> void:
 var alto:=clampf(base/75,0,1)
 var largura:=raio*(1.0-alto*.44)
 var x0:=maxf(-largura,esq)
 var x1:=minf(largura,dir)
 if x1<=x0:return
 if mancha==null:
  var img:=Image.create(96,24,false,Image.FORMAT_RGBA8)
  for y in 24:
   for x in 96:
    var r:=Vector2((x-47.5)/48.0,(y-11.5)/12.0).length()
    img.set_pixel(x,y,Color(.018,.008,.043,1-smoothstep(.03,1.02,r)))
  mancha=ImageTexture.create_from_image(img)
 var b:=2.7
 var opacidade:=(1.0-alto*.8)*.55
 var dest:=Rect2(x0,base+.4-b,x1-x0,2*b)
 var uv:=Rect2(48+48*x0/largura,0,48*(x1-x0)/largura,24)
 no.draw_texture_rect_region(mancha,dest,uv,Color(Color.WHITE,opacidade))
