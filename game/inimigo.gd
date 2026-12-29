extends CharacterBody2D
## Relógio comum dos adversários. A fase chama avancar_ia no passo de física.
## O tempo de impacto, os menus e a câmera lenta seguem a simulação do Herói.
enum Estado { PATROL, ALERT, CHASE, ATTACK, DEFEND, RETREAT, HITSTUN }
signal mudou_estado(anterior:Estado, atual:Estado)
signal efeito(id:String)
signal health_changed(current_hp: int)
signal damage_taken(amount: int, point: Vector2)
signal defeated(point: Vector2)
const BARRA := preload("res://game/combate/enemy_health_bar.tscn")
var barra: ProgressBar
var ponto_golpe := Vector2.INF
const IMPACTO:=.25
const GUARDA:=1.2
const RECUAR:=.4
const INTERVALO:=.8
const EPS:=.000001
const BRANCO:=preload("res://game/vespera/hit_flash.gdshader")
@export var alcance_visao:=280.
@export var velocidade_retirada:=126.
var tempo_alerta:=.12
var estado_ia:=Estado.PATROL
var instante:=0.
var duracao:=0.
var espera:float:
 get:return maxf(0.,duracao-instante)
var preparando:=false
var consecutivos:=0
var intervalo:=0.
var bloqueios:=0
var defesa_tocada:=0.
var pisca:=0.
var recuo:=0.
var velocidade_impacto:=0.
var sentido:=-1
var vida:=2
var golpe_id:=-1
var escudo:=Node2D.new()
var visao:=RayCast2D.new()
var sinal:=ShaderMaterial.new()
var forma: CollisionShape2D
var limites:=Vector2(-INF,INF)
var origem:=Vector2.ZERO
var patrulha:=24.
var passo_patrulha:=24.
var alvo_visto:=Vector2.ZERO
var direcao_recuo:=0
var reduzido:=false
var sem_luz:=OS.get_cmdline_user_args().has("--sem-faiscas")

func preparar_ia(tamanho:Vector2,centro:Vector2,olho:Vector2,visual:CanvasItem) -> void:
 origem=position
 # O corpo recebe ataques pelo retângulo da pose. Não deve bloquear o salto.
 collision_layer=4
 collision_mask=1
 motion_mode=MOTION_MODE_FLOATING
 if not forma:
  forma=CollisionShape2D.new()
  forma.shape=RectangleShape2D.new()
  forma.shape.size=tamanho
  forma.position=centro
  add_child(forma)
 visao.name="VisaoFrontal"
 visao.position=olho
 visao.enabled=true
 visao.collision_mask=3
 visao.collide_with_areas=false
 visao.hit_from_inside=true
 add_child(visao)
 for grade in get_tree().get_nodes_in_group(&"piso_vazado"):
  if grade.get_world_2d()==get_world_2d():visao.add_exception(grade)
 if not barra:
  barra=BARRA.instantiate()
  barra.position = Vector2(-16,roundf(centro.y-tamanho.y*0.5)-15)
  add_child(barra)
 barra.setup(vida)
 health_changed.connect(barra.update_health)
 if visual.material is ShaderMaterial and visual.material.shader==BRANCO:
  sinal=visual.material
 sinal.shader=BRANCO
 sinal.set_shader_parameter("flash_color",Color.WHITE)
 visual.material=sinal
 # O arco deve permanecer visível mesmo se o Herói encostar nas luvas.
 escudo.name="Guarda"
 escudo.z_as_relative=false
 escudo.z_index=6
 escudo.visible=false
 escudo.draw.connect(desenhar_guarda.bind(centro,maxf(17.,tamanho.y*.5)))
 add_child(escudo)

func caixa_corpo() -> Rect2:
 return Rect2(position+forma.position-forma.shape.size*.5,forma.shape.size)

func alcance_atual(h:CharacterBody2D) -> float:
 if h.agachado:
  for area in get_tree().get_nodes_in_group(&"shadow"):
   if area is Area2D and area.monitoring and area.overlaps_body(h):
    return alcance_visao*.5
 return alcance_visao

func enxerga(h:CharacterBody2D) -> bool:
 var alvo:Vector2=h.global_position+h.forma.position
 var delta:=alvo-visao.global_position
 var alcance:=alcance_atual(h)
 var frente:bool=delta.x*sentido>=0
 visao.target_position=delta.normalized()*alcance if frente else Vector2(sentido*alcance,0)
 if not frente or delta.length()>alcance or h.fim>0:return false
 # O Herói já se moveu neste passo. Uma parede encontrada antes dele corta a visão.
 visao.force_raycast_update()
 if visao.get_collider()!=h:return false
 alvo_visto=h.position
 return true

func transitar(novo:Estado,segundos:=0.) -> void:
 var anterior:=estado_ia
 estado_ia=novo
 escudo.visible=novo==Estado.DEFEND
 duracao=segundos
 instante=0.
 preparando=false
 velocity=Vector2.ZERO
 if novo!=Estado.HITSTUN:recuo=0.
 if novo==Estado.RETREAT:
  direcao_recuo=-sentido
  consecutivos=0
  intervalo=0.
 if novo==Estado.DEFEND:
  consecutivos=0
  intervalo=0.
 if anterior!=novo:mudou_estado.emit(anterior,novo)

func iniciar_ataque(aviso:float) -> void:
 transitar(Estado.ATTACK,aviso)
 preparando=true

func guarda_ativa() -> bool:
 # O segundo impacto tem a reação completa. Um terceiro toque rápido não
 # pode reiniciar o atordoamento indefinidamente antes de erguer a guarda.
 return estado_ia==Estado.DEFEND or (estado_ia==Estado.HITSTUN and consecutivos>=2)

func ferido(dano:int,deslocamento:float) -> void:
 if dano<=0 or vida<=0:return
 vida=maxi(0,vida-dano)
 consecutivos=consecutivos+1 if intervalo>EPS else 1
 intervalo=INTERVALO
 pisca=0.1
 velocidade_impacto=0.
 recuo=deslocamento
 transitar(Estado.HITSTUN,IMPACTO)
 atualizar_flash()
 health_changed.emit(vida)
 damage_taken.emit(dano,ponto_golpe if ponto_golpe.is_finite() else forma.global_position)
 ponto_golpe=Vector2.INF
 if vida==0: defeated.emit(global_position)

func impulso_arma(valor:float) -> void:
 # A FSM mantém a colisão e os limites da arena durante a desaceleração.
 recuo=0.
 velocidade_impacto=valor
 velocity.x=valor

func gastar_flash(dt:float) -> void:
 if pisca<=0:return
 pisca=maxf(0.,pisca-dt)
 atualizar_flash()

func atualizar_flash() -> void:
 sinal.set_shader_parameter("flash_amount",1. if pisca>EPS and not reduzido and not sem_luz else 0.)

func mover(dx:float,dt:float) -> void:
 var destino:=clampf(position.x+dx,limites.x,limites.y)
 velocity.x=(destino-position.x)/dt
 move_and_collide(Vector2(destino-position.x,0))

func patrulhar(dt:float) -> void:
 var fim:=clampf(origem.x+sentido*patrulha,limites.x,limites.y)
 mover(move_toward(position.x,fim,dt*passo_patrulha)-position.x,dt)
 if is_equal_approx(position.x,fim):sentido=-sentido

func procurar(h:CharacterBody2D) -> void:
 if enxerga(h):transitar(Estado.ALERT,tempo_alerta)
 else:transitar(Estado.PATROL)

func avancar_ia(dt:float,h:CharacterBody2D) -> void:
 instante+=dt
 if defesa_tocada>0:
  defesa_tocada=maxf(0.,defesa_tocada-dt)
  escudo.queue_redraw()
 intervalo=maxf(0.,intervalo-dt)
 if intervalo<=EPS:consecutivos=0
 gastar_flash(dt)
 match estado_ia:
  Estado.PATROL:
   if enxerga(h):transitar(Estado.ALERT,tempo_alerta)
   else:patrulhar(dt)
  Estado.ALERT:
   if not enxerga(h):transitar(Estado.PATROL)
   elif espera<=EPS:transitar(Estado.CHASE)
  Estado.CHASE:
   if enxerga(h):perseguir(dt,h)
   else:
    # Não rastrear um alvo que passou por trás ou sumiu na sombra.
    if (h.position.x-position.x)*sentido<0 and absf(alvo_visto.x-position.x)<60:sentido=-sentido
    transitar(Estado.PATROL)
  Estado.ATTACK:
   if preparando:
    if espera<=EPS:
     preparando=false
     instante=0.
     duracao=executar_ataque(h)
   else:
    atacar(dt,h)
    if espera<=EPS:transitar(Estado.RETREAT,RECUAR)
  Estado.HITSTUN:
   if absf(velocidade_impacto)>.01:
    mover(velocidade_impacto*dt,dt)
    velocidade_impacto*=exp(-22.*dt)
   var passo:=recuo-move_toward(recuo,0,dt*maxf(72.,absf(recuo)*13.))
   if passo!=0:mover(passo,dt)
   recuo-=passo
   if espera<=EPS:
    if consecutivos>=2:transitar(Estado.DEFEND,GUARDA)
    else:procurar(h)
  Estado.DEFEND:
   if espera<=EPS:procurar(h)
  Estado.RETREAT:
   mover(direcao_recuo*velocidade_retirada*dt*minf(1.,espera/.1),dt)
   if espera<=EPS:procurar(h)

# As espécies definem a aproximação e a janela em que a arma ou a mordida acerta.
func perseguir(_dt:float,_h:CharacterBody2D) -> void:
 pass

func executar_ataque(_h:CharacterBody2D) -> float:
 return .2

func atacar(_dt:float,_h:CharacterBody2D) -> void:
 pass

func desenhar_guarda(centro:Vector2,raio:float) -> void:
 if vida<=0 or estado_ia!=Estado.DEFEND:return
 var cor:=Color("ffeed2") if defesa_tocada>0 else Color("ff835c")
 var a:=0. if sentido>0 else PI
 var p:=centro+Vector2(sentido*3,0)
 escudo.draw_arc(p,raio,a-.94,a+.94,12,Color("271427"),4.)
 escudo.draw_arc(p,raio,a-.94,a+.94,12,cor,2.)
 for i in [-1,1]:
  var ponto:=(p+Vector2.from_angle(a+.94*i)*raio).round()
  escudo.draw_rect(Rect2(ponto-Vector2(2,2),Vector2(4,4)),cor)
 if defesa_tocada>0 and not reduzido and not sem_luz:
  var brilho:=p+Vector2(raio*sentido,0)
  for i in [-1,0,1]:
   var v:=Vector2(sentido,i).normalized()
   escudo.draw_line(brilho+v*4,brilho+v*(4+defesa_tocada*80),Color("ffecca"),2.)
