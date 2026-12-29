extends RefCounted
## HUD em sobreposição, histórico sob demanda e álbum local. A luta continua em tempo real.
const CAPA:=preload("res://assets/itens/album_87.png")
const FICHAS:=[
 ["Selo Veloz","Ilha da Garoa","Entrega cartas por dentro dos trovões. Nunca abre um envelope. Nem o que veio do futuro."],
 ["Cabeça Oca","Povoado da Flor","A ninja esconde bilhetes no chapéu. Se alguém descobre o segredo, ela já virou pétalas."],
 ["Maré Baixa","Minas da Ressaca","Forjou um machado com a âncora de casa. Toda vez que erra, descobre um rio."],
 ["Pio da Meia-Noite","Biblioteca do Leste","Aprendeu todos os feitiços da escola. Até hoje ninguém ensinou a virar a página com asas."]
]
const RODAPE:="Por razões de direitos autorais, os nomes verdadeiros foram preservados."
var colecao:Array[int]=[]
var atual:=0
var achado:=Vector2.INF
var area_carta:=Rect2()
const F:=preload("res://assets/fontes/Jersey10-Regular.ttf")
const I:=preload("res://game/simbolos_87.gd")
const NEVE:=I.OSSO
const CEREJA:=I.ROSA
const CINZA:=Color("d3b5ac")
var hist:Array[String]=[]
var leitura:=false
var pagina:=0
var carta:=-1.0
var verso:=false
var ampliada:=false
var diretor:=preload("res://game/assuntos.gd").new()
var guardado:=false
var j
var arquivo:="user://rasura_album_87.cfg"
var recolhidas:=0

func preparar(cena) -> void:
 j=cena
 if j.grava:
  var cfg:=ConfigFile.new()
  if cfg.load(arquivo)==OK:
   for id in FICHAS.size():
    if cfg.get_value("album","carta_%d"%id,false) or (id==0 and cfg.get_value("album","selma",false)):colecao.append(id)
   guardado=not colecao.is_empty()
   if guardado:atual=colecao[0]
 hist.append("1987   /   Sete Pontes")
 diretor.notar("livro")

func reiniciar() -> void:
 diretor=preload("res://game/assuntos.gd").new()
 diretor.notar("livro")
 hist.clear()
 hist.append("1987   /   Sete Pontes")
 pagina=0
 achado=Vector2.INF
 leitura=false
 ampliada=false
 carta=-1

func achar(id:=0) -> void:
 if id<0 or id>=FICHAS.size() or id in colecao:return
 atual=id
 colecao.append(id)
 leitura=false
 guardado=true
 recolhidas+=1
 carta=0.0
 verso=false
 ampliada=false
 achado=j.heroi.position
 hist.append("Carta   ·   "+FICHAS[id][0])
 j.tocar("sinal")
 if not j.grava: return
 var cfg:=ConfigFile.new()
 for numero in colecao:cfg.set_value("album","carta_%d"%numero,true)
 if cfg.save(arquivo+".tmp")!=OK or DirAccess.rename_absolute(arquivo+".tmp",arquivo)!=OK:
  hist.append("Falha ao salvar carta")

func contar(dt:float,perigo:bool,repouso:bool) -> void:
 if carta>=0 and not ampliada:
  var fase:=carta
  carta+=dt
  if fase<2.0 and carta>=2.0: verso=true
  if carta>=5.7: carta=-1
 if carta<0 and achado.is_finite():
  if j.heroi.position.distance_to(achado)<54:diretor.notar("cartao")
  achado=Vector2.INF
 var frase:=diretor.decidir(dt,perigo or leitura or carta>=0,repouso)
 if not frase.is_empty():
  hist.append(frase)
  j.heroi.dialogando=1.05
  pagina=0

func album() -> void:
 if not guardado: return
 leitura=false
 if carta<0:
  atual=colecao[0]
  carta=0
  ampliada=true
  verso=false
 elif not verso:
  ampliada=true
  verso=true
 elif colecao.find(atual)<colecao.size()-1:
  atual=colecao[colecao.find(atual)+1]
  ampliada=true
  verso=false
 else:
  carta=-1
  ampliada=false

func rolar(delta:int) -> void:
 leitura=true
 pagina=clampi(pagina+delta,0,maxi(0,hist.size()-1))

func entrada(ui,e:InputEvent) -> bool:
 if e is InputEventKey and e.echo:return true
 if not ui.toque and (e is InputEventScreenTouch or e is InputEventScreenDrag):return true
 if j.modo=="jogo" and ((e is InputEventScreenTouch and e.pressed and not e.canceled) or (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT)):
  return pressionou(ui,e.position,e.index if e is InputEventScreenTouch else -1)
 if e.is_action_pressed("chat"):
  leitura=not leitura
  pagina=0
  if carta>=0: carta=-1; ampliada=false
  return true
 if e is InputEventMouseButton and e.pressed:
  if e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
   rolar(1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else -1)
   return true
 if e is InputEventKey and e.pressed:
  if e.keycode==KEY_F9:
   j.distrito.praticar_vespera()
   return true
  if e.keycode==KEY_F6 and j.distrito.cisterna:
   j.distrito.praticar(false)
   return true
  if e.keycode==KEY_B:
   album()
   return true
  if e.keycode in [KEY_PAGEUP,KEY_PAGEDOWN]:
   rolar(1 if e.keycode==KEY_PAGEUP else -1)
   return true
  if e.keycode==KEY_BACKSPACE and j.modo in ["fim","pausa"]:
   j.distrito.recomecar()
   return true
 if e.is_action_pressed("usar"):
  if j.modo=="fim": j.distrito.recomecar()
  elif j.modo=="pausa": j.mudar("jogo")
  elif not j.distrito.fase.bancada.overlaps_body(j.heroi): album()
  return true
 if j.modo!="jogo" and (e is InputEventMouseButton or e is InputEventScreenTouch) and e.pressed:
  if j.modo=="fim": j.distrito.recomecar()
  elif faixa_cisterna().has_point(e.position):
   if j.distrito.cisterna:j.distrito.praticar(false)
   else:j.distrito.praticar_vespera()
  elif na_faixa_reinicio(ui,e.position): j.distrito.recomecar()
  else: j.mudar("jogo")
  return true
 if j.modo!="jogo" and not (e.is_action_pressed("pausar") or e is InputEventKey and e.keycode in [KEY_H,KEY_M,KEY_F11]): return true
 return false

func faixa_cisterna() -> Rect2:
 return Rect2(j.janela.area.get_center()+Vector2(-77,49),Vector2(154,21))

func na_faixa_reinicio(ui,pos:Vector2) -> bool:
 var centro_tela:Vector2=j.janela.area.get_center()
 return ui.toque and Rect2(centro_tela+Vector2(-71,14),Vector2(142,28)).has_point(pos)

func pressionou(ui,p:Vector2,id:int) -> bool:
 var pos:Vector2=p-j.janela.seguro.position
 if carta>=0 and area_carta.has_point(p):
  album()
  return true
 if j.game_hud and Rect2(5,5,123,34).has_point(pos):
  if guardado and pos.x>=106:album()
  else:leitura=not leitura;pagina=0
  return true
 if pos.y<=24 and pos.x>=0 and pos.x<(88 if ui.toque else 79):
  if guardado and pos.x>=59:album()
  else:leitura=not leitura;pagina=0
  return true
 if leitura and pos.y<(120 if ui.toque else 140) and pos.x<101:
  rolar(1 if pagina<hist.size()-1 else -pagina)
  return true
 if id<0 or not ui.toque:return true
 for i in 3:
  if _atalho(i).grow(4).has_point(p):
   match i:
    0: j.alternar_som()
    1: j.ar.reduzido=not j.ar.reduzido
    2: j.pausar()
   return true
 return false

func _atalho(i:int) -> Rect2:
 var area:Rect2=j.janela.seguro
 return Rect2(area.end.x-108+i*36,area.position.y+7,29,15)

func letra(u,s:String,x:float,y:float,tam:int=12,cor:=NEVE,w:=84) -> void:
 u.draw_string(F,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,w,tam,cor)

func caixa(u,x:float,y:float,w:float,h:float,c:Color) -> void:
 u.draw_rect(Rect2(x,y,w,h),c)

func texto(u,s:String,x:int,y:int,w:int,tam:int,limite:int,cor:=NEVE) -> int:
 var linha:=""
 for palavra in s.split(" "):
  var teste:=linha+" "+palavra if not linha.is_empty() else palavra
  if F.get_string_size(teste,HORIZONTAL_ALIGNMENT_LEFT,-1,tam).x>w:
   letra(u,linha,x,y,tam,cor,w)
   y+=tam
   if y>limite:return y
   linha=palavra
  else:linha=teste
 letra(u,linha,x,y,tam,cor,w)
 return y+tam

func ficha(u) -> void:
 var a:Rect2=j.janela.seguro
 var p:Vector2=j.janela.projetar(j.heroi.position)
 var y:=a.position.y+25
 var altura:=a.size.y*.62-32 if u.toque else a.size.y-39
 var esc:=minf(.81 if ampliada else .62,altura/171.0)
 var x:=a.end.x-98*esc-6 if p.x<a.get_center().x else a.position.x+6
 area_carta=Rect2(x,y,98*esc,171*esc)
 u.draw_set_transform(Vector2(x,y),0,Vector2.ONE*esc)
 var dados:Array=FICHAS[atual]
 var cor:Color=[CEREJA,Color("ff6492"),I.LUME,NEVE][atual]
 caixa(u,2,3,98,171,Color("06070790"))
 caixa(u,0,0,98,171,cor)
 caixa(u,1,1,96,169,I.CARVAO)
 letra(u,"RASURA   /   0%d"%(atual+1),6,12,11,cor)
 for i in FICHAS.size():caixa(u,72+i*5,7,3,4,cor if i in colecao else I.VINHO)
 if not verso:
  u.draw_texture_rect_region(CAPA,Rect2(4,16,90,111),Rect2(384*atual+3,139,378,466))
  letra(u,dados[0],6,141,13,NEVE,89)
  texto(u,RODAPE,6,150,89,7,166,CINZA)
 else:
  caixa(u,5,17,88,1,cor)
  letra(u,dados[0],6,35,13,NEVE,89)
  texto(u,dados[1],6,48,89,10,58,cor)
  texto(u,dados[2],6,71,86,11,146)
  var proxima:=colecao.find(atual)<colecao.size()-1
  letra(u,("Toque" if u.toque else "B")+"   "+("Próxima" if proxima else "Fechar"),6,164,10,cor)
 u.draw_set_transform(Vector2.ZERO)

func chapa(u,r:Rect2,cor:Color) -> void:
 var x:=r.position.x
 var y:=r.position.y
 var w:=r.size.x
 var h:=r.size.y
 caixa(u,x,y+2,w,h-4,Color("140e18f5"))
 caixa(u,x+1,y+1,w-2,1,Color("140e18f5"))
 caixa(u,x+1,y+h-2,w-2,1,Color("140e18f5"))
 caixa(u,x+2,y,w-4,1,Color("653444"))
 caixa(u,x+2,y+h-1,w-4,1,Color("311925"))
 caixa(u,x+2,y,mini(12,w*.24),1,cor)

func traco(u,x:float,y:float,w:float,cor:Color) -> void:
 if w<=0:return
 caixa(u,x+1,y,w,2,cor)
 caixa(u,x,y+2,w,2,cor)
 caixa(u,x+1,y,w,1,cor.lightened(.32))

func status(u,d,h,a:Rect2) -> void:
 if j.game_hud:
  if guardado:
   chapa(u,Rect2(109,6,19,15),I.LUME)
   I.pintar(u,"album",Vector2(110,7),12)
   letra(u,str(colecao.size()),122,16,8,NEVE,5)
  if d.bonus>0 and not leitura:
   chapa(u,Rect2(109,22,18,13),I.LUME)
   letra(u,"+1",113,32,9,I.LUME,12)
  if not leitura and (h.arsenal.restante>0 or h.sem_carga>0):
   var msg:String=h.arsenal.aviso if h.arsenal.restante>0 else "SEM CARGA"
   var w:=ceili(F.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,9).x)+10
   chapa(u,Rect2(6,39,w,12),I.LUME)
   letra(u,msg,10,48,9,NEVE,w-6)
  return
 # Duas linhas finas. Vida em quatro segmentos, especial em três.
 chapa(u,Rect2(6,6,53,14),CEREJA)
 I.pintar(u,I.ARMAS[h.rua.equipamento],Vector2(7,6),13)
 caixa(u,21,8,1,10,I.VINHO)
 for i in 4:
  var x:=24+i*8
  traco(u,x,9,7,I.VINHO)
  if i<h.vida:
   var cor:=Color("ff754e") if h.vida<=1 else CEREJA
   if h.ferida>.51 and not j.ar.reduzido:cor=NEVE
   traco(u,x,9,3 if h.meia and i==h.vida-1 else 7,cor)
 for i in 3:
  var cor:=I.LUME if i<h.energia else Color("53313d")
  if h.sem_carga>.36 and not j.ar.reduzido:cor=CEREJA
  caixa(u,24+i*11,15,9,2,cor)
 if h.energia==3:caixa(u,24,15,31,1,NEVE)
 if guardado:
  chapa(u,Rect2(61,6,18,14),I.LUME)
  I.pintar(u,"album",Vector2(61,7),12)
  letra(u,str(colecao.size()),73,16,8,NEVE,5)
 # A barra da prancha permanece visível mesmo com outra arma na mão.
 var integridade:int=h.skate.current_durability
 caixa(u,8,20,49,2,I.VINHO)
 caixa(u,8,20,roundi(49*integridade/h.skate.max_durability),2,CEREJA if integridade<=25 else I.LUME)
 var fita:=81 if guardado else 61
 chapa(u,Rect2(fita,6,21,14),I.LUME)
 caixa(u,fita+3,10,9,6,I.OSSO)
 caixa(u,fita+4,11,7,3,I.VINHO)
 for x in [5,9]:caixa(u,fita+x,12,1,1,I.LUME)
 caixa(u,fita+5,15,5,1,CEREJA)
 letra(u,str(h.raros.ids.size()),fita+14,16,9,NEVE,7)
 if h.arsenal.restante>0 or h.troca>0 or h.sem_carga>0:
  var aviso:String="SEM CARGA" if h.sem_carga>0 else h.arsenal.nome(h.rua.equipamento)
  if h.arsenal.restante>0:aviso=h.arsenal.aviso
  var largura:=ceili(F.get_string_size(aviso,HORIZONTAL_ALIGNMENT_LEFT,-1,9).x)+10
  chapa(u,Rect2(6,23,largura,12),I.LUME)
  letra(u,aviso,10,32,9,NEVE,largura-6)
 if d.bonus>0 and not leitura:
  var x:=fita+23
  chapa(u,Rect2(x,6,16,14),I.LUME)
  letra(u,"+1",x+3,16,9,I.LUME,12)

func falas(u,t,a:Rect2,h) -> void:
 if leitura:
  var y:=59 if j.game_hud else 43
  var limite:=111 if u.toque else 131
  chapa(u,Rect2(6,y-20,95,limite-y+27),CEREJA)
  letra(u,"MEMÓRIA",11,y-9,9,I.LUME)
  for i in range(hist.size()-1-pagina,-1,-1):
   if y>limite:break
   y=texto(u,hist[i],11,y,85,9,limite)+4
  return
 if diretor.exibindo<=0 or carta>=0 or j.modo!="jogo":return
 var p:Vector2=t.projetar(h.position+Vector2(0,h.faixa-51))-a.position
 var largura:=94
 var linhas:=1
 var trecho:=""
 for palavra in diretor.atual.split(" "):
  var teste:=trecho+" "+palavra if trecho!="" else palavra
  if F.get_string_size(teste,HORIZONTAL_ALIGNMENT_LEFT,-1,9).x>largura-9:
   linhas+=1
   trecho=palavra
  else:trecho=teste
 var altura:=6+linhas*9
 var x:=clampi(roundi(p.x)-36,5,roundi(a.size.x)-largura-4)
 var y:=maxi(53 if j.game_hud and (h.arsenal.restante>0 or h.sem_carga>0) else 39 if j.game_hud else 24,roundi(p.y)-altura-6)
 chapa(u,Rect2(x,y,largura,altura),I.LUME)
 var ponta:=clampf(p.x,x+5,x+largura-9)
 for i in 3:caixa(u,ponta+i,y+altura+i,6-i*2,1,I.LUME)
 texto(u,diretor.atual,x+5,y+10,largura-9,9,y+altura-1)

func centro(u,s:String,x:float,y:float,w:float,tam:int,cor:Color) -> void:
 u.draw_string(F,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_CENTER,w,tam,cor)

func painel(u,t) -> void:
 var fim:bool=j.modo=="fim"
 var w:=141 if fim or u.toque else 164
 var altura:=60 if fim else 83 if u.toque else 90
 var x:=roundi(t.area.get_center().x-w/2.)
 var y:=roundi(t.area.get_center().y-altura/2.)
 u.draw_rect(t.area,Color("0b06134d"))
 chapa(u,Rect2(x,y,w,altura),CEREJA)
 centro(u,("VÉSPERA CAIU" if j.distrito.cisterna else "PRÓXIMA PARADA") if fim else "PAUSA",x,y+15,w,13,NEVE)
 caixa(u,x+8,y+20,w-16,1,I.VINHO)
 if fim:
  centro(u,"A cisterna voltou ao silêncio." if j.distrito.cisterna else "O fragmento aponta para casa.",x,y+33,w,10,NEVE)
  centro(u,"Toque para repetir" if u.toque else "ENTER   Jogar de novo",x,y+50,w,10,I.LUME)
  return
 var faixa:=faixa_cisterna()
 chapa(u,faixa,I.LUME)
 var rotulo:="Voltar ao início do cais" if j.distrito.cisterna else "Treino Véspera  •  reinicia a fase"
 if not u.toque:rotulo=("F6   " if j.distrito.cisterna else "F9   ")+rotulo
 centro(u,rotulo,faixa.position.x,faixa.position.y+14,faixa.size.x,9,NEVE)
 if u.toque:
  centro(u,"Toque para voltar",x,y+35,w,11,NEVE)
  centro(u,"Toque na roda e escolha ou arraste",x,y+48,w,9,CINZA)
  caixa(u,x+8,y+55,w-16,1,I.VINHO)
  centro(u,"Recomeçar",x,y+72,w,11,I.LUME)
  return
 var teclas:=["J","L","K/X","F","Tab/R","C","Q","ESPAÇO"]
 var acoes:=["Soco","Chute","Esquivar","Skate","Roda","Especial","Trocar","Pular"]
 for i in 8:
  var cx:=x+9+(i%2)*74
  var cy:=y+31+(i/2)*10
  letra(u,teclas[i],cx,cy,9,I.LUME,28)
  letra(u,acoes[i],cx+28,cy,9,NEVE,42)
 caixa(u,x+8,y+66,w-16,1,I.VINHO)
 centro(u,"T falas    B álbum    Shift correr    S abaixar",x,y+76,w,8,CINZA)
 if j.distrito.ensaio:centro(u,"F6 voltar ao cais      F9 treinar Véspera",x,y+85,w,8,I.LUME)

func pintar(u) -> void:
 var t=j.janela
 var a:Rect2=t.seguro
 u.draw_set_transform(a.position)
 status(u,j.distrito,j.heroi,a)
 falas(u,t,a,j.heroi)
 u.draw_set_transform(Vector2.ZERO)
 if u.toque and j.modo=="jogo":
  var nomes:=["MUDO" if j.mudo else "SOM","LUZ","II"]
  for i in 3:
   var r:=_atalho(i)
   chapa(u,r,I.VINHO)
   centro(u,nomes[i],r.position.x,r.position.y+11,r.size.x,9,I.LUME if i==1 and j.ar.reduzido else I.OSSO)
 if carta>=0 and j.modo=="jogo" and not leitura:ficha(u)
 var fade:=maxf(j.distrito.canal.cortina,j.distrito.fase.cortina)
 if fade>0:u.draw_rect(t.area,Color(.008,.035,.041,fade))
 if j.modo in ["pausa","fim"]:painel(u,t)
