extends Node2D
## Ponte entre a simulação da demo e as cenas autônomas dos ataques.
const Chefe := preload("res://game/vespera/agile_boss.gd")
const FX := preload("res://game/vespera/efeitos.gd")
const FILHOTE := preload("res://game/vespera/filhote.tscn")
const Heroi := preload("res://game/heroi.gd")
const Vista := preload("res://game/ajustes.gd")
@export_range(1, 3) var limite_mariposas := 3
@export_range(1, 3) var limite_marcas := 3
@onready var chefe: Chefe = $Vespera
@onready var fx: FX = $Efeitos
var h: Heroi
var jogo
var ultimo := -1
var laco := 0.0
var tempo := 0.0
var menor := false
var acertos := 0
var derrotas_bando := 0

func iniciar(cena: Node2D) -> void:
    jogo = cena
    var audio = get_node_or_null("/root/AudioManager")
    if audio: audio.play_sfx("boss_roar",0.025)
    h = jogo.heroi
    h.reiniciar(global_position + Vector2(-163, 0))
    h.energia = 3
    h.z_index = 5
    h.pose()
    fx.iniciar(jogo.camera)
    fx.congelar.connect(congelar)
    chefe.arrancou.connect(impulso)
    chefe.mudou.connect(avisar)
    chefe.disparou.connect(disparar)
    chefe.marcou.connect(marcar)
    chefe.invocou.connect(invocar)
    chefe.boss_defeated.connect(encerrar)
    chefe.aterrissou.connect(impacto_pouso)
    enquadrar()

func enquadrar(dt := 0.0) -> void:
    var area: Vector2 = jogo.janela.area.size
    var camera: Camera2D = jogo.camera
    var centro: Vector2
    if camera is DynamicCamera:
        centro = camera.frame_arena(area,jogo.hud.toque,dt)
    else:
        var lente := minf(area.x/662.0,area.y/339.0)
        centro = Vector2(0,-(0.162 if jogo.hud.toque else 0.276)*area.y/lente)
        camera.zoom = Vector2.ONE*lente
        Vista.fixar(camera,global_position+centro)
    jogo.janela.avancou = global_position.x
    $Ruinas.position = centro
    $Ruinas.scale = (area/camera.zoom+Vector2(12,12))/$Ruinas.texture.get_size()

func congelar(passos: int) -> void:
    jogo.congelar = maxi(jogo.congelar, passos)

func avisar(estado: Chefe.State) -> void:
    if estado in [Chefe.State.FAN_SHOT, Chefe.State.DASH_ATTACK]: jogo.tocar("barra")
    if estado in [Chefe.State.SUMMON, Chefe.State.TELEGRAPH_AOE]: jogo.tocar("sinal")

func impulso(p: Vector2, cor: Color, pouso: bool) -> void:
    fx.emitir(to_global(p), cor, true)
    jogo.tocar("madeira" if pouso else "barra")
    if pouso: fx.choque(0.58)

func disparar(origem: Vector2, vetor: Vector2, cor: Color) -> void:
    var tiro := chefe.projectile_scene.instantiate() as BossProjectile
    tiro.jogador = h
    $Tiros.add_child(tiro)
    tiro.atingiu.connect(impacto_heroi)
    tiro.disparar(origem, vetor, cor)
    if $Tiros.get_child_count() % 5 == 1: fx.emitir(to_global(origem), cor)

func marcar(x: float) -> void:
    # A marca central é fixa e as laterais têm intervalos atravessáveis.
    var centro := clampf(x,-277,277)
    var lado := -1 if x > 0 else 1
    var posicoes := [centro, centro + lado*90, centro - lado*90]
    if absf(posicoes[2]) > 277: posicoes[2] = centro + lado*180
    for i in limite_marcas:
        var aviso := chefe.aoe_scene.instantiate() as TelegraphedAoE
        aviso.jogador = h
        # As três marcas detonam juntas. Só a central toca o estrondo.
        aviso.sonora = i == 0
        aviso.warning_duration = chefe.warning_duration
        aviso.position = Vector2(posicoes[i], 0)
        $Rupturas.add_child(aviso)
        aviso.set_physics_process(false)
        aviso.detonou.connect(detonar)
        aviso.atingiu.connect(impacto_heroi)

func detonar(ponto: Vector2) -> void:
    fx.emitir(ponto, Chefe.FOGO, true)
    fx.choque(0.61)

func impacto_pouso(ponto: Vector2) -> void:
    var impacto := Rect2(ponto-Vector2(36,21), Vector2(72,22))
    if impacto.intersects(h.zona_dano()): ferir_heroi(ponto,chefe.dano_pouso)

func invocar(quantidade: int) -> void:
    var vagas := limite_mariposas - $Bando.get_child_count()
    for i in mini(vagas, quantidade):
        var cria := FILHOTE.instantiate()
        cria.fase = i * 2.2
        cria.position = Vector2([-207, 207, 0][i], -96 - 32*i)
        $Bando.add_child(cria)
        cria.mordeu.connect(ferir_heroi)
        fx.emitir(cria.global_position, Chefe.ACIDO)
    jogo.tocar("duplo")

func ferir_heroi(ponto: Vector2, dano := 1) -> void:
    if chefe.current_hp > 0 and h.take_damage(dano,ponto): impacto_heroi(ponto)

func impacto_heroi(_ponto: Vector2) -> void:
    fx.choque(0.77, true)

func atingir(valor: int, ponto: Vector2) -> void:
    acertos += 1
    fx.choque(1.0 if valor >= 30 else 0.35, valor >= 30)
    chefe.take_damage(valor, ponto)

func encerrar() -> void:
    # Nenhum disparo atrasado pode matar o jogador após o golpe vencedor.
    for grupo in [$Tiros, $Bando, $Rupturas]:
        for item in grupo.get_children(): item.queue_free()
    h.protecao = 2.0
    fx.choque(1.0, true)
    var audio = get_node_or_null("/root/AudioManager")
    if audio: audio.play_victory_theme()
    else: jogo.tocar("abriu")

func atualizar_chefe(dt: float) -> void:
    if laco > 0:
        laco = maxf(0, laco-dt)
        if not h.vinculo or h.ataque_id != ultimo: laco = 0.0
        elif laco <= 0:
            h.vinculo = false
            h.impacto = h.alvo_preso
            jogo.tocar("detonar")
            atingir(45, h.impacto)
        return
    chefe.avancar(dt, to_local(h.position) + Vector2(0,-21), menor)
    if chefe.em_dash and not chefe.acertou:
        var contato := Rect2(chefe.global_position + Vector2(-26,-32), Vector2(52,31))
        if contato.intersects(h.zona_dano()):
            chefe.acertou = true
            ferir_heroi(chefe.global_position)
    # Os contatos chegam de take_hit na criatura atingida.
    elif chefe.acabou:
        var d = jogo.distrito
        if d.campanha and d.fase.tentativa.habilitado: d.fase.tentativa.fim_da_tentativa(true)
        else: jogo.mudar("fim")
    elif int(chefe.t*14) != int((chefe.t-dt)*14):
        fx.emitir(chefe.global_position + Vector2(sin(chefe.t*55)*42,-chefe.t*105),Chefe.ROSA)

func avancar(dt: float) -> void:
    menor = jogo.ar.reduzido or jogo.ar.sem_faiscas
    var parado: bool = jogo.modo != "jogo" or jogo.congelar > 0 or h.fim > 0
    # A pausa do menu congela o clarão, o impacto mantém o relógio visual.
    chefe.flash.avancar(menor,dt if jogo.modo=="jogo" else 0.0)
    if menor: chefe.ghost_trail.limpar()
    chefe.state_timer.paused = parado or laco > 0
    fx.configurar(parado, menor)
    for marca in $Rupturas.get_children():
        marca.particles.speed_scale = 0.0 if parado else 1.0
        marca.particles.visible = not menor
    if jogo.modo != "jogo":
        return
    for cria in $Bando.get_children():
        if cria.abatida: cria.concluir(dt,menor)
    fx.avancar(dt)
    enquadrar(dt)
    if jogo.congelar > 0:
        h.ler_combate()
        jogo.congelar -= 1
        return
    tempo += dt
    $Ruinas.material.set_shader_parameter("tempo", 0.0 if menor else tempo)
    jogo.ar.avancar(dt)
    if h.fim > 0:
        h.animar_morte(dt)
        return
    h.piso_molhado = true
    h.pagina_87 = false
    h.avancar(dt)
    if absf(h.position.x - global_position.x) > 298:
        h.position.x = clampf(h.position.x, global_position.x-298, global_position.x+298)
        h.velocity.x = 0
    atualizar_chefe(dt)
    if chefe.current_hp > 0:
        for tiro in $Tiros.get_children(): tiro.avancar(dt, menor)
        for marca in $Rupturas.get_children(): marca.avancar(dt, menor)
        for cria in $Bando.get_children():
            if not cria.is_queued_for_deletion():
                cria.avancar(dt, to_local(h.position) + Vector2(0,-19), h.zona_dano())
    queue_redraw()

func _draw() -> void:
    # Breves reflexos e pontos de luz atrás dos combatentes.
    if menor: return
    for i in 34:
        var p := Vector2(sin(i*184.3)*314 + sin(tempo+i)*8,-fposmod(i*73.1+tempo*(9+i%9),231))
        draw_rect(Rect2(p.round(),Vector2(2,2)),Color(Chefe.ACIDO,0.28+sin(tempo*3+i)*0.22))
    for i in 3:
        var x := -250+i*249
        var cor := Color("ffac53") if i != 1 else Chefe.CIANO
        for k in 4:
            var brilho := 0.32 + 0.14*sin(tempo*4+i+k)
            draw_rect(Rect2(x+sin(k*120+i)*12,3*k+3,18-k*3,1), Color(cor,brilho))
