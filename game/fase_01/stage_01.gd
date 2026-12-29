extends "res://game/fase_01/percurso.gd"
## Sete Pontes → Cisterna. A cena guarda os encontros e as distâncias de salto.
const TRECHOS := [[0,710,132],[1040,1280,118],[1280,1460,88],[1460,4670,118]]
const APOIOS := [Rect2(878,37,80,8),Rect2(1688,70,72,8)]
@onready var segunda := $"02_Trilhos/Retorno"
@onready var abismo := $"02_Trilhos/Queda"
@onready var pontas := $"03_Flamingo/Pontas"
@onready var entrada := $"04_Cisterna/Entrada"
@onready var encontros: Array[CommonEnemy] = [$"01_Cais/Fagulha",$"03_Flamingo/Bote",$"03_Flamingo/Disparo"]
@onready var audio = get_node_or_null("/root/AudioManager")
const Tentativa := preload("res://game/fase_01/tentativa.gd")
@onready var tentativa: Tentativa = $UpgradeManager
var encontro := 0
var oponente: CommonEnemy
var entrando := false
var grade := 1.0
var ultima_grade := 0.0

func instalar(distrito) -> void:
    d = distrito
    if audio: audio.play_stage_theme()
    posto = "cisterna"
    aviso_retomada = "CISTERNA   /   100%"
    d.pisos = TRECHOS
    d.lajes = APOIOS
    if d.j.grava: arquivo = "user://rasura_cisterna_01.cfg"
    abismo.caiu.connect(_queda)
    abismo.retornou.connect(func(h): recuperado.emit(h.last_safe_position))
    bancada.ativada.connect(_oficina)
    pecas.assign([$"01_Cais/Reparo",$"03_Flamingo/Reparo"])
    curas.assign([$"03_Flamingo/Lata"])
    fita = $"02_Trilhos/Fita"
    for objeto in pecas+curas+[fita,bancada,espinhos,pontas]:
        luzes.append(objeto.get_node("Efeitos"))
    montar_piso()
    for inimigo in encontros:
        inimigo.efeito.connect(d.contato_comum)
        d.feedback.comum(inimigo)
        inimigo.limites = Vector2(inimigo.origem.x-156,inimigo.origem.x+64)
    # Reservar a saída do degrau e manter as pontas fora da patrulha.
    encontros[1].limites.x = 1480
    tentativa.instalar(self,d)

func _oficina(h: CharacterBody2D, destino: Vector2) -> void:
    tentativa.marcar_bancada()
    _salvar(h,destino)

func _guardar_extras(cfg: ConfigFile) -> void:
    tentativa.escrever(cfg)

func _ler_extras(cfg: ConfigFile) -> void:
    tentativa.retomar_posto(cfg)

func _estavel(p: Vector2, suporte: Object) -> bool:
    return not pontas.inseguro(p) and super._estavel(p,suporte)

func altura(x: float, y: float) -> float:
    if absf(x-segunda.position.x)<=segunda.largura*0.5 and y<=segunda.position.y+1:
        return segunda.position.y
    return super.altura(x,y)

func antes_de_mover(dt: float) -> void:
    if not d.campanha or d.h.fim>0: return
    super.antes_de_mover(dt)
    segunda.avancar(d.h,dt)
    pontas.avaliar(d.h)

func depois_de_mover(dt: float) -> void:
    if not d.campanha: return
    super.depois_de_mover(dt)
    # Exige pouso na prateleira. O salto de passagem cruza o sensor por baixo.
    var pe: Vector2 = d.h.position
    if d.h.is_on_floor() and absf(pe.y-APOIOS[0].position.y)<1:
        fita.atualizar(d.h,dt)
    elif fita.sprite.visible: fita.esconder()

func reiniciar(apagar: bool) -> void:
    super.reiniciar(apagar)
    tentativa.iniciar()
    $Paisagem.visible = d.campanha
    if audio and not d.treino_vespera: audio.play_stage_theme()
    segunda.reiniciar()
    abismo.cancelar()
    entrando = false
    encontro = 0
    oponente = null
    for inimigo in encontros: inimigo.desativar()
    ultima_grade = 0
    grade = 1

func retomar() -> bool:
    if not super.retomar(): return false
    encontro = encontros.size()
    d.repor(d.marco)
    return true

func voltar() -> void:
    # Ao morrer na arena, desmontar o chefe e seus projéteis antes da nova entrada.
    d.limpar()
    $Paisagem.show()
    if audio: audio.play_stage_theme()
    oponente = null
    for inimigo in encontros: inimigo.desativar()
    d.j.congelar = 0
    var h = d.h
    tentativa.iniciar(true)
    h.vida = h.max_hp
    h.meia = false
    h.sentido = 1
    h.reiniciar(d.marco)
    if bancada.is_activated and bancada.full_skate_repair:
        h.skate.repair(h.skate.max_durability)
    h.piso_molhado = true
    h.pose()
    d.repor(d.marco)
    d.cidade.atualizar()

func revelar(dt: float) -> void:
    cortina = maxf(0,cortina-dt/duracao_fade)
    if cortina<=0: sentido = 0

func em_transicao(dt: float) -> bool:
    if not d.campanha: return false
    if pendente:
        pendente = false
        d.roda.fechar()
        sentido = 1
    if sentido==0: return false
    if sentido<0:
        revelar(dt)
    elif entrando:
        cortina = minf(1,cortina+dt/duracao_fade)
        if cortina>=1:
            entrando = false
            sentido = -1
            d.h.arsenal.restante = 0.0
            d.abrir_cisterna($"04_Cisterna")
    else:
        cortina = minf(1,cortina+dt/duracao_fade)
        if abismo.avancar(dt):
            d.sombra()
            d.cidade.atualizar()
            sentido = -1
    return true

func portao(i: int) -> float:
    return encontros[i].origem.x+90

func _combate(dt: float) -> void:
    if encontro>=encontros.size(): return
    var atual := encontros[encontro]
    var h = d.h
    if not oponente and h.position.x >= atual.origem.x-307:
        oponente = atual
        oponente.ativar(h)
    if not oponente: return
    oponente.avancar(dt,h,d.j)
    if not oponente.visible:
        ultima_grade = portao(encontro)
        grade = 1.0
        oponente = null
        encontro += 1
        d.marco = atual.origem
        if atual.vida<=0 and encontro in [1,3]: tentativa.completar(encontro)
        return
    if h.position.x>portao(encontro)-14:
        h.position.x = portao(encontro)-14
        h.velocity.x = minf(0,h.velocity.x)

func avancar_setores(dt: float) -> void:
    var h = d.h
    h.z_index = 5
    grade = move_toward(grade,0.0,dt*4)
    _combate(dt)
    if h.fim>0: return
    if tentativa.avancar(): return
    if encontro==encontros.size() and h.position.x>=entrada.position.x-(0 if bancada.ativa else 37):
        if not bancada.is_activated or not tentativa.pendentes.is_empty():
            # Uma manobra sobre a bancada não deve prender o jogador na porta.
            h.position.x = entrada.position.x-37
            h.velocity.x = minf(0,h.velocity.x)
        else:
            d.roda.fechar()
            entrando = true
            sentido = 1
            h.velocity = Vector2.ZERO
    var ocupado: bool = oponente!=null or h.golpe>0 or not h.is_on_floor() or h.ferida>0 or h.rua.montado
    d.pulso.contar(dt,ocupado,absf(h.velocity.x)<8 and h.freio<=0)

func entrar_na_arena(centro: Vector2) -> void:
    $Paisagem.hide()
    d.j.camera.enter_boss_arena(centro,d.treino_vespera)
    if audio: audio.play_boss_theme()
