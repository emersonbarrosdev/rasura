extends "res://game/inimigo.gd"
## Os três Fagulhas compartilham percepção, guarda e reação com o Bigorna.
const Iscas:=preload("res://game/iscas_87.gd")
const FOLHA:=preload("res://assets/passos/87_fagulha.png")
const COLUNAS:=[[0,443,887,1331,1774],[0,427,887,1331,1774]]
const OLHOS:=[Vector2(141,243),Vector2(585,241),Vector2(1029,243),Vector2(1475,242),Vector2(140,676),Vector2(563,629),Vector2(1024,686),Vector2(1475,695)]
var superficie:=false
var piso := 118.0
var atira:=false
var casa:=0.
var disparo:=Vector2.ZERO
var velocidade:=Vector2.ZERO
var idade:=0.
var morte:=0.
var mordeu:=false
var quadro:=0
var tempo:float:
 get:return morte if vida<=0 else instante
var estado:String:
 get:
  if vida<=0:return "queda"
  match estado_ia:
   Estado.ATTACK:return "aviso" if preparando else "espera" if atira else "bote"
   Estado.DEFEND:return "guarda"
   Estado.RETREAT:return "recuo"
   Estado.HITSTUN:return "ferido"
   _:return "vigiar"

func _ready() -> void:
 vida=30
 z_index=4
 add_to_group(&"enemies")
 texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
 limites=Vector2(casa-156,casa+74) if superficie else Vector2(6244,6979)
 alcance_visao=296. if superficie else 414.
 if not superficie:
  patrulha=76.
  passo_patrulha=62.
 velocidade_retirada=94. if atira else 138.
 preparar_ia(Vector2(28,23),Vector2(0,.5),Vector2.ZERO,self)

func perseguir(dt:float,h:CharacterBody2D) -> void:
 var dx:float=h.position.x-position.x
 var alcance:=144. if atira else 42. if superficie else 34.
 var aproximar:=move_toward(position.x,h.position.x-sentido*alcance,dt*(58. if atira else 99. if superficie else 105.))
 mover(aproximar-position.x,dt)
 if superficie:
  position.y=move_toward(position.y,piso-26+sin(idade*4)*6,dt*87)
  if absf(dx)<alcance+24 and absf(h.position.y-position.y)<52:iniciar_ataque(.6)
 elif h.is_on_floor():
  var altura:float=h.position.y-24
  position.y=move_toward(position.y,altura+sin(idade*5)*3,dt*95)
  if absf(dx)<55 and absf(position.y-altura)<6:iniciar_ataque(.6)

func executar_ataque(_h:CharacterBody2D) -> float:
 mordeu=false
 if atira:
  disparo=position+Vector2(sentido*15,0)
  velocidade=Vector2(sentido*143,0)
  efeito.emit("barra")
  return .09
 return .27

func atacar(dt:float,h:CharacterBody2D) -> void:
 if atira:return
 mover(sentido*dt*173,dt)
 var boca:=Rect2(position+Vector2(sentido*13-9,-9),Vector2(18,17))
 if not mordeu and boca.intersects(h.zona_dano()):
  mordeu=true
  h.ferir()

# A varredura de golpes do skatista resolve o contato com o corpo da criatura.
func is_targetable() -> bool:
 return visible and vida>0

func board_reaction(_direction:int) -> StringName:
 consecutivos=0
 return &"contact"

func receive_shockwave(direction:int) -> void:
 consecutivos=0
 impulso_arma(direction*185.)

func take_hit(amount:int,direction:int,knock:bool) -> void:
 if not is_targetable():return
 var atleta=get_tree().get_first_node_in_group("player")
 if guarda_ativa() and not knock:
  bloqueios+=1
  defesa_tocada=.13
  return
 sentido=-direction
 disparo=Vector2.ZERO
 ponto_golpe=forma.global_position
 if atleta:
  atleta.impacto=ponto_golpe
  atleta.registrar_impacto()
  atleta.efeito.emit("impacto")
 ferido(amount,direction*15.)
 if knock:receive_shockwave(direction)

func avancar(dt:float,h,j) -> void:
 if not visible:return
 reduzido=j.ar.reduzido
 idade+=dt
 quadro=floori(idade*12)%4
 if vida<=0:
  morte+=dt
  pisca=maxf(0.,pisca-dt)
  atualizar_flash()
  position.y+=dt*morte*210
  modulate.a=1.-smoothstep(.14,.55,morte)
  if morte>.55:
   j.tocar("abriu")
   hide()
 elif not superficie and idade<1.25 and estado_ia==Estado.PATROL:
  position.y=128+sin(idade*3)*8
 else:
  avancar_ia(dt,h)
 if vida<=0:quadro=7
 elif estado_ia==Estado.ATTACK:quadro=4 if preparando else 5
 elif estado_ia==Estado.HITSTUN:quadro=6
 elif estado_ia==Estado.DEFEND:quadro=4
 if disparo!=Vector2.ZERO:
  var fim_tiro:=disparo+velocidade*dt
  var raio:=PhysicsRayQueryParameters2D.create(disparo,fim_tiro,1)
  if not get_world_2d().direct_space_state.intersect_ray(raio).is_empty():
   disparo=Vector2.ZERO
  else:disparo=fim_tiro
  if disparo!=Vector2.ZERO and Rect2(disparo-Vector2(5,5),Vector2(10,10)).intersects(h.zona_dano()):
   h.ferir()
   disparo=Vector2.ZERO
  elif absf(disparo.x-casa)>357:disparo=Vector2.ZERO
 queue_redraw()

func _draw() -> void:
 var linha:=int(quadro>=4)
 var i:=quadro%4
 var uv:=Rect2(COLUNAS[linha][i],linha*437,COLUNAS[linha][i+1]-COLUNAS[linha][i],450 if linha else 437)
 var centro:Vector2=OLHOS[quadro]+Vector2(42,15)
 var tinta:=Color.WHITE
 var tipo:=Iscas.Tipo.ECO
 if superficie:tipo=Iscas.Tipo.BRASA if atira else Iscas.Tipo.ARCO
 if estado!="ferido":
  tinta=[Color(.78,1.35,1.18),Color(1.28,.88,1.12),Color(1.55,.67,.36)][tipo]
 if disparo!=Vector2.ZERO:Iscas.projetil(self,disparo-position)
 draw_set_transform(Vector2.ZERO,0,Vector2(-sentido*.107,.107))
 draw_texture_rect_region(FOLHA,Rect2(uv.position-centro,uv.size),uv,tinta)
 draw_set_transform(Vector2.ZERO)
 Iscas.mostrar(self,tipo,reduzido)
