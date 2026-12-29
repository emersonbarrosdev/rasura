extends Node2D
## Os elementos da rua ficam em coordenadas do mapa. Só chuva, cidade e moldura
## mudam de plano. A luz parte de cada letreiro e termina na faixa de piso molhado.
const TERMINAL:=preload("res://assets/ambiente/terminal_87.png")
const FERRO:=preload("res://assets/ambiente/ferro_87.png")
const CINE:=preload("res://assets/ambiente/cine_87.png")
const DISCOS:=preload("res://assets/ambiente/discos_87.png")
const METRO:=preload("res://assets/ambiente/metro_87.png")
const FINAL:=preload("res://assets/ambiente/plataforma_87.png")
const NEON:=preload("res://game/luzes_87.gdshader")
const FLAMINGO:=preload("res://assets/ambiente/rua_flamingo.png")
const BAIA:=preload("res://assets/ambiente/baia_87.png")
const AZUL:=Color("43efef")
const MEL:=Color("ffb052")
const ROSA:=Color("ff3697")
const GELO:=Color("fff3bf")
const INK:=Color("0e1024")
const ACO:=Color("3d395d")
const MAR:=Color("1c1f40")
var luzes:=ShaderMaterial.new()
var d
var o:=0.0
var t:=0.0
var fraco:=false
var brilho:ImageTexture
var frente:=Node2D.new()
var garoa:=Node2D.new()
var glint:=0.0

func _ready() -> void:
 z_index=-3
 texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
 frente.z_index=13
 add_child(frente)
 frente.draw.connect(moldura)
 garoa.z_index=12
 add_child(garoa)
 garoa.draw.connect(chuva)
 if DisplayServer.get_name()=="headless":return
 luzes.shader=NEON
 material=luzes
 texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 var halo:=Image.create(96,96,false,Image.FORMAT_RGBA8)
 for y in 96:
  for x in 96:
   var r:=Vector2(x-47.5,y-47.5).length()/48.0
   halo.set_pixel(x,y,Color(1,1,1,pow(maxf(0,1-r),2.1)))
 brilho=ImageTexture.create_from_image(halo)

func atualizar() -> void:
 if DisplayServer.get_name()=="headless":return
 t=d.luz_tempo
 o=d.j.janela.origem()
 fraco=d.j.ar.reduzido
 luzes.set_shader_parameter("relogio",t)
 luzes.set_shader_parameter("intensidade",0.0 if fraco else 1.0)
 glint=.94 if fraco else 0.94+0.06*sin(t*3.4)
 if d.campanha:d.fase.get_node("Paisagem").iluminar(t,fraco)
 queue_redraw()
 frente.queue_redraw()
 garoa.queue_redraw()

func r(x:float,y:float,w:float,h:float,c:Color) -> void:
 draw_rect(Rect2(roundf(x),roundf(y),roundf(w),roundf(h)),c)
func l(x:float,y:float,X:float,Y:float,c:Color,w:=1.0) -> void:
 draw_line(Vector2(x,y).round(),Vector2(X,Y).round(),c,w)
func halo(x:float,y:float,w:float,h:float,c:Color,a:=0.5) -> void:
 draw_texture_rect(brilho,Rect2(x-w/2,y-h/2,w,h),false,Color(c,a*glint))
func fio(x:float,y:float,w:float,f:float,cor:Color) -> void:
 var fios:=PackedVector2Array()
 for i in 17:
  var a:=i/16.0
  fios.append(Vector2(x+w*a,y+4*a*(1-a)*f).round())
 draw_polyline(fios,cor,1.3)

# As soleiras coincidem com a altura do corpo físico, inclusive na marquise.
# A fachada termina no meio-fio. As travessas continuam sob o chão jogável.
func fachada(tex:Texture2D,x:float,y:float,w:float,h:float,regiao:=Rect2(0,0,1672,912)) -> void:
 if x>o+750 or x+w<o-2:return
 var topo:=y-h
 # Pavimento superior recuado, com a cornija em sombra.
 if topo> -107:
  var fechamento:=topo+110
  var origem:=Rect2(regiao.position,Vector2(regiao.size.x,fechamento*regiao.size.y/h))
  draw_texture_rect_region(tex,Rect2(x,-110,w,fechamento),origem,Color(.51,.44,.6))
  r(x,topo-5,w,6,INK)
  r(x,topo-4,w,1,Color("814052"))
 draw_texture_rect_region(tex,Rect2(x,topo,w,h),regiao,Color(.93,.88,.93))
 # O personagem passa diante do batente escuro e conserva o recorte.
 for f in 5:r(x,y-21-f*8,w,17+8*f,Color("0c081a09"))

func calcar(x0:int,x1:int,y:int) -> void:
 if x1<o-40 or x0>o+750:return
 var largura:=x1-x0
 var modulos:=maxi(1,roundi(largura/84.0))
 # O atlas de ferro reúne três vãos distintos e o poço vertical.
 for k in modulos:
  var a:=roundi(x0+k*largura/float(modulos))
  var b:=roundi(x0+(k+1)*largura/float(modulos))
  var uv:=Rect2(513+posmod(k+x0/4,3)*333,0,333,1024)
  draw_texture_rect_region(FERRO,Rect2(a,y,b-a,236),uv,Color(.67,.59,.74))
  if y<208:
   draw_texture_rect_region(FERRO,Rect2(a,y+236,b-a,143),Rect2(uv.position.x,382,333,642),Color(.36,.33,.43))
  if posmod(k+x0/4,3)!=1:halo((a+b)*.5,y+85,57,58,MEL,.19+.06*sin(t*2+k))
  halo((a+b)*.5,y+11,78,66,ROSA,.23)
 beiral(x0,x1,y)
 for a in range(0,largura/9,2 if fraco else 1):
  var x:=x0+posmod(a*83,largura-6)+3
  var f:=fposmod(t*2.38+a*1.756,1)
  var v:=y-posmod(a*17,11)-1
  if f<.39:r(x-5*f,v,1+11*f,1,Color(1,.81,.75,.58-f))
  if f<.19 and not fraco:r(x-f*9,v-3*sin(f*14),1,1,Color("ffdcda"))

func beiral(x0:int,x1:int,y:int) -> void:
 r(x0,y,x1-x0,3,Color("1b0f22"))
 r(x0,y,x1-x0,1,Color("ffb07d"))
 r(x0,y+1,x1-x0,1,Color("b43447"))
 for k in range(x0,x1,22):
  var n:=mini(x1-k,22)
  var brilho_luz:=.44 if fraco else .44+.34*sin(k*.051-t*4)
  r(k,y,n,1,Color(GELO,brilho_luz))
  r(k,y,1,2,Color("442234"))
  if n>=9:r(k+2,y+2,6,1,Color(ROSA,brilho_luz))
 # Luzes de bordo apenas onde há uma queda possível.
 for k in [x0,x1-5]:
  if k not in [345,404,925,980,1395,1460,610,863]:continue
  r(k,y,5,13,INK)
  r(k+1,y+1,3,9,ROSA)
  r(k,y,5,2,GELO)
  halo(k+2,y+2,42,37,ROSA,.58)

func sinal_portao(x:float,y:float,sobe:bool,livre:bool,pronto:bool,cor:Color) -> void:
 draw_texture_rect_region(FERRO,Rect2(x-10,y-11,20,23),Rect2(491,78,46,59))
 r(x-8,y-9,16,19,Color("100d1a"))
 if not livre:
  r(x-5,y-7,10,11,cor)
  r(x-3,y-5,6,7,INK)
  r(x-7,y,14,8,cor)
  r(x-1,y+2,3,4,INK)
  return
 for i in 2:
  var brilho_seta:=cor if fraco or int(t*4)%2==i else cor.darkened(.42)
  for k in 7:
   var a:=i*7+k-6
   if pronto:
    r(x-a-1,y-k,3,2,brilho_seta)
    r(x-a-1,y+k,3,2,brilho_seta)
   else:
    var v:=y+(a if sobe else -a)
    r(x-k,v-1,2,3,brilho_seta)
    r(x+k,v-1,2,3,brilho_seta)
 halo(x,y,50,50,cor,.41)

func flamingo() -> void:
 if o>2556 or o+750<1980:return
 # Recorte termina no pé do carro. A soleira é a própria plataforma do metrô.
 const TOPO:=-74
 draw_texture_rect_region(FLAMINGO,Rect2(1980,-166,576,92),Rect2(0,0,1672,163),Color(.48,.39,.55))
 draw_texture_rect_region(FERRO,Rect2(1980,TOPO-9,576,10),Rect2(490,829,1030,43))
 draw_texture_rect_region(FLAMINGO,Rect2(1980,TOPO,576,118-TOPO),Rect2(0,0,1672,487),Color(.93,.88,.93))
 for i in 4:r(1980,94-i*9,576,24+i*9,Color("10091c0a"))
 halo(2161,12,124,62,ROSA,.31 if fraco else .33+.15*sin(t*3))
 for x in [2074,2122,2159]:
  halo(x,43,62,49,MEL,.35)
  halo(x,111,45,21,MEL,.34)
 halo(2412,54,62,89,AZUL,.20+.09*sin(t*1.65))
 halo(2482,43,79,70,ROSA,.24)
 # Vapor sob a saída de ar, longe da linha dos pés.
 if not fraco:
  for i in 6:
   var z:=fposmod(t*.3+i/6.,1.)
   halo(2212-25*z+sin(z*8)*7,-19-62*z,18+37*z,23+32*z,Color("dfd2d1"),.16*(1.-z))
  for i in 22:
   var x:=2030+posmod(i*79,146) if i<17 else 2401+posmod(i*13,26)
   var y:=101+posmod(i*11,15)
   r(x+sin(i+t*5)*2,y,2+posmod(i,5),1,Color(AZUL if x>2350 else ROSA if x>2102 else MEL,.08+.13*absf(sin(t*4+i))))

func disco() -> void:
 if d.vinil<=0:return
 # Compacto com selo recortado em forma de raio, revelado apenas após a coleta.
 var tempo:float=1.18-d.vinil
 var centro:Vector2=d.local_disco-Vector2(0,13+22*smoothstep(0,.45,tempo))
 var cor:=Color("97ff89") if d.raro else Color("ff7d76")
 var op:=smoothstep(0,.28,d.vinil)
 var escala:=Vector2.ONE*lerpf(.15,1.0,smoothstep(0,.13,tempo))
 garoa.draw_set_transform(centro,0,escala)
 garoa.draw_texture_rect(brilho,Rect2(-32,-32,64,64),false,Color(cor,.68*op))
 for k in range(-10,11):
  var g:=floori(sqrt(111-k*k))
  garoa.draw_rect(Rect2(-g,k,2*g+1,1),Color(cor,op))
  if g>2 and abs(k)<10:garoa.draw_rect(Rect2(1-g,k,2*g-1,1),Color(.055,.07,.11,op))
 for i in [6,8]:
  for lado in [0,PI]:
   var ang:float=lado+.8+tempo*4
   garoa.draw_arc(Vector2.ZERO,i,ang,ang+.7,5,Color(.67,.82,.86,op*.7),1)
 garoa.draw_rect(Rect2(-3,-3,7,7),Color(cor,op))
 for i in 3:garoa.draw_rect(Rect2(-i,-2+i*2,3,2),Color(.06,.1,.15,op))
 garoa.draw_set_transform(Vector2.ZERO)

func skyline() -> void:
 # A baía corre a um oitavo da velocidade das paredes.
 for vao in [Vector2i(350,404),Vector2i(930,980),Vector2i(1400,1460)]:
  var k:int=vao.x
  if vao.y<o or k>o+750:continue
  var w:int=vao.y-k
  var u:=fposmod(k-o*.875+70,840)
  var primeira:=minf(w,840-u)
  draw_texture_rect_region(BAIA,Rect2(k,-114,primeira,473),Rect2(u/840*1672,0,primeira/840*1672,941))
  if primeira<w:
   draw_texture_rect_region(BAIA,Rect2(k+primeira,-114,w-primeira,473),Rect2(0,0,(w-primeira)/840*1672,941))
  fio(k-7,-17,74,17,INK)
  fio(k-7,-20,74,12,INK)
  for i in 6:
   var x:int=k+3+10*i
   var v:=148+fposmod(i*89+t*19,135)
   r(x,v,8,1,Color("e7417622"))
 fachada(TERMINAL,0,132,350,197)
 fachada(CINE,404,108,176,159,Rect2(0,0,1005,910))
 fachada(DISCOS,580,140,350,190,Rect2(0,0,1672,890))
 fachada(CINE,980,128,236,216,Rect2(960,0,712,910))
 fachada(DISCOS,1216,94,184,209,Rect2(1078,0,594,890))
 fachada(METRO,1460,118,384,204,Rect2(0,0,1672,892))
 fachada(FINAL,2692,118,264,178,Rect2(140,0,1392,892))
 if o<875:
  # Grupos de lâmpadas presos à estrutura, com luz derramada no piso.
  halo(178,6,202,66,ROSA,.30+.13*sin(t*3.4))
  halo(201,123,96,24,MEL,.24)
  halo(503,31,110,89,ROSA,.27)
  halo(482,100,97,29,MEL,.27)
  halo(685,22,159,59,ROSA,.29+.11*sin(t*2.8))
  halo(880,70,64,85,AZUL,.21)
  for u in [619,852]:
   draw_texture_rect_region(FERRO,Rect2(u,87,6,53),Rect2(492,97,36,313))
  # Trilho embutido e apoio fixo no fim da viagem.
  r(614,87,186,4,Color("130e1c"))
  r(614,88,186,1,Color("894555"))
  draw_texture_rect_region(FERRO,Rect2(800,82,68,11),Rect2(516,0,260,54))
  beiral(800,868,82)
  for u in range(622,865,23):
   var energia:=.52 if fraco else .5+.4*sin(t*4+u*.11)
   r(u,87,7,1,Color(ROSA,energia))
   halo(u,90,26,24,ROSA,energia*.5)
 halo(1139,33,91,68,ROSA,.29)
 halo(1322,-17,117,80,AZUL,.21)
 halo(1672,-5,153,101,ROSA,.26+.1*sin(t*2))
 halo(1621,103,86,38,MEL,.23)
 halo(2826,11,140,66,ROSA,.33)

# Ondas curtas que se deslocam lateralmente sob cada fonte de luz.
func agua(a:int,b:int,y:int,passo:int,desvio:int) -> void:
 var inicio:=maxi(a,int(o)-10)
 var fim:=mini(b,int(o)+760)
 if fim<=inicio:return
 # No cais aberto, o reflexo se mistura à baía em vez de recortar a água.
 if not d.campanha:r(inicio,y,fim-inicio,162,Color("011719a2"))
 var tempo:=t*(.45 if fraco else 1.)
 for x in range(a+desvio,b,passo):
  if x<inicio-65 or x>fim+65:continue
  halo(x,y+20,91,134,Color("00e590"),.15)
  for i in range(0,72,3 if fraco else 1):
   var v:=i*1.5
   var f:=tempo*3.6+v*.39+x*.64
   var onda:=sin(f)+cos(f*.71+v*.87)
   var largo:=4.+(1.+sin(i*371.+tempo*2.7))*6.+v*.045
   var centro:=x+onda*(4.+i*.14)+sin(i*11.7+tempo)*8.
   var tinta:=Color("7dffd4") if i%6==0 else Color("13f69a")
   var alpha:=(.24+.15*sin(i*13.27-tempo*3.1))*(1.-i/79.)
   r(centro-largo,y+v,largo*2,1,Color(tinta,alpha))
   r(centro+10*onda,y+v,largo*.7,1,Color(tinta,alpha*1.3))
 for i in range(0,88,2 if fraco else 1):
  var x:=inicio+posmod(i*83,fim-inicio)
  var u:=fposmod(tempo*.95+i*.137,1)
  var v:=y+posmod(i*73,86)
  if u<.58:r(x-u*21,v,3+u*42,1,Color(.23,.97,.81,.23-u*.39))

func ponte(a:int,b:int) -> void:
 if b<o or a>o+750:return
 for x in range(a,b,112):
  if x<o-120 or x>o+750:continue
  var w:=mini(b-x,112)
  draw_texture_rect_region(FERRO,Rect2(x,118,w,18),Rect2(513,0,w*3,72))
  r(x,136,w,23,Color("06151cbd"))
  if w>=76:
   l(x+5,135,x+48,162,Color("07111d"),5)
   l(x+5,135,x+48,162,Color("355452"))
   draw_texture_rect_region(FERRO,Rect2(x+47,135,15,29),Rect2(489,265,55,122),Color(.45,.71,.73))
   r(x+49,139,10,2,AZUL)
   halo(x+54,143,74,48,Color("27ffb0"),.38)
  # Balizas sequenciais.
  for u in range(x+5,x+w-8,16):
   var flux:=.42 if fraco else .5+.37*sin(u*.06-t*4.)
   r(u,128,7,1,Color(AZUL,flux))
   if flux>.66:halo(u,126,19,18,AZUL,.37)
 beiral(a,b,118)
 agua(a,b,159,112,54)

func porto() -> void:
 if o+750<1844:return
 # O skyline recua em relação ao guarda-corpo e aos pilares.
 # Um panorama contínuo no porto. A margem extra absorve o deslocamento
 # do fundo sem repetir a textura no meio da baía.
 var origem:=maxf(o-6,1844.)
 var fim:=minf(o+757,4330.)
 if fim>origem:
  var u:=(origem-1844.)-(o-1844.)*.875
  var escala:=1672./1090.
  draw_texture_rect_region(BAIA,Rect2(origem,-201,fim-origem,528),Rect2(u*escala,0,(fim-origem)*escala,941),Color(.62,.65,.75))
 r(2956,-201,1714,319,Color("07162770"))
 for x in range(2956,4330,145):
  if x<o-150 or x>o+750:continue
  fio(x,99,145,9,INK)
  r(x,94,5,24,INK)
  r(x,93,6,2,Color("85f5ce"))
  halo(x+3,94,31,41,AZUL,.41)
  if x>3600:continue
  var cima:=-104.
  draw_texture_rect_region(FERRO,Rect2(x-4,cima-127,15,129),Rect2(489,263,55,640),Color(.55,.53,.71))
  fio(x,cima,145,30,INK)
  draw_texture_rect_region(FERRO,Rect2(x,cima-15,9,237),Rect2(488,85,50,922))
  var a:=x+72+sin(t*2.6+x)*4
  l(x+72,cima+29,a,cima+53,INK)
  r(a-6,cima+52,12,5,INK)
  r(a-4,cima+56,8,3,GELO)
  halo(a,cima+58,109,118,MEL,.62)
  halo(a,113,85,14,MEL,.36)
  if not fraco:
   for k in 6:
    var v:=fposmod(t*.52+k/6.,1.)
    halo(x+16-24*v+sin(k+t*3)*5,114-v*73,13+v*31,12+v*37,Color("93cada"),.24*(1-v))
 fachada(FINAL,4330,118,340,210)
 # Torre de sinalização na entrada da estação.
 draw_texture_rect_region(FERRO,Rect2(4330,-220,29,338),Rect2(486,0,103,1024),Color(.58,.61,.78))
 for k in range(-175,86,32):
  r(4332,k,2,17,Color("842939"))
  r(4332,k,2,6,Color("ff5844"))
  halo(4332,k,26,38,ROSA,.21)
 if o<3300 and o+750>3070:
  draw_texture_rect_region(FERRO,Rect2(3070,85,203,12),Rect2(516,0,990,54))
  beiral(3070,3273,85)
  # Corrimão apoiado na passarela. A crista é a superfície de colisão.
  for x in range(3080,3270,36):r(x,87,4,10,Color("774259"))
  r(3070,85,203,3,Color("642242"))
  r(3070,85,203,1,Color("ffe0b8"))
  for x in range(3072,3260,16):r(x,86,10,1,Color("ff3860"))
  for x in [3087,3245]:draw_texture_rect_region(FERRO,Rect2(x,96,10,22),Rect2(489,265,55,122))

func portao(x:int,fecho:float,piso:=118) -> void:
 if x<o-17 or x>o+750:return
 var cor:=Color("ff4a56") if fecho>.1 else Color("6dffae")
 var y:=piso-roundi(90*smoothstep(0.,1.,fecho))
 r(x-9,piso-10,18,10,INK)
 for k in range(y,piso-2,8):
  r(x-4,k,8,7,Color("2e1925"))
  r(x-2,k,4,6,cor)
  r(x-1,k,2,5,GELO)
  if k%3==0:halo(x,k,44,62,cor,.5)
 if fecho>.1:sinal_portao(x,y,true,false,false,cor)
 else:
  r(x-6,piso-9,12,2,cor)
  halo(x,piso-7,35,31,cor,.65)

# Os trilhos finos e tracejados ficam atrás das chapas. Só o topo sólido
# recebe luz contínua, inclusive na prateleira opcional.
func trilho(chapa: AnimatableBody2D) -> void:
 var a: Vector2 = chapa.origem+Vector2(0,7)
 var b: Vector2 = a+chapa.move_offset
 l(a.x,a.y,b.x,b.y,INK,4)
 for i in range(0, int(a.distance_to(b))+1, 7):
  var p:=a+a.direction_to(b)*i
  r(p.x,p.y,3,1,Color("8c5972"))
 for p in [a,b]:
  r(p.x-3,p.y-4,6,8,INK)
  r(p.x-1,p.y-1,2,2,AZUL)
  halo(p.x,p.y,19,22,AZUL,.36)

# Na rota da cisterna, fachadas isoladas têm telhado próprio. Entre os prédios
# a rua continua visível, e a grelha sob a passarela tem no máximo três tiles.
func loja(tex:Texture2D,x:int,y:int,w:int,h:int,uv:Rect2) -> void:
 if x>o+600 or x+w<o-8:return
 var teto:=y-h
 draw_texture_rect_region(tex,Rect2(x,teto,w,h),uv,Color(.91,.84,.91))
 r(x,teto,2,h,INK)
 r(x+w-2,teto,2,h,INK)
 r(x-3,teto-4,w+6,5,INK)
 r(x-3,teto-4,w+6,1,Color("996071"))
 r(x,teto,w,1,Color("573143"))
 for u in ([x+8,x+w-44] if x==18 else [x+int(w*.63)]):
  draw_texture_rect_region(FERRO,Rect2(u,teto-12,35,9),Rect2(540,267,162,42),Color(.57,.56,.7))
  r(u-1,teto-13,37,2,INK)
 var antena:=x+w-28 if x==18 else x+23
 l(antena,teto-6,antena,teto-28,INK,2)
 for i in 3:
  l(antena-11+i*3,teto-24+i*4,antena+11-i*3,teto-24+i*4,Color("59374b"))
 r(antena-1,teto-29,2,2,ROSA)
 halo(antena,teto-28,16,16,ROSA,.55)
 for i in 4:r(x,y-20-i*5,w,20+i*5,Color("130c2009"))

func cais_aberto(a:int,b:int,y:int) -> void:
 if a>o+610 or b<o-6:return
 for x in range(a,b,96):
  if x<o-110 or x>o+610:continue
  var w:=mini(b-x,96)
  var uv:=Rect2(513+posmod(x/96,3)*333,0,w*3,102)
  draw_texture_rect_region(FERRO,Rect2(x,y,w,31),uv,Color(.67,.64,.78))
  r(x,y+28,w,4,INK)
  r(x,y+28,w,1,Color("6c394e"))
  if w>=64:
   for lado in [-1,1]:
    l(x+48,y+45,x+48+lado*23,y+30,INK,4)
    l(x+48,y+45,x+48+lado*23,y+30,Color("523446"))
   draw_texture_rect_region(FERRO,Rect2(x+42,y+31,12,22),Rect2(490,375,42,98),Color(.53,.50,.73))
   var cor:=ROSA if x%192<96 else AZUL
   r(x+44,y+36,8,2,cor)
   halo(x+48,y+36,57,49,cor,.45)
   for i in 24:
    var dx:=sin(t*2.4+i*.48)*5+sin(x+i*23)*6
    r(x+40+dx,y+53+i*2,3+posmod(i*53,15),1,Color(cor,(1.0-i/24.0)*.54))
  for u in range(3,w-4,14):
   r(x+u,y+7,5,1,Color(MEL,.42+.2*sin(t*3+u)))
 beiral(a,b,y)

func caminho_cisterna() -> void:
 var f=d.fase
 if o<=1040:
  fio(698,-72,355,33,INK)
  fio(698,-64,355,50,INK)
  for i in 9:
   var x:=718+39*i
   var u:float=(x-698.)/355.
   var y:float=-64+200*u*(1-u)
   r(x-1,y,3,6,INK)
   r(x-1,y+4,3,3,MEL)
   halo(x,y+5,33,34,MEL,.53)
  trilho(f.plataforma)
  trilho(f.segunda)
  for x in [705,1040]:
   r(x,125,5,16,INK)
   r(x,126,4,11,ROSA)
   halo(x,129,38,45,ROSA,.56)
 loja(TERMINAL,18,132,219,112,Rect2(0,65,1672,842))
 loja(DISCOS,415,132,208,107,Rect2(0,38,1672,851))
 loja(CINE,1073,118,178,95,Rect2(0,22,1672,888))
 loja(METRO,1492,118,232,117,Rect2(0,50,1672,842))
 loja(FLAMINGO,2032,118,373,109,Rect2(0,0,1672,487))
 loja(FINAL,2720,118,210,113,Rect2(0,0,1672,892))
 for x in [128,478,1130,1608,2149]:
  if x<o-120 or x>o+625:continue
  var cor:=MEL if x==128 or x==1130 else ROSA
  halo(x,55,117,83,cor,.15+.09*sin(t*3+x))
  halo(x,124 if x<650 else 111,102,23,cor,.35)
 for q in d.pisos:
  cais_aberto(q[0],mini(q[1],1844),q[2])
 for rect in d.lajes:
  var a:Vector2=rect.position
  for x in [a.x+6,rect.end.x-7]:
   l(x,-160,x,a.y,INK,3)
   r(x,a.y-6,2,5,Color("ae4747"))
  draw_texture_rect_region(FERRO,Rect2(a.x,a.y,rect.size.x,11),Rect2(516,0,260,54))
  beiral(int(a.x),int(rect.end.x),int(a.y))
 ponte(1844,1980)
 cais_aberto(1980,2556,118)
 ponte(2556,2692)
 cais_aberto(2692,2956,118)
 if f.encontro<f.encontros.size():
  var x:int=roundi(f.portao(f.encontro))
  portao(x,1.,int(f.encontros[f.encontro].origem.y))
 if f.ultima_grade>0:portao(int(f.ultima_grade),f.grade,132 if f.encontro==1 else 118)
 acesso_cisterna(int(f.entrada.position.x),f.bancada.is_activated)

func acesso_cisterna(x:int,livre:bool) -> void:
 if o+750<x-60:return
 var cor:=Color("64ffce") if livre else Color("fc6555")
 # Moldura de aço e passagens sucessivas. As faixas de luz recuam até o fundo.
 r(x-56,14,112,104,INK)
 for lado in [-1,1]:
  var u:int=x+lado*44
  draw_texture_rect_region(FERRO,Rect2(u-11,8,23,110),Rect2(495,351,38,527),Color(.68,.56,.7))
  for y in [14,68,97]:
   r(u-10,y,20,6,Color("351c36"))
   r(u-9,y,18,1,Color("965960"))
   for a in [-6,6]:r(u+a,y+2,2,2,Color("cd8278"))
  r(u-3,35,6,24,INK)
  r(u-1,36,2,20,cor)
  halo(u,45,28,49,cor,.6)
 draw_texture_rect_region(FERRO,Rect2(x-58,1,116,19),Rect2(523,0,306,73))
 r(x-59,1,118,2,Color("70404b"))
 for k in 5:
  var n:=32-k*6
  var v:=23+k*11
  var tom:=Color("183348").darkened(.14*k)
  r(x-n,v+7,n*2,88-k*16,tom)
  r(x-n+6,v,n*2-12,8,tom)
  for a in [-1,1]:
   l(x+(n-6)*a,v,x+n*a,v+7,Color(cor,.56-k*.08),2)
   r(x+n*a-1,v+7,2,65-k*13,Color(cor,.28-k*.045))
  r(x-n+6,v,n*2-12,2,Color(cor,.78-k*.13))
  if livre and not fraco:halo(x,v,n*3,17,cor,.13+.12*sin(t*4.-k))
 for i in 7:
  var largo:=14+i*8
  r(x-largo/2,94+i*3,largo,2,Color("342037"))
  r(x-largo/2,94+i*3,largo,1,Color("b07474"))
 if not livre:
  for k in range(32,118,7):
   r(x-31,k,62,6,Color("311932"))
   r(x-31,k,62,1,Color("805061"))
  sinal_portao(x,70,true,false,false,cor)
 else:
  r(x-28,116,56,2,cor)
  halo(x,116,100,22,cor,.72)

func _draw() -> void:
 if brilho==null:return
 if d.canal.ativo:
  d.canal.desenhar(self)
  return
 if d.campanha:
  caminho_cisterna()
  return
 porto()
 flamingo()
 skyline()
 for q in d.PISOS:
  if q[0]<1460:calcar(q[0],q[1],q[2])
 calcar(1460,1844,118)
 if o+750<1844:return
 ponte(1844,1980)
 calcar(1980,2556,118)
 ponte(2556,2692)
 calcar(2692,2956,118)
 ponte(2956,4330)
 calcar(4330,4670,118)
 portao(1980,d.grade)
 portao(2556,d.grade)
 for i in 2:portao(3050+451*i,0. if d.vencidos[i] else 1.)
 portao(3690,d.trava_mare)
 portao(4330,d.trava_mare)

func moldura() -> void:
 if brilho==null or d.canal.ativo:return
 var cor:=Color("080d1e")
 var top:float=d.altura-108.0/d.j.camera.zoom.y
 for k in range(-1,3):
  var a:=o-fposmod(o*1.15,354)+k*354
  # Cabo de primeiro plano no teto. Os elementos espessos ficam fora dos pés.
  var cabo:=PackedVector2Array()
  for i in 25:
   cabo.append(Vector2(a+i*15,top-2+sin(i*PI/24)*16))
  frente.draw_polyline(cabo,cor,3)
  frente.draw_rect(Rect2(a,top-9,67,13),cor)
  frente.draw_rect(Rect2(a+9,top,5,12),cor)
  frente.draw_rect(Rect2(a+5,top+11,14,4),Color("161a30"))


func chuva() -> void:
 if brilho==null:return
 disco()
 if d.canal.ativo:return
 var rajada:float=d.j.ar.rajada
 var n:=100 if fraco else 365 if d.j.hud.toque else 564
 var rapido:=PackedVector2Array()
 var distante:=PackedVector2Array()
 var metade:float=d.j.janela.metade()
 var topo:float=d.altura-108/d.j.camera.zoom.y
 var baixo:float=d.altura+108/d.j.camera.zoom.y
 for i in n:
  var perto:=i%7==0
  var x:=o+fposmod(i*97.23-rajada*(1.22 if perto else .57)-o*(1.09 if perto else .56),755)-8
  var y:=fposmod(i*83.7+t*((325 if perto else 171)+i%41),581)-192
  if x>o+2*metade+5 or y<topo-15 or y>baixo:continue
  if absf(x-d.h.position.x)<20 and absf(y-d.h.position.y-d.h.faixa+22)<37:continue
  var cauda:=Vector2(-4,14) if perto else Vector2(-1,6)
  var lote:=rapido if perto else distante
  lote.append(Vector2(x,y))
  lote.append(Vector2(x,y)+cauda)
 if not distante.is_empty():garoa.draw_multiline(distante,Color(.64,.87,1,.17),.93)
 if not rapido.is_empty():garoa.draw_multiline(rapido,Color(.64,.87,1,.35),.93)
