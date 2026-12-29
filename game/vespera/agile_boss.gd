class_name AgileBoss
extends CharacterBody2D
## Posição local na linha do piso. Voo e Corpo acompanham a altura, a sombra não.
enum State { ENTRY, JUMP_SLAM, DASH_ATTACK, FAN_SHOT, TELEGRAPH_AOE, SUMMON, IDLE, DEFEATED }
signal mudou(current_state: State)
signal disparou(origem: Vector2, velocidade_inicial: Vector2, cor: Color)
signal marcou(centro: float)
signal invocou(quantidade: int)
signal arrancou(posicao: Vector2, cor: Color, pouso: bool)
signal health_changed(current_hp: int, max_hp: int)
signal damage_taken(amount: int, point: Vector2)
signal boss_defeated
signal aterrissou(ponto: Vector2)
const FX := preload("res://game/vespera/efeitos.gd")
const CIANO := Color("28ffec")
const ACIDO := Color("a2ff35")
const ROSA := Color("ff3aaf")
const JADE := Color("54ff9a")
const FOGO := Color("ff8834")
const CICLO := [State.FAN_SHOT, State.JUMP_SLAM, State.TELEGRAPH_AOE, State.DASH_ATTACK,
    State.SUMMON, State.JUMP_SLAM, State.FAN_SHOT, State.DASH_ATTACK, State.TELEGRAPH_AOE, State.JUMP_SLAM]
@export_group("Ataques")
@export var projectile_scene: PackedScene = preload("res://game/vespera/boss_projectile.tscn")
@export var aoe_scene: PackedScene = preload("res://game/vespera/telegraphed_aoe.tscn")
@export_range(0.5,2.0,0.05) var warning_duration := 0.85
@export_range(1,4) var dano_pouso := 1
## Abertura legível na primeira volta. Depois sorteia cada ataque uma vez por série.
@export_range(0,10) var golpes_guiados := 10
var opcoes: Array[State] = []
# Efeitos e sons podem sortear variações sem mudar a sequência da luta.
var sorteio := RandomNumberGenerator.new()
var anterior: State = State.ENTRY
@export_group("Atributos")
@export_range(1,3000) var max_hp := 630
@export_range(75.0, 250.0) var velocidade_tiro := 157.0
@export_range(0.25, 0.9) var aviso_dash := 0.46
@export_range(280.0,1600.0) var dash_speed := 850.0
@export_range(600.0,4000.0) var gravity := 3020.0
@export_range(-1200.0,-220.0) var jump_force := -830.0
var altura_salto: float:
    get: return jump_force * jump_force / (2.0*gravity)
@export_range(0.35, 1.8) var janela_ataque := 0.84
@onready var arte: AnimatedSprite2D = $Voo/Pose/Arte
@onready var pose: Node2D = $Voo/Pose
@onready var voo: Node2D = $Voo
@onready var corpo: CollisionShape2D = $Corpo
@onready var state_timer: Timer = $StateTimer
@onready var muzzle: Marker2D = $Muzzle
@onready var ghost_trail: GhostTrail = $GhostTrail
var flash := preload("res://game/vespera/hit_flash.gd").new()
var impacto_visual := 0.0
var pouso_visual := 0.0
var current_state := State.ENTRY
var current_hp: int
var rastro: float
var t := 0.0
var relogio := 0.0
var duracao := 1.0
var direcao := -1
var destino := 0.0
var partida := 0.0
var altura := 0.0
var avisou := false
var executou := false
var em_dash := false
var acertou := false
var onda := 0
var ciclo := 0
var mira := Vector2.ZERO
var cor := CIANO
var pulso: Tween
var menos := false
var acabou := false

func _ready() -> void:
    current_hp = max_hp
    ghost_trail.target_sprite = arte
    rastro = current_hp
    var textura := FX.halo()
    $Voo/Luz.texture = textura
    $Voo/Pose/Olhos.texture = textura
    $Voo/Pose/Olhos.material = FX.aditivo()
    altura = altura_salto
    desenhar_pose()

func fase() -> int:
    return 1 if current_hp * 3 > max_hp * 2 else 2 if current_hp * 3 > max_hp else 3

func caixa() -> Rect2:
    if current_state in [State.ENTRY, State.DEFEATED] or em_dash: return Rect2()
    var tamanho: Vector2 = corpo.shape.size
    return Rect2(corpo.global_position - tamanho * 0.5, tamanho)

func take_damage(amount: int, point := Vector2.INF) -> void:
    if current_hp <= 0 or amount <= 0: return
    current_hp = maxi(0, current_hp - amount)
    impacto_visual = 0.14
    flash.piscar(arte, Color.WHITE, 0.10)
    damage_taken.emit(amount,point if point.is_finite() else corpo.global_position)
    health_changed.emit(current_hp,max_hp)
    if current_hp == 0:
        mudar(State.DEFEATED, Vector2.ZERO)
        boss_defeated.emit()
    else:
        deformar(Vector2(1.09, 0.89), 0.14)

func deformar(de: Vector2, duracao_pose: float) -> void:
    if pulso: pulso.kill()
    pose.scale = de
    pulso = create_tween()
    pulso.pause()
    pulso.tween_property(pose, "scale", Vector2.ONE, duracao_pose).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func mudar(proximo: State, jogador: Vector2) -> void:
    state_timer.stop()
    current_state = proximo
    t = 0.0
    onda = 0
    avisou = false
    executou = false
    em_dash = false
    acertou = false
    if current_state != State.DEFEATED:
        direcao = 1 if jogador.x > position.x else -1
    match current_state:
        State.JUMP_SLAM, State.DASH_ATTACK:
            var salto := current_state == State.JUMP_SLAM
            cor = ACIDO
            partida = position.x
            # A rota é anunciada uma vez. O jogador pode cruzá-la antes da saída.
            destino = clampf(jogador.x + direcao * (96.0 if salto else 120.0), -229, 229)
            if absf(destino - partida) < 147: destino = -194 if partida > 0 else 194
            direcao = 1 if destino > partida else -1
            # A altura da arte e da forma de contato segue a parábola. A sombra fica no chão.
            var voo_s := -2.0 * jump_force / gravity
            var corrida := clampf(absf(destino-partida)/dash_speed,0.22,0.56)
            duracao = 0.23 + voo_s if salto else aviso_dash + corrida
        State.FAN_SHOT:
            cor = ACIDO
            mira = jogador
            duracao = 0.91 + (0.31 if fase() == 3 else 0.0)
        State.TELEGRAPH_AOE:
            cor = Color("ff3351")
            duracao = warning_duration + 0.24
            marcou.emit(jogador.x)
        State.SUMMON:
            cor = ACIDO
            duracao = 0.89
        State.IDLE:
            cor = CIANO
            duracao = janela_ataque - 0.10 * (fase() - 1)
            state_timer.start(duracao)
        State.DEFEATED:
            duracao = 1.12
            cor = FOGO
            ghost_trail.limpar()
            deformar(Vector2(1.24, 0.64), 0.38)
    mudou.emit(current_state)

func pousar() -> void:
    pouso_visual = 0.14
    altura = 0
    deformar(Vector2(1.23, 0.69), 0.23)
    arrancou.emit(position, cor, true)

func deslocar(dt: float) -> void:
    var salto := current_state == State.JUMP_SLAM
    var preparo := 0.23 if salto else aviso_dash
    if t < preparo:
        pose.scale = Vector2.ONE.lerp(Vector2(1.16, 0.73), smoothstep(0, preparo, t))
        return
    if not avisou:
        avisou = true
        ghost_trail.ghost_color = Color(cor, 0.76)
        arrancou.emit(position, cor, false)
        deformar(Vector2(0.79, 1.29) if salto else Vector2(1.42, 0.72), 0.26)
    var u := clampf((t - preparo) / (duracao - preparo), 0, 1)
    var alvo_x := lerpf(partida, destino, u if salto else smoothstep(0, 1, u))
    velocity.x = (alvo_x - position.x) / dt
    move_and_collide(velocity * dt)
    var ar := (duracao-preparo)*u
    altura = maxf(0.0,-jump_force*ar-0.5*gravity*ar*ar) if salto else 3.0
    em_dash = not salto
    pose.rotation = direcao * (0.16 * (1 - u * 2) if salto else 0.22)

func leque(jogador: Vector2) -> void:
    if t < 0.23: mira = jogador
    if onda >= (3 if fase() == 3 else 2) or t + 0.00001 < 0.52 + onda * 0.31: return
    muzzle.position.x = 15 * direcao
    var origem := position + muzzle.position
    var eixo := (mira - origem).angle()
    var abertura := 0.244 if fase() == 1 else 0.216
    var audio = get_node_or_null("/root/AudioManager")
    if audio: audio.play_sfx("boss_shoot")
    var quantidade := 5 if fase() == 1 else 7
    for i in quantidade:
        var angulo := eixo + (i - quantidade / 2 + (onda % 2) * 0.5) * abertura
        var v := Vector2.from_angle(angulo) * (velocidade_tiro + 14 * (fase() - 1))
        disparou.emit(origem, v, ACIDO if onda % 2 == 0 else JADE)
    onda += 1
    deformar(Vector2(0.88, 1.10), 0.18)

func escolher_ataque() -> State:
    if ciclo < golpes_guiados:
        anterior = CICLO[ciclo]
    else:
        if opcoes.is_empty():
            opcoes.assign([State.FAN_SHOT,State.TELEGRAPH_AOE,State.DASH_ATTACK,State.JUMP_SLAM,State.SUMMON])
            for i in range(opcoes.size()-1,0,-1):
                var k:=sorteio.randi_range(0,i)
                var troca:=opcoes[i]
                opcoes[i]=opcoes[k]
                opcoes[k]=troca
            if opcoes.back() == anterior: opcoes.push_front(opcoes.pop_back())
        anterior = opcoes.pop_back()
    ciclo += 1
    return anterior

func avancar(dt: float, jogador: Vector2, reduzido: bool) -> void:
    if acabou: return
    menos = reduzido
    relogio += dt
    impacto_visual = maxf(0,impacto_visual-dt)
    pouso_visual = maxf(0,pouso_visual-dt)
    t += dt
    rastro = move_toward(rastro, current_hp, dt * 90)
    if pulso and not pulso.custom_step(dt): pulso = null
    match current_state:
        State.ENTRY:
            altura = altura_salto * (1.0 - smoothstep(0.05, 0.69, t))
            if not avisou and t >= 0.69:
                avisou = true
                pousar()
        State.IDLE:
            if absf(jogador.x-position.x)>6: direcao = 1 if jogador.x>position.x else -1
        State.JUMP_SLAM, State.DASH_ATTACK: deslocar(dt)
        State.FAN_SHOT: leque(jogador)
        State.SUMMON:
            if not executou and t >= 0.52:
                executou = true
                invocou.emit(3 if fase() == 3 else 2)
                deformar(Vector2(1.15, 0.78), 0.26)
        State.DEFEATED:
            altura = sin(minf(1, t/duracao) * PI) * 22
            pose.modulate.a = 1.0 - smoothstep(0.36, duracao, t)
    var terminou := state_timer.is_stopped() if current_state == State.IDLE else t + 0.000001 >= duracao
    if terminou:
        if current_state == State.DEFEATED:
            acabou = true
            hide()
            return
        if current_state in [State.ENTRY, State.IDLE]:
            mudar(escolher_ataque(), jogador)
        else:
            if current_state == State.JUMP_SLAM: aterrissou.emit(global_position)
            if current_state in [State.JUMP_SLAM, State.DASH_ATTACK]: pousar()
            mudar(State.IDLE, jogador)
    desenhar_pose()
    if menos: ghost_trail.limpar()
    else:
        ghost_trail.is_emitting = em_dash or (current_state == State.JUMP_SLAM and avisou)
        ghost_trail.avancar(dt)

func desenhar_pose() -> void:
    # A respiração desloca apenas a silhueta. A base da sombra fica sempre em y=0.
    voo.position.y = -altura
    corpo.position.y = -37 - altura
    # A criatura da folha original olha para a direita.
    arte.flip_h = direcao < 0
    var clip := &"boss_idle"
    var frame := floori(relogio*6)%4
    if current_state==State.DEFEATED or impacto_visual>0:
        clip = &"boss_hurt_death"
        frame = mini(3,floori(t*5.0)) if current_state==State.DEFEATED else 0
    elif pouso_visual>0 or current_state in [State.JUMP_SLAM,State.DASH_ATTACK]:
        clip = &"boss_dash_slam"
        frame = 3 if pouso_visual>0 else 0 if not avisou else 2 if current_state==State.JUMP_SLAM else 1
    elif current_state==State.FAN_SHOT:
        clip = &"boss_fan_shot"
        # A ponta do tentáculo abre no mesmo passo de física da salva.
        # O último quadro de fumaça aparece só depois da última salva.
        if onda==0:
            frame=0 if t<0.3 else 1
        elif t<0.52+(onda-1)*0.31+0.05:
            frame=2
        else:
            frame=3 if onda>=(3 if fase()==3 else 2) else 1
    if arte.animation!=clip: arte.animation=clip
    arte.frame=frame
    var flutua:=clip==&"boss_idle"
    pose.position.y = -6.0 + sin(relogio * 5.6) * 2.0 if flutua else 0.0
    if current_state not in [State.DASH_ATTACK, State.JUMP_SLAM]: pose.rotation = sin(relogio * 3.8) * 0.032
    $Voo/Pose/Olhos.position=Vector2(13*direcao,-38)
    $Voo/Pose/Olhos.visible = flutua and not menos
    $Voo/Pose/Olhos.modulate = Color(ACIDO, 0.28 + sin(relogio*5.6)*0.12)
    $Voo/Luz.enabled = not menos
    $Voo/Luz.color = cor
    $Voo/Luz.energy = 1.65 + sin(relogio * 12) * 0.36
    queue_redraw()

func _draw() -> void:
    draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.19))
    draw_circle(Vector2.ZERO, 44, Color("030717bd"))
    draw_circle(Vector2.ZERO, 32, Color("030617ac"))
    draw_set_transform(Vector2.ZERO)
    if current_state == State.JUMP_SLAM or (current_state == State.DASH_ATTACK and not avisou):
        var p := Vector2(destino - position.x, -3)
        if current_state == State.DASH_ATTACK:
            draw_dashed_line(Vector2(0,-8), p, cor, 2.0, 7.0)
            for i in 3:
                var x := (12 + i*18 + fmod(t*74,18)) * direcao
                draw_polyline(PackedVector2Array([Vector2(x,-22),Vector2(x+direcao*6,-15),Vector2(x,-8)]), cor, 2)
        var largura := 36 if current_state == State.JUMP_SLAM else 19
        draw_line(p-Vector2(largura,0), p+Vector2(largura,0), cor, 3)
        if current_state == State.JUMP_SLAM:
            for lado in [-1,1]:
                var x: float = lado*largura
                draw_line(p+Vector2(x,0),p+Vector2(x,-6),cor,2)
                draw_line(p+Vector2(x*(1-t/duracao),0),p+Vector2(x*(1-t/duracao),-4),Color.WHITE,2)
    if current_state in [State.FAN_SHOT, State.SUMMON] and t < 0.52:
        var centro := Vector2(15*direcao,-47)
        for i in 9:
            var v := Vector2.from_angle(TAU*i/9 + t*3)
            var p := centro + v*(82-t*61)
            draw_line(p,p+v*6,cor,2)

func is_targetable() -> bool:
    return current_hp > 0 and caixa().has_area()

func board_reaction(_direction: int) -> StringName:
    return &"contact"

func take_hit(amount: int, _facing: int, _knock: bool) -> void:
    if not is_targetable(): return
    var arena = get_parent()
    arena.h.registrar_impacto()
    arena.congelar(2)
    arena.atingir(amount,corpo.global_position)
