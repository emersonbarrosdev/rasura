extends Node2D
## Único ponto de apresentação dos danos de Sete Pontes. Recebe contatos já validados.
const NumeroCena := preload("res://game/combate/damage_popup.tscn")
const Barra := preload("res://game/combate/boss_health_bar.tscn")
const Efeitos := preload("res://game/vespera/efeitos.gd")
var barra: BossHealthBar
var fx := Efeitos.new()
var numeros := Node2D.new()
var d
var j
var h

func instalar(distrito: Node2D) -> void:
    d = distrito
    j = d.j
    h = d.h
    name = "Impactos"
    z_index = 8
    add_child(fx)
    fx.iniciar(j.camera)
    # O limite esquerdo do percurso não pode recuar ao tomar um golpe.
    fx.eixos = Vector2.DOWN
    add_child(numeros)
    barra = j.game_hud.boss_bar if j.game_hud else Barra.instantiate()
    barra.manual = true
    if not j.game_hud: j.hud.add_child(barra)
    h.impacto_recebido.connect(_evento_heroi)

func comum(alvo: CharacterBody2D) -> void:
    alvo.damage_taken.connect(_atingiu.bind(alvo))
    if alvo is CommonEnemy:
        alvo.drop_requested.connect(d.fase.soltar_cura)
    else:
        alvo.defeated.connect(d.fase.tentar_cura)

func chefe(alvo: Node2D, titulo: String, maximo: int) -> void:
    barra.bind_boss(alvo,titulo,maximo)
    alvo.damage_taken.connect(_atingiu.bind(alvo))
    _posicionar()

func _posicionar() -> void:
    barra.layout(j.janela.seguro,j.hud.toque,j.modo=="jogo" and not d.roda.aberto)

func _evento_heroi() -> void:
    if j.ar.reduzido or j.ar.sem_faiscas: return
    var ponto: Vector2 = h.global_position + Vector2.UP*21
    fx.emitir(ponto,Color("ff3932"),false,-h.sentido)
    if d.cisterna: d.cisterna.fx.choque(0.65)
    else: fx.choque(0.65)

func _atingiu(dano: int, contato: Vector2, alvo: Node2D) -> void:
    var origem := contato + Vector2.UP*25
    if alvo.has_method("caixa_corpo"):
        origem = alvo.global_position + Vector2(0,alvo.barra.position.y-17)
    elif alvo is CharacterBody2D:
        origem = alvo.corpo.global_position + Vector2.UP*45
    mostrar(dano,contato,origem,alvo as CommonEnemy)

func mostrar(dano: int, contato: Vector2, origem: Vector2, comum_fase: CommonEnemy = null) -> void:
    var cena := comum_fase.damage_popup_scene if comum_fase else NumeroCena
    if dano <= 0 or not cena: return
    var numero := cena.instantiate()
    numeros.add_child(numero)
    numero.manual = true
    numero.reduzido = j.ar.reduzido or j.ar.sem_faiscas
    var lado: int = h.sentido
    if absf(contato.x-h.global_position.x)>3: lado = int(signf(contato.x-h.global_position.x))
    var pesado: bool = dano>=25 and (not comum_fase.ultimo_bloqueio if comum_fase else h.rua.equipamento==h.rua.TACO)
    # Manter o salto legível mesmo no topo da arena e nas duas extremidades.
    var centro: Vector2 = j.camera.get_screen_center_position()
    var borda: Vector2 = j.janela.area.size*0.5/j.camera.zoom
    if absf(origem.x-centro.x)>borda.x-52: lado = -1 if origem.x>centro.x else 1
    var topo := centro.y-borda.y
    origem.y = maxf(origem.y,topo+59)
    numero.global_position = origem
    numero.show_damage(dano,pesado,lado)
    if not numero.reduzido and not comum_fase:
        fx.emitir(contato,Color("ff9932") if pesado else Color("4effdb"),false,lado)

func limpar() -> void:
    barra.reset()
    for numero in numeros.get_children(): numero.queue_free()
    for p in fx.emissores: p.emitting = false
    fx.tremor = 0
    fx.limpar()

func avancar(dt: float, menos: bool) -> void:
    var pausa: bool = j.modo!="jogo"
    _posicionar()
    fx.configurar(pausa,menos)
    if pausa: return
    # A cisterna possui a própria câmera de impacto.
    if not d.cisterna: fx.avancar(dt)
    if d.chefe: d.chefe.flash.avancar(menos,dt)
    barra.advance(dt)
    for numero in numeros.get_children():
        if not numero.is_queued_for_deletion(): numero.advance(dt)
