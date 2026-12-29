class_name CommonEnemy
extends "res://game/inimigo.gd"
## Briguento do Cais. O Distrito avança os encontros da campanha.
## Ao arrastar a cena para outra fase, deixe manual desligado para usar a física normal.
signal drop_requested(point: Vector2, scene: PackedScene)

# Os dois nomes de reação compartilham o mesmo relógio e os sinais da IA base.
enum State { PATROL = Estado.PATROL, CHASE = Estado.CHASE, ATTACK = Estado.ATTACK,
    DEFEND = Estado.DEFEND, RETREAT = Estado.RETREAT, HURT = Estado.HITSTUN }
const Iscas := preload("res://game/iscas_87.gd")
const AVISO := 0.20
const ATIVO := 0.12
const RECUPERAR := 0.20
const GUARDA_RAPIDA := 0.45
# Um ciclo do soco inglês (0,06 + 0,065 + 0,15 s). Antes disso, a mordida
# zerava a sequência dois quadros antes de chegar o segundo soco.
const REACAO_FRONTAL := 0.275

@export_group("Atributos")
@export_range(1,999) var max_hp := 45
@export var move_speed := 115.0
@export var chase_speed := 175.0
@export var gravity := 980.0
@export var attack_damage := 1
@export_group("Distâncias de IA")
@export var detection_range := 280.0
@export var attack_range := 32.0
@export var backstep_speed := 260.0
@export var backstep_jump := 210.0
@export var backstep_time := 0.35
@export var atira := false
@export_group("Chances e drops")
@export_range(0.0,1.0) var block_chance := 0.35
@export_range(0.0,1.0) var health_drop_chance := 0.25
@export var health_pickup_scene: PackedScene
@export var damage_popup_scene: PackedScene
@export var manual := false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var rastro: GhostTrail = $GhostTrail
@onready var health_bar: EnemyHealthBar = $EnemyHealthBar
@onready var floor_check: RayCast2D = $FloorCheck
@onready var attack_area: Area2D = $AttackArea
@onready var attack_collision: CollisionShape2D = $AttackArea/CollisionShape2D
@onready var hit_particles: GPUParticles2D = $HitParticles

var current_hp: int:
    get: return vida
var current_state: State:
    get: return int(estado_ia) as State
var facing_dir: int:
    get: return sentido
var state_timer: float:
    get: return espera
var is_blocking: bool:
    get: return estado_ia == Estado.DEFEND
var consecutive_hits: int:
    get: return consecutivos
var player: Node2D
var ultimo_bloqueio := false
var sorteio := RandomNumberGenerator.new()
var decisoes := RandomNumberGenerator.new()
var idade := 0.0
var morte := 0.0
var mordeu := false
var rompe := false
var lancando := false
var disparo := Vector2.INF
var velocidade := Vector2.ZERO
var escala_base: Vector2
var deformacao: Tween
var tempo: float:
    get: return instante*0.60/AVISO
var estado: String:
    get:
        if vida <= 0: return "queda"
        if estado_ia == Estado.HITSTUN: return "ferido"
        if estado_ia == Estado.ATTACK:
            if preparando: return "aviso"
            if not attack_collision.disabled: return "bote"
        return "vigiar"

func _ready() -> void:
    rastro.target_sprite = sprite
    forma = $CollisionShape2D
    barra = health_bar
    escala_base = sprite.scale
    vida = max_hp
    preparar_ia(forma.shape.size,forma.position,Vector2(0,-22),sprite)
    motion_mode = MOTION_MODE_GROUNDED
    attack_area.body_entered.connect(_on_attack_area_entered)
    set_physics_process(not manual)
    if manual: desativar()
    else: ativar(get_tree().get_first_node_in_group(&"player"))

func desativar() -> void:
    rastro.limpar()
    hide()
    collision_layer = 0
    attack_collision.disabled = true
    visao.enabled = false
    floor_check.enabled = false
    hit_particles.emitting = false
    disparo = Vector2.INF
    position = origem
    player = null

func ativar(alvo: Node2D) -> void:
    rastro.limpar()
    player = alvo
    position = origem
    collision_layer = 4
    visao.enabled = true
    floor_check.enabled = true
    attack_collision.disabled = true
    disparo = Vector2.INF
    idade = 0
    morte = 0
    vida = max_hp
    bloqueios = 0
    consecutivos = 0
    intervalo = 0
    defesa_tocada = 0
    pisca = 0
    golpe_id = -1
    rompe = false
    ultimo_bloqueio = false
    atualizar_flash()
    barra.setup(vida)
    modulate = Color.WHITE
    if deformacao:
        deformacao.kill()
        deformacao = null
    sprite.scale = escala_base
    _virar(-1)
    transitar(Estado.PATROL)
    _pose()
    show()

func _physics_process(delta: float) -> void:
    if not is_instance_valid(player):
        player = get_tree().get_first_node_in_group(&"player")
    _passo(delta)

func avancar(dt: float, h: CharacterBody2D, j: Node) -> void:
    reduzido = j.ar.reduzido or j.ar.sem_faiscas
    hit_particles.visible = not reduzido
    _passo(dt)

## Mesmo contrato de alvo dos bonecos do treino, preservando IA e drops do cais.
signal struck(damage: int, down: bool)
var hp: int:
    get: return vida

func is_targetable() -> bool:
    return visible and vida > 0 and collision_layer == 4

func board_reaction(_direction: int) -> StringName:
    quebrar_guarda()
    return &"contact"

func receive_shockwave(direction: int) -> void:
    quebrar_guarda()
    velocity.x = direction * 185

func take_hit(amount: int, direction: int, knock: bool) -> void:
    if not is_targetable() or not is_instance_valid(player): return
    ponto_golpe = global_position + Vector2(-direction*8,-22)
    player.impacto = ponto_golpe
    if knock: quebrar_guarda()
    take_damage(amount, player.global_position)
    if not ultimo_bloqueio:
        player.registrar_impacto()
        if knock and vida > 0:
            var reforco := 1.3 if player.attack == &"bat_swing" and player.taco_reforcado else 1.0
            velocity = Vector2(direction*185*reforco,-90)
        struck.emit(amount,knock)
        efeito.emit("impacto")
    var audio = get_node_or_null("/root/AudioManager")
    if audio: audio.play_hit(self)

func _virar(lado: int) -> void:
    if lado == 0: return
    sentido = lado
    # A folha do Briguento foi desenhada olhando para a esquerda.
    sprite.flip_h = sentido > 0
    attack_area.position.x = absf(attack_area.position.x)*sentido
    floor_check.position.x = absf(floor_check.position.x)*sentido
    escudo.queue_redraw()

func _tem_piso(lado: int) -> bool:
    # O recuo consulta o lado de trás sem virar a boca nem o escudo.
    var frente := floor_check.position.x
    floor_check.position.x = absf(frente)*lado
    floor_check.force_raycast_update()
    var apoio := floor_check.is_colliding()
    floor_check.position.x = frente
    return apoio

func _ve_jogador() -> bool:
    if not is_instance_valid(player): return false
    alcance_visao = detection_range
    if player is CharacterBody2D and player.has_method("zona_dano"):
        return enxerga(player)
    var delta := player.global_position - global_position
    return delta.x*sentido >= 0 and delta.length() <= detection_range

func _passo(dt: float) -> void:
    idade += dt
    gastar_flash(dt)
    if vida <= 0:
        morte += dt
        modulate.a = 1.0-smoothstep(0.08,0.36,morte)
        _pose()
        if morte >= 0.36:
            efeito.emit("abriu")
            if manual: desativar()
            else: queue_free()
        return
    instante += dt
    intervalo = maxf(0,intervalo-dt)
    if intervalo <= EPS: consecutivos = 0
    if defesa_tocada > 0:
        defesa_tocada = maxf(0,defesa_tocada-dt)
        escudo.queue_redraw()
    var delta := player.global_position-global_position if is_instance_valid(player) else Vector2.INF
    var distancia := delta.length()
    match estado_ia:
        Estado.PATROL:
            if _ve_jogador():
                transitar(Estado.CHASE)
            else:
                var borda := position.x + sentido*move_speed*dt
                if is_on_wall() or borda < limites.x or borda > limites.y or not _tem_piso(sentido):
                    _virar(-sentido)
                velocity.x = sentido*move_speed
        Estado.CHASE:
            _process_chase(distancia)
        Estado.ATTACK:
            _ataque()
        Estado.DEFEND:
            velocity.x = move_toward(velocity.x,0.0,900*dt)
            if espera <= EPS: transitar(Estado.CHASE)
        Estado.RETREAT:
            # A direção do salto fica fixa mesmo se o Herói atravessar o inimigo.
            if espera <= EPS: velocity.x = 0.0
        Estado.HITSTUN:
            if absf(velocidade_impacto) > 0.01:
                velocity.x = velocidade_impacto
                velocidade_impacto *= exp(-22.0*dt)
            else:
                velocity.x = move_toward(velocity.x,0.0,700*dt)
            if espera <= EPS: transitar(Estado.CHASE)
    if velocity.x != 0 and not _tem_piso(int(signf(velocity.x))): velocity.x = 0
    velocity.x = clampf(velocity.x,(limites.x-position.x)/dt,(limites.y-position.x)/dt)
    velocity.y += gravity*dt
    move_and_slide()
    if estado_ia == Estado.RETREAT and is_on_floor() and espera <= EPS:
        transitar(Estado.CHASE)
    if disparo.is_finite(): _projetil(dt)
    if deformacao and not deformacao.custom_step(dt): deformacao = null
    _pose()
    if reduzido or sem_luz:
        if not rastro.copias.is_empty(): rastro.limpar()
    else:
        rastro.is_emitting = estado_ia == Estado.RETREAT and not is_on_floor() and absf(velocity.x)>1.0
        rastro.avancar(dt)

func _trigger_backstep() -> void:
    if is_instance_valid(player):
        _virar(int(signf(player.global_position.x-global_position.x)))
    transitar(Estado.RETREAT,backstep_time)
    _deformar(Vector2(1.2,0.8))
    velocity = Vector2(-sentido*backstep_speed,-backstep_jump)

func _process_chase(dist: float) -> void:
    if dist > detection_range*1.35:
        transitar(Estado.PATROL)
        return
    var delta := player.global_position-global_position
    _virar(int(signf(delta.x)))
    if dist <= attack_range:
        _perform_attack()
    elif dist <= detection_range and not _ve_jogador():
        transitar(Estado.PATROL)
    # Brasa tem um único projétil. Enquanto ele viaja, continue se aproximando.
    elif atira and not disparo.is_finite() and dist <= 148 and absf(delta.y) < 26:
        _perform_attack(true)
    else:
        # _passo confere a borda no sentido do movimento antes de move_and_slide.
        velocity.x = sentido*chase_speed

func _perform_attack(a_distancia := false) -> void:
    consecutivos = 0
    intervalo = 0
    lancando = a_distancia
    mordeu = false
    iniciar_ataque(AVISO+ATIVO+RECUPERAR)
    _deformar(Vector2(0.8,1.2))

# Toda a janela fica no relógio do encontro. Um golpe interrompido não
# deixa timers pendurados que possam ativar a mordida da próxima tentativa.
func _ataque() -> void:
    if preparando and instante+EPS >= AVISO:
        preparando = false
        _deformar(Vector2(1.25,0.8))
        if lancando:
            disparo = global_position+Vector2(sentido*16,-22)
            velocidade = Vector2(sentido*143,0)
            efeito.emit("barra")
        else:
            attack_collision.disabled = false
    if instante+EPS >= AVISO+ATIVO:
        attack_collision.disabled = true
    elif not attack_collision.disabled and not mordeu and is_instance_valid(player):
        # Conferir o contato da pose atual, inclusive no primeiro passo da área.
        var boca := (attack_collision.global_transform*attack_collision.shape.get_rect()).abs()
        if player.has_method("zona_dano"):
            if boca.intersects(player.zona_dano()): _morder(player)
        elif attack_area.overlaps_body(player): _morder(player)
    if espera <= EPS:
        if decisoes.randf() < 0.45: _trigger_backstep()
        else: transitar(Estado.CHASE)

func _on_attack_area_entered(body: Node2D) -> void:
    # Na campanha o sensor é consultado pelo Distrito, que também controla a pausa.
    if not manual and not attack_collision.disabled and estado_ia == Estado.ATTACK:
        _morder(body)

func _morder(body: Node2D) -> void:
    if mordeu or vida <= 0 or not body.is_in_group(&"player") or not body.has_method("take_damage"): return
    mordeu = true
    body.take_damage(attack_damage,global_position)

func _projetil(dt: float) -> void:
    var fim := disparo+velocidade*dt
    var raio := PhysicsRayQueryParameters2D.create(disparo,fim,1)
    if absf(fim.x-origem.x)>357 or not get_world_2d().direct_space_state.intersect_ray(raio).is_empty():
        disparo = Vector2.INF
        return
    disparo = fim
    if not is_instance_valid(player): return
    var alvo := Rect2(player.global_position-Vector2(7,33),Vector2(14,33))
    if player.has_method("zona_dano"): alvo = player.zona_dano()
    if Rect2(disparo-Vector2(5,5),Vector2(10,10)).intersects(alvo):
        if player.has_method("take_damage"): player.take_damage(attack_damage,global_position)
        disparo = Vector2.INF

func _start_defend(duration: float) -> void:
    transitar(Estado.DEFEND,duration)
    escudo.queue_redraw()

func guarda_ativa() -> bool:
    # Na cisterna a reação de dano nunca protege por si só.
    return is_blocking

func quebrar_guarda() -> void:
    # O taco e o arremesso do skate atravessam a defesa neste contato.
    rompe = true

func take_damage(amount: int, source_pos := Vector2.INF) -> void:
    if vida <= 0 or amount <= 0 or not visible:
        rompe = false
        return
    var lado := sentido if not source_pos.is_finite() else int(signf(source_pos.x-global_position.x))
    var frontal := lado == sentido
    ultimo_bloqueio = guarda_ativa() and frontal and not rompe
    if not frontal or (rompe and is_blocking):
        consecutivos = 0
        intervalo = 0
    rompe = false
    if ultimo_bloqueio:
        amount = maxi(1,floori(amount*0.25))
        bloqueios += 1
        defesa_tocada = 0.13
        escudo.queue_redraw()
        velocity.x = -sentido*160.0
    else:
        # Invalide a janela imediatamente, mesmo se o contato veio de body_entered.
        if not attack_collision.disabled: attack_collision.set_deferred("disabled",true)
        disparo = Vector2.INF
        if frontal:
            consecutivos += 1
            intervalo = INTERVALO
        transitar(Estado.HITSTUN,REACAO_FRONTAL if frontal else 0.22)
        velocidade_impacto = 0
        velocity.x = -lado*minf(155,65+amount*3)
        if deformacao:
            deformacao.kill()
            deformacao = null
        sprite.scale = escala_base
    vida = maxi(0,vida-amount)
    # Os dois golpes entram por inteiro. Bloquear nunca renova o prazo da guarda.
    if vida > 0 and frontal and not ultimo_bloqueio and consecutive_hits >= 2:
        if decisoes.randf() < block_chance: _start_defend(GUARDA_RAPIDA)
    health_changed.emit(vida)
    var contato := ponto_golpe if ponto_golpe.is_finite() else forma.global_position
    ponto_golpe = Vector2.INF
    pisca = 0.1
    atualizar_flash()
    if not reduzido and not sem_luz:
        hit_particles.global_position = contato
        hit_particles.modulate = Color("7dedff") if ultimo_bloqueio else Color("ff964a")
        hit_particles.restart()
    damage_taken.emit(amount,contato)
    if not manual and damage_popup_scene:
        var popup := damage_popup_scene.instantiate()
        get_parent().add_child(popup)
        popup.global_position = health_bar.global_position+Vector2(16,-17)
        popup.show_damage(amount,amount >= 25 and not ultimo_bloqueio)
    if vida <= 0:
        rastro.limpar()
        collision_layer = 0
        escudo.hide()
        defeated.emit(global_position)
        if health_pickup_scene and sorteio.randf() < health_drop_chance:
            if manual: drop_requested.emit(global_position,health_pickup_scene)
            else:
                var drop := health_pickup_scene.instantiate()
                drop.position = position+Vector2.UP*13
                get_parent().add_child.call_deferred(drop)
    _pose()

func atualizar_flash() -> void:
    # Dois quadros brancos a 60 Hz. Dissolver o resto no relógio do Distrito.
    var intensidade := smoothstep(0.0,0.067,pisca)
    sinal.set_shader_parameter("flash_amount",0.0 if reduzido or sem_luz else intensidade)

func _deformar(fator: Vector2) -> void:
    if deformacao: deformacao.kill()
    deformacao = create_tween()
    deformacao.pause()
    deformacao.tween_property(sprite,"scale",escala_base*fator,0.08)
    deformacao.tween_property(sprite,"scale",escala_base,0.12)

func _pose() -> void:
    # Mesmo relógio da IA e da colisão. A pausa também conserva o quadro de contato.
    var clip := &"enemy_patrol"
    var frame := floori(idade * (11 if estado_ia==Estado.CHASE else 8)) % 4
    if vida <= 0 or estado_ia==Estado.HITSTUN:
        clip = &"enemy_hurt_ko"
        frame = (0 if morte<0.055 else 1 if morte<0.15 else 2) if vida<=0 else 0
    elif estado_ia in [Estado.DEFEND, Estado.RETREAT]:
        clip = &"enemy_block_backstep"
        frame = 0 if estado_ia==Estado.DEFEND else 1 if velocity.y<0 else 2
    elif estado_ia==Estado.ATTACK:
        clip = &"enemy_attack"
        frame = (0 if instante<AVISO*0.55 else 1) if preparando else (2 if instante<AVISO+ATIVO else 3)
    elif estado_ia==Estado.ALERT:
        clip = &"enemy_attack"
        frame = 3
    if sprite.animation!=clip: sprite.animation=clip
    sprite.frame=frame
    sprite.self_modulate=Color(1.0,0.82,0.76) if atira else Color.WHITE
    queue_redraw()

func _draw() -> void:
    if disparo.is_finite():
        Iscas.preparar()
        Iscas.projetil(self,to_local(disparo))
