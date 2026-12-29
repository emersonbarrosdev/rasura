extends Node2D
## O mesmo relógio do Distrito controla a travessia, o hitstop e a roda de armas.
signal recuperado(destino: Vector2)
signal marco_ativado(destino: Vector2)
const PISO := preload("res://game/fase_01/piso.gd")
const PECA := preload("res://game/fase_01/repair_pickup.tscn")
const CURATIVO := preload("res://game/fase_01/small_health_pickup.tscn")
@export_range(0.0,1.0,0.01) var chance_cura := 0.25
var sorteio := RandomNumberGenerator.new()
var curativos: Array[Area2D] = []
const CURA := preload("res://game/fase_01/health_pickup.tscn")
const FITA := preload("res://game/fase_01/exclusive_loot.tscn")
const PECAS := [Vector2(233,118),Vector2(542,94),Vector2(837,68),Vector2(1150,114),
    Vector2(1572,104),Vector2(2056,104),Vector2(2498,104),Vector2(2856,104),
    Vector2(3212,71),Vector2(3596,104),Vector2(3825,104),Vector2(4250,104)]
@export_range(0.05,0.5) var duracao_fade := 0.15
@export_range(10,30) var recuo_borda := 18
@export_node_path("AnimatableBody2D") var trilho := NodePath("Plataforma")
@export_node_path("Area2D") var perigo := NodePath("Espinhos")
@export_node_path("Area2D") var oficina := NodePath("Bancada")
@onready var plataforma := get_node(trilho) as AnimatableBody2D
@onready var espinhos := get_node(perigo) as Area2D
@onready var bancada := get_node(oficina) as Area2D
var d
var arquivo := ""
var posto := "metro"
var aviso_retomada := "METRÔ   /   100%"
var cortina := 0.0
var sentido := 0
var pendente := false
var luzes: Array[Node2D] = []
var reduzido := false
var pecas: Array[Area2D] = []
var curas: Array[Area2D] = []
var fita: Area2D

func _item(cena: PackedScene, ponto: Vector2) -> Area2D:
    var p := cena.instantiate() as Area2D
    p.position = ponto
    p.manual = true
    $Pecas.add_child(p)
    luzes.append(p.get_node("Efeitos"))
    return p

func instalar(distrito) -> void:
    d = distrito
    if d.j.grava: arquivo = "user://rasura_sete_pontes.cfg"
    for abismo in $Abismos.get_children(): abismo.caiu.connect(_queda)
    bancada.ativada.connect(_salvar)
    luzes.assign([bancada.get_node("Efeitos"),espinhos.get_node("Efeitos")])
    for ponto in PECAS:
        var p := _item(PECA,ponto)
        p.intervalo = 22.0
        pecas.append(p)
    for ponto in [Vector2(1276,80),Vector2(3520,104)]:
        curas.append(_item(CURA,ponto))
    fita = _item(FITA,Vector2(6953,159))
    montar_piso()

func montar_piso() -> void:
    for trecho in d.pisos:
        var x: int = trecho[0]
        var y: int = trecho[2]
        var fim: int = mini(trecho[1],1844)
        var piso := PISO.new()
        piso.montar(x,fim,y)
        $Pisos.add_child(piso)
        # A parede começa abaixo do tile. O cais posterior conserva a ponte original.
        d.j.mapa.barreira(StaticBody2D.new(),Rect2(x,y+16,fim-x,420-y-16))
        if trecho[1]>fim:
            d.j.mapa.barreira(StaticBody2D.new(),Rect2(fim,y,trecho[1]-fim,420-y))
    d.h.validar_piso = _estavel

func _estavel(p: Vector2, suporte: Object) -> bool:
    if suporte is AnimatableBody2D or espinhos.inseguro(p): return false
    if d.canal.ativo or d.cisterna: return suporte is StaticBody2D
    for laje in d.lajes:
        if absf(p.y-laje.position.y)<1 and p.x>=laje.position.x+recuo_borda and p.x<=laje.end.x-recuo_borda:
            return suporte is StaticBody2D
    for t in d.pisos:
        if absf(p.y-t[2])<1 and p.x>=t[0]+recuo_borda and p.x<=t[1]-recuo_borda:
            return suporte is TileMapLayer or suporte is StaticBody2D
    return false

func altura(x: float, y: float) -> float:
    if absf(x-plataforma.position.x)<=plataforma.largura*0.5 and y<=plataforma.position.y+1:
        return plataforma.position.y
    return INF

func _queda(h: CharacterBody2D) -> void:
    if h == d.h and h.fim<=0 and sentido == 0 and not d.canal.ativo:
        pendente = true

# Separa a reação da notificação de física. Um contato gasta só uma meia vida.
func em_transicao(dt: float) -> bool:
    var h = d.h
    if pendente:
        pendente = false
        if h.fim>0 or h.position.y<180: return false
        d.roda.fechar()
        if Input.is_action_pressed("agachar") or Input.is_action_pressed("baixo_87"):
            d.canal.iniciar()
            return true
        sentido = 1
    if sentido == 0: return false
    cortina = clampf(cortina+sentido*dt/duracao_fade,0,1)
    if sentido>0 and cortina>=1:
        var carga: int = h.energia
        if h.perder_metade():
            h.reiniciar(h.seguro)
            h.energia = carga
            h.pose()
            recuperado.emit(h.position)
        else:
            d.repor(h.position)
        d.sombra()
        d.cidade.atualizar()
        sentido = -1
    elif sentido<0 and cortina<=0:
        sentido = 0
        if h.fim<=0: h.mostrar_dano()
    return true

# Sorteio local. Nenhum disparo, bloqueio, despawn ou invocação alimenta esse gerador.
func tentar_cura(ponto: Vector2) -> void:
    if chance_cura<=0 or (chance_cura<1 and sorteio.randf()>=chance_cura): return
    soltar_cura(ponto,CURATIVO)

func soltar_cura(ponto: Vector2, cena: PackedScene) -> void:
    var piso: float = d.solo(ponto.x,ponto.y)
    if not is_finite(piso): return
    var item := _item(cena,Vector2(ponto.x,piso-13))
    item.cair(Vector2(ponto.x,minf(ponto.y,piso-24)))
    item.get_node("Efeitos").ajustar(d.j.ar.reduzido or d.j.ar.sem_faiscas)
    curativos.append(item)

func avancar_curas(dt: float) -> void:
    for i in range(curativos.size()-1,-1,-1):
        var item := curativos[i]
        if not item.consumido:
            item.atualizar(d.h,dt)
            if item.consumido: item.espera=0.42
        else:
            item.espera-=dt
            if item.espera<=0:
                curativos.remove_at(i)
                luzes.erase(item.get_node("Efeitos"))
                item.queue_free()

func limpar_curas() -> void:
    for item in curativos:
        luzes.erase(item.get_node("Efeitos"))
        item.queue_free()
    curativos.clear()

func antes_de_mover(dt: float) -> void:
    if reduzido != d.j.ar.reduzido:
        reduzido = d.j.ar.reduzido
        for fx in luzes: fx.ajustar(reduzido)
    plataforma.avancar(d.h,dt)
    espinhos.avaliar(d.h)

func depois_de_mover(dt: float) -> void:
    for p in pecas: p.atualizar(d.h,dt)
    for p in curas: p.atualizar(d.h,dt)
    bancada.avaliar(d.h)

func reiniciar(apagar: bool) -> void:
    sentido = 0
    cortina = 0
    pendente = false
    plataforma.reiniciar()
    bancada.marcar(false)
    bancada.dentro = false
    for p in pecas+curas+[fita]: p.reiniciar()
    if apagar and not arquivo.is_empty() and FileAccess.file_exists(arquivo):
        if DirAccess.remove_absolute(ProjectSettings.globalize_path(arquivo)) != OK:
            push_warning("Não foi possível limpar a retomada da fase.")

# Ganchos para o estado adicional da campanha. A rota clássica usa o mesmo posto.
func _guardar_extras(_cfg: ConfigFile) -> void:
    pass

func _ler_extras(_cfg: ConfigFile) -> void:
    pass

func _salvar(h: CharacterBody2D, destino: Vector2) -> void:
    if d.treino or d.treino_mare or d.treino_vespera: return
    d.marco = destino
    marco_ativado.emit(destino)
    var aviso := "OFICINA   /   100%"
    if not arquivo.is_empty():
        var cfg := ConfigFile.new()
        cfg.set_value("fase_01","posto",posto)
        cfg.set_value("fase_01","arma",h.rua.equipamento)
        cfg.set_value("fase_01","vida",h.vida)
        cfg.set_value("fase_01","meia",h.meia)
        cfg.set_value("fase_01","bonus",d.bonus)
        cfg.set_value("fase_01","carga",h.energia)
        _guardar_extras(cfg)
        if cfg.save(arquivo)==OK: aviso = "SALVO   /   100%"
        else:
            aviso = "FALHA AO SALVAR"
            push_warning("Oficina ativa apenas nessa sessão.")
    h.arsenal.anunciar(aviso)

func retomar() -> bool:
    if arquivo.is_empty() or not FileAccess.file_exists(arquivo): return false
    var cfg := ConfigFile.new()
    if cfg.load(arquivo)!=OK or cfg.get_value("fase_01","posto","")!=posto: return false
    var h = d.h
    _ler_extras(cfg)
    bancada.marcar(true)
    bancada.dentro = true
    d.marco = bancada.global_position
    h.reiniciar(d.marco)
    h.skate.repair(h.skate.max_durability)
    var arma = cfg.get_value("fase_01","arma",h.rua.SKATE)
    if arma in h.arsenal.ORDEM: h.rua.equipar(h,arma)
    h.vida = clampi(int(cfg.get_value("fase_01","vida",h.max_hp)),1,h.max_hp)
    h.meia = bool(cfg.get_value("fase_01","meia",false))
    h.energia = clampi(int(cfg.get_value("fase_01","carga",0)),0,3)
    d.bonus = clampi(int(cfg.get_value("fase_01","bonus",0)),0,1)
    h.arsenal.anunciar(aviso_retomada)
    h.pose()
    return true
