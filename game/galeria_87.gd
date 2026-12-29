extends RefCounted
## Sala fora do mapa de superfície. Troca durante a cortina, sem carregamento de cena.
const Peixe:=preload("res://game/fagulha.gd")
const Vista:=preload("res://game/ajustes.gd")
const FUNDO:=preload("res://assets/ambiente/galeria_87.png")
const PISO:=175
const CHEGADA:=Vector2(6350,PISO-57)
const DEGRAUS:=[Rect2(6638,139,97,9),Rect2(6748,103,93,9),Rect2(6856,67,148,9)]
const RETORNOS:=[Vector2(479,108),Vector2(1056,128),Vector2(1540,118)]
const SAIDA:=6938
var ativo:=false
var transito:=0
var cortina:=0.0
var indice:=0
var bicho
var tempo:=0.0
var d
var premio:=false
var visitas:=0

func preparar(distrito) -> void:
 d=distrito
 var mapa=d.j.mapa
 mapa.barreira(StaticBody2D.new(),Rect2(6200,PISO,830,260))
 for x in [6198,7004]:mapa.barreira(StaticBody2D.new(),Rect2(x,-94,22,310))
 for area in DEGRAUS:
  var grade:=StaticBody2D.new()
  grade.add_to_group(&"piso_vazado")
  mapa.barreira(grade,area,true)

func limpar() -> void:
 if is_instance_valid(bicho):bicho.queue_free()
 if d and d.fase.fita:d.fase.fita.esconder()
 bicho=null
 ativo=false
 transito=0
 cortina=0
 tempo=0

func iniciar() -> void:
 var h=d.h
 if transito!=0 or ativo or h.fim>0:return
 indice=0 if h.position.x<600 else 1 if h.position.x<1200 else 2
 if not h.perder_metade():return
 transito=1

func trocar() -> void:
 var h=d.h
 var carga:int=h.energia
 ativo=not ativo
 d.j.janela.avancou=0
 if ativo:
  visitas+=1
  tempo=0
  bicho=Peixe.new()
  bicho.position=Vector2(6568,124)
  d.add_child(bicho)
  d.feedback.comum(bicho)
  h.reiniciar(CHEGADA)
  h.ferida=.54
  h.piso_molhado=true
  camera()
 else:
  d.fase.fita.esconder()
  d.fase.limpar_curas()
  bicho.queue_free()
  bicho=null
  d.marco=RETORNOS[indice]
  h.reiniciar(d.marco)
  h.piso_molhado=false
  d.repor(d.marco)
 h.sentido=1
 h.energia=carga
 h.pose()
 h.contato_sombra.clear()
 d.cidade.atualizar()

func transitar(dt:float) -> void:
 cortina=clampf(cortina+dt*transito*5.5,0,1)
 if cortina>=1 and transito==1:
  trocar()
  transito=-1
 elif cortina<=0 and transito<0:
  transito=0
  if ativo:d.h.mostrar_dano()

func camera(dt:=0.) -> void:
 var j=d.j
 j.camera.zoom=Vector2.ONE*.62
 var meio:float=j.janela.metade()
 var centro:=clampf(d.h.position.x+44,6220+meio,7004-meio)
 d.altura=144.0 if j.hud.toque else 109.0
 if dt==0.:
  j.janela.avancou=centro
  Vista.fixar(j.camera,Vector2(centro,d.altura))
 else:
  # O foco acompanha as trocas de direção sem deslocar o cenário de uma só vez.
  j.janela.avancou=lerpf(j.janela.avancou,centro,1.-exp(-17.*dt))
  j.camera.position=Vector2(j.janela.avancou,d.altura)
  j.camera.force_update_scroll()

func solo(x:float,y:float) -> float:
 for p in DEGRAUS:
  if x>=p.position.x and x<=p.end.x and y<=p.position.y+1:return p.position.y
 return PISO

func avancar(dt:float) -> void:
 var h=d.h
 tempo+=dt
 h.pagina_87=false
 h.avancar(dt)
 bicho.avancar(dt,h,d.j)
 if not bicho.visible:d.fase.fita.atualizar(h,dt)
 if h.is_on_floor() and h.fim<=0:
  if h.agachado or h.impulso>0:
   if h.position.x<6274 and not premio:
    premio=true
    d.bonus=1
    d.disco(true)
   if h.position.x>6790 and h.position.x<6842 and h.position.y>165:d.carta(2)
  if h.position.x>SAIDA and absf(h.position.y-67)<2 and not bicho.visible:
   transito=1
   d.j.tocar("madeira")
 d.sombra()
 camera(dt)
 d.cidade.atualizar()
 d.pulso.contar(dt,true,false)

func desenhar(c:Node2D) -> void:
 c.draw_rect(Rect2(6100,-160,1100,580),Color("031111"))
 c.draw_texture_rect(FUNDO,Rect2(6219,-130,786,444),false)
 # Tubulações de retorno continuam até o poço da escada, na frente da porta de inspeção.
 for y in [116,143]:
  c.r(6880,y,126,19,Color("090f13"))
  for k in 15:
   var cor:=Color("151821").lerp(Color("675245"),pow(1-absf(k-5)/10,3))
   c.r(6881,y+1+k,123,1,cor)
  for x in [6883,6928,6976]:
   c.r(x,y-1,8,20,Color("11191c"))
   c.r(x+2,y-1,5,20,Color("574337"))
   c.r(x+2,y+4,5,2,Color("9e7350"))
  c.r(6872,y-3,12,25,Color("232e30"))
  c.r(6874,y-3,3,24,Color("695044"))
 c.r(6915,-24,73,92,Color("090e12"))
 c.r(6917,-22,69,89,Color("4e3328"))
 c.r(6921,-19,61,86,Color("12191b"))
 c.r(6926,-14,51,81,Color("080e14"))
 for u in [0,1]:
  var x:int=6918+u*60
  c.r(x,0,6,63,Color("9c5f3c"))
  c.r(x+1,1,3,61,Color("402727"))
  for k in range(4,61,13):c.r(x+1,k,3,3,Color("be8d5d"))
 for i in range(-10,66,10):
  c.r(6934,i,35,3,Color("506166"))
  c.r(6934,i,35,1,Color("92998b"))
 for x in [6934,6965]:c.r(x,-13,4,80,Color("3e5457"))
 c.r(6911,-16,81,9,Color("241f1c"))
 c.r(6928,-13,48,4,Color("bb4234") if bicho.visible else Color("ffce89"))
 # Escada de manutenção sobre a água. A última laje serve de soleira à comporta.
 for p in DEGRAUS:
  var x:float=p.position.x
  var y:float=p.position.y
  var w:float=p.size.x
  for u in [x+6,x+w-24]:
   c.l(u,y+3,u+17,y+21,Color("10181c"),5)
   c.l(u+1,y+3,u+18,y+21,Color("664036"),2)
   c.r(u+18,y+3,4,19,Color("141c20"))
  c.r(x,y,w,10,Color("0b171c"))
  c.r(x,y,w,2,Color("ffa25e"))
  c.r(x+2,y+2,w-4,5,Color("744837"))
  for k in range(4,int(w)-5,8):c.r(x+k,y+3,5,3,Color("312b2a"))
  c.r(x+6,y+8,w-12,1,Color("ac6450"))
 var livre:bool=not bicho.visible
 if not livre:
  for i in 8:
   c.r(6930,-8+i*9,42,9,Color("152126"))
   c.r(6930,-8+i*9,42,2,Color("704740"))
  c.sinal_portao(6951,34,true,false,false,c.ROSA)
 else:
  c.halo(6951,19,97,110,c.MEL,.42)
  c.sinal_portao(6951,36,true,true,false,c.AZUL)
 c.r(6219,PISO,785,10,Color("091516"))
 c.r(6219,PISO,785,2,Color("70cab1"))
 for i in range(6220,7004,19):
  c.r(i,PISO+2,17,6,Color("304141"))
  c.r(i+2,PISO+3,4,4,Color("101a20"))
  c.r(i+9,PISO+3,4,4,Color("101a20"))
 # Sapatas e refletores ligam a passarela à água.
 c.r(6219,185,785,44,Color("02131673"))
 for x in range(6219,7002,96):
  c.l(x,186,x+56,232,Color("0c181b"),5)
  c.l(x,186,x+56,232,Color("233031"),1)
  c.r(x+53,185,14,53,Color("071318"))
  c.r(x+55,186,2,50,Color("204243"))
  c.r(x+63,186,2,50,Color("12282b"))
  c.r(x+50,189,19,5,Color("1b3432"))
  c.r(x+57,188,5,2,Color("8dd8ab"))
  c.halo(x+59,192,61,62,Color("69e8bc"),.21)
 for x in [6395,6587,6794]:
  c.halo(x,-28,96,115,Color("47fbb9"),.28)
  c.halo(x,178,113,43,Color("39dbb0"),.20)
 c.agua(6219,7004,232,96,59)
 if c.fraco:return
 for k in 30:
  var x:=6240+posmod(k*151,750)
  var z:=fposmod(tempo*.76+k*.477,1)
  if z<.71:c.r(x,10+319*z*z,1,4,Color("c0fff879"))
  else:c.r(x-12*(z-.71),174,2+24*(z-.71),1,Color(.53,.94,.85,1-z))
  c.r(x+sin(k+tempo*2)*6,193+k%13*5,6+posmod(k*3,20),1,Color("96ebd231"))
