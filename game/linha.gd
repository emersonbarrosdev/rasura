extends Node2D
## Distrito da Fase 01 e acesso direto à arena de Véspera.
const Vista:=preload("res://game/ajustes.gd")
const SombraLocal:=preload("res://game/zona_sombra.gd")
const Rua:=preload("res://game/sete_pontes.gd")
const PISO:=118
const BOBINA:=Vector2(1954,PISO-24)
const FIM:=4670
const PISOS:=[[0,350,132],[404,580,108],[580,930,140],[980,1216,128],[1216,1400,94],[1460,FIM,PISO]]
const LAJE:=Rect2(800,82,68,6)
var feedback:=preload("res://game/combate/feedback.gd").new()
const Fase01 := preload("res://game/fase_01/stage_01.gd")
var fase
var pisos := PISOS
var lajes := [LAJE,PASSARELA]
var campanha: bool:
 get: return fase is Fase01 and not (treino or treino_mare or treino_vespera)
const PASSARELA:=Rect2(3070,85,203,7)
var chefe
var patrulha:=[]
var vencidos:=[false,false]
var treino_mare:=false
var treino_vespera:=false
var cisterna
var terminou:=false
var grade:=0.
var trava_mare:=0.
@onready var audio = get_node_or_null("/root/AudioManager")
var asfalto: AudioStreamPlayer
const BASE:=Vector2(64,132)
const CENTRO:=2268.0
const ENTRADA:=1993.
var frente_camera:=0.
var velocidade_camera:=0.
var luz_tempo:=0.
var roda: CanvasLayer
const PONTO:=preload("res://game/ponto_87.gd")
var pontos:Array[PONTO]=[]
var pulso:=preload("res://game/diario.gd").new()
var cidade:=Rua.new()
var j
var h
var onda:=0
var iniciado:=false
var liberado:=false
var acertos:=0
var impactos:=0
var jogando:=0.0
var mortes:=0
var canal:=preload("res://game/galeria_87.gd").new()
var bonus:=0
var vinil:=0.0
var local_disco:=Vector2.ZERO
var raro:=false
var bobina:=false
var marco:=BASE
var retorno:=0.0
var altura:=89.0
var inicio:=BASE
var ensaio:=OS.get_cmdline_user_args().has("--ensaio")
var treino:=false

func _ready() -> void:
 h=j.heroi
 if campanha:h.raros.usar_perfil(get_node("/root/SaveManager"))
 if j.game_hud:
  roda=j.game_hud.weapon_wheel
  j.game_hud.instalar(j)
 marco=inicio
 enquadramento()
 pulso.preparar(j)
 canal.preparar(self)
 add_child(fase)
 add_child(feedback)
 feedback.instalar(self)
 fase.instalar(self)
 for laje in lajes:
  var apoio:=StaticBody2D.new()
  apoio.add_to_group(&"piso_vazado")
  if laje==PASSARELA:apoio.add_to_group(&"corrimao")
  j.mapa.barreira(apoio,laje,true)
 if audio:
  asfalto=audio.rolling_player
 else:
  asfalto=AudioStreamPlayer.new()
  add_child(asfalto)
 j.mapa.barreira(StaticBody2D.new(),Rect2(-16,-120,16,500))
 j.mapa.barreira(StaticBody2D.new(),Rect2(FIM,-120,16,500))
 cidade.d=self
 add_child(cidade)
 # Abrigos antes de cada campo de visão e na chegada à galeria.
 for zona in [[1994,2083,PISO],[2660,2784,PISO],[3116,3232,PISO],[6248,6384,175]]:
  SombraLocal.new().instalar(self,zona[0],zona[1],zona[2])
 var aros: Array = [Vector2(806,19),Vector2(1004,16)] if campanha else [Vector2(380,36),Vector2(954,36),Vector2(1430,18)]
 for p in aros:
  var ponto:=PONTO.new()
  ponto.montar(self,p)
  pontos.append(ponto)
 j.chuva_som.volume_db=-19
 h.reiniciar(inicio)
 h.pose()
 if j.iniciar_cisterna or OS.get_cmdline_user_args().has("--vespera"):praticar_vespera()
 else:fase.retomar()
 j.ar.chuva=1.0
 j.hud.queue_redraw()

func _exit_tree() -> void:
 if is_instance_valid(audio):audio.stop_session()

func enquadramento() -> void:
 frente_camera=maxf(frente_camera,h.position.x)
 if campanha:
  j.camera.zoom=j.camera.normal_zoom
  return
 if j.camera is DynamicCamera:j.camera.use_training_view()
 var u:=smoothstep(1540.,1970.,frente_camera)
 var v:=smoothstep(3020.,3680.,frente_camera)
 var zoom:=minf(lerpf(.55,.58,v),j.janela.area.size.x/650.)
 j.camera.zoom=Vector2.ONE*lerpf(.62,zoom,u)
 altura=(lerpf(130.,103.,u) if j.hud.toque else lerpf(94.,64.,u))-44.*v

func repor(_ponto:Vector2) -> void:
 if canal.ativo:return
 frente_camera=_ponto.x
 velocidade_camera=0.
 if campanha:
  seguir_campanha(true)
  return
 enquadramento()
 var meio:float=j.janela.metade()
 j.janela.avancou=clampf(_ponto.x,meio,FIM-meio)
 Vista.fixar(j.camera,Vector2(j.janela.avancou,altura))

func seguir_campanha(salto:bool) -> void:
 var cam:DynamicCamera=j.camera
 var janela=j.janela
 frente_camera=maxf(frente_camera,h.position.x)
 cam.follow_player(h,frente_camera,janela.area.size,j.hud.toque,salto)
 var centro:=cam.get_screen_center_position()
 janela.avancou=centro.x
 altura=centro.y
 var borda:float=centro.x-janela.metade()+25.0
 if not salto and h.position.x<borda:
  h.position.x=borda
  h.velocity.x=maxf(0,h.velocity.x)

func camera(_dt:float) -> void:
 if campanha:
  seguir_campanha(false)
  return

func limpar() -> void:
 feedback.limpar()
 fase.limpar_curas()
 if cisterna:
  if j.camera is DynamicCamera:j.camera.exit_boss_arena()
  cisterna.fx.limpar()
  cisterna.hide()
  cisterna.queue_free()
  cisterna=null
  cidade.show()
 for alvo in j.inimigos:alvo.queue_free()
 j.inimigos.clear()
 if is_instance_valid(chefe):chefe.queue_free()
 chefe=null
 onda=0
 iniciado=false
 grade=0
 trava_mare=0

func praticar_vespera() -> void:
 var arma:int=h.rua.equipamento
 treino=false
 treino_mare=false
 treino_vespera=true
 recomecar()
 h.rua.equipar(h,arma)
 h.pose()

func praticar(_lutar:bool) -> void:
 if not treino_vespera and not cisterna:return
 var saindo_do_treino:=treino_vespera
 treino_vespera=false
 recomecar(saindo_do_treino)

func recomecar(preservar_posto:=false) -> void:
 roda.fechar()
 h.arsenal.reiniciar()
 fase.reiniciar(not (preservar_posto or treino or treino_mare or treino_vespera))
 fase.visible=not treino_vespera
 limpar()
 liberado=false
 terminou=false
 vencidos=[false,false]
 bobina=false
 canal.limpar()
 canal.premio=false
 canal.visitas=0
 h.meia=false
 h.piso_molhado=false
 bonus=0
 vinil=0
 marco=inicio
 h.limite_queda=226.
 j.mudar("jogo")
 h.equip(h.Mode.SKATE)
 h.vida=h.max_hp
 h.sentido=1
 h.reiniciar(marco)
 pulso.reiniciar()
 jogando=0
 j.congelar=0
 h.pose()
 if treino_vespera:abrir_cisterna(self)
 else:repor(inicio)
 cidade.atualizar()

func abrir_cisterna(setor: Node) -> void:
 roda.fechar()
 feedback.limpar()
 fase.limpar_curas()
 cidade.hide()
 cisterna=preload("res://game/vespera/arena.tscn").instantiate()
 setor.add_child(cisterna)
 if campanha:
  cisterna.chefe.collision_mask=1
  cisterna.chefe.boss_defeated.connect(fase.tentativa.derrotar_chefe,CONNECT_ONE_SHOT)
 if fase is Fase01:fase.entrar_na_arena(cisterna.global_position)
 cisterna.iniciar(j)
 feedback.chefe(cisterna.chefe,"Véspera",cisterna.chefe.max_hp)

func voltar() -> void:
 mortes+=1
 if campanha:
  if fase.tentativa.habilitado:fase.tentativa.fim_da_tentativa(false)
  else:fase.voltar()
  return
 if treino_vespera:
  praticar_vespera()
  return



func contato_comum(id:String) -> void:
 impactos+=1
 # Na campanha a arma já distinguiu o impacto no corpo ou na guarda.
 j.tocar(id,not (campanha and id=="impacto" and audio))
 if id=="impacto":
  acertos+=1
  j.congelar=4 if h.eco else 2

func solo(x:float,y:float) -> float:
 if canal.ativo:return canal.solo(x,y)
 var movel:float=fase.altura(x,y)
 if movel!=INF:return movel
 for laje in lajes:
  if x>=laje.position.x and x<laje.end.x and y<=laje.position.y+1:return laje.position.y
 for t in pisos:
  if x>=t[0] and x<t[1] and y<t[2]+5:return float(t[2])
 return INF

# Nenhum prêmio existe no desenho da sala antes da descoberta.
func disco(extra:bool) -> void:
 vinil=1.18
 local_disco=h.position+Vector2(0,-25)
 raro=extra
 j.ar.coletar(local_disco,"entrada")
 j.tocar("sinal" if extra else "passo")

func carta(id:int) -> void:
 if id in pulso.colecao:return
 disco(false)
 pulso.achar(id)

func sombra() -> void:
 var x:float=h.position.x
 var y:float=h.position.y
 var base:=solo(x,y)
 h.contato_sombra.clear()
 if base==INF:return
 for k in range(-15,16,2):
  var piso:=solo(x+k,y)
  if piso!=INF and absf(piso-base)<5:h.contato_sombra.append(Vector2(k,piso-y))
 h.queue_redraw()

func deslocar(dt:float) -> void:
 h.piso_molhado=true
 h.pagina_87=(h.position.x<77 and jogando<3.6 or terminou) and absf(h.velocity.x)<5
 h.avancar(dt)

func som_rodas() -> void:
 var piso:bool=h.is_on_floor() and h.fim<=0 and canal.transito==0 and fase.sentido==0
 h.skate.update_rolling(piso,absf(h.velocity.x) if h.rua.montado else 0.0,h.cfg.andar,j.modo!="jogo" or j.congelar>0)

func avancar(dt:float) -> void:
 var pausado_skater:bool=(j.modo!="jogo" or j.congelar>0 or canal.transito!=0 or fase.sentido!=0)
 roda.atualizar()
 var menos:bool=j.ar.reduzido or j.ar.sem_faiscas
 h.flash.avancar(menos,dt if j.modo=="jogo" else 0.0)
 feedback.avancar(dt,menos)
 h.congelar_visual(pausado_skater,menos)
 if audio:audio.set_paused(j.modo not in ["jogo","fim"])
 som_rodas()
 if j.game_hud:j.game_hud.layout()
 j.hud.queue_redraw()
 j.chuva_som.stream_paused=j.modo!="jogo"
 if campanha and j.modo=="jogo" and j.congelar==0:fase.tentativa.contar(dt)
 if cisterna:
  if campanha and fase.cortina>0:
   if j.modo=="jogo":
    fase.revelar(dt)
    cisterna.enquadrar(dt)
   return
  cisterna.avancar(dt)
  return
 if j.modo!="jogo":return
 luz_tempo+=dt
 if j.congelar>0:
  # Os clarões usam o mesmo relógio da apresentação, inclusive no hitstop.
  if canal.ativo:canal.bicho.gastar_flash(dt)
  if campanha and fase.oponente:fase.oponente.gastar_flash(dt)
  # O impacto segura as poses e a física dos lutadores. Chuva e câmera continuam.
  if not canal.ativo:camera(dt)
  j.ar.avancar(dt)
  cidade.atualizar()
  h.ler_combate()
  j.congelar-=1
  return
 if fase.em_transicao(dt):return
 if canal.transito!=0:
  canal.transitar(dt)
  return
 vinil=maxf(0,vinil-dt)
 jogando+=dt
 j.ar.avancar(dt)
 if h.fim>0:
  cidade.atualizar()
  h.animar_morte(dt)
  return
 fase.avancar_curas(dt)
 if canal.ativo:
  canal.avancar(dt)
  return
 fase.antes_de_mover(dt)
 if h.fim>0:return
 deslocar(dt)
 fase.depois_de_mover(dt)
 for p in pontos:p.atualizar(h,dt)
 if canal.transito!=0:return
 fase.avancar_setores(dt)
 sombra()
 camera(dt)
 cidade.atualizar()
