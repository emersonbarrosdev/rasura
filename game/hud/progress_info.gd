extends Control
## A faixa de avisos permanece fora da seleção modal.
const I := preload("res://game/simbolos_87.gd")
const F := preload("res://assets/fontes/Jersey10-Regular.ttf")

var gestor
var jogo
var ultima_area: Rect2
var mensagem := ""
var restante := 0.0
var modo := ""

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    set_process(false)

func instalar(g, j) -> void:
    gestor = g
    jogo = j
    set_process(true)

func avisar(texto: String) -> void:
    mensagem = texto
    restante = 1.75
    queue_redraw()

func _process(dt: float) -> void:
    if modo!=jogo.modo:
        modo = jogo.modo
        queue_redraw()
    if ultima_area!=jogo.janela.seguro:
        ultima_area = jogo.janela.seguro
        queue_redraw()
    if restante>0 and not gestor.owns_pause and jogo.modo=="jogo":
        restante = maxf(0,restante-dt)
        if restante==0: queue_redraw()

func centro() -> Vector2:
    return jogo.janela.seguro.get_center().round()


func _texto(p: Vector2, s: String, tam: int, tinta: Color, largura := 350) -> void:
    while tam>8 and F.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,tam).x>largura: tam -= 1
    draw_string(F,(p-Vector2(largura*0.5,0)).round(),s,HORIZONTAL_ALIGNMENT_CENTER,largura,tam,tinta)

func _placa(r: Rect2, tinta: Color) -> void:
    draw_rect(Rect2(r.position+Vector2(2,0),r.size-Vector2(4,0)),tinta)
    draw_rect(Rect2(r.position+Vector2(0,2),r.size-Vector2(0,4)),tinta)


func _saldo() -> String:
    return "01 FICHA" if gestor.progresso.tokens==1 else "%02d FICHAS"%gestor.progresso.tokens

func _resumo() -> void:
    var p := centro()-Vector2(0,68)
    var saldo := _saldo()
    if gestor.progresso.meta_upgrades.emergency_repair>0:
        saldo += "    /    SOS   %d DE %d"%[jogo.heroi.skate.emergency_repairs,gestor.progresso.meta_upgrades.emergency_repair]
    var nomes := PackedStringArray()
    for item in gestor.POOL:
        if item.id in gestor.active_upgrades: nomes.append(item.title.to_upper())
    var extra := 10 if nomes.size()>4 else 0
    _placa(Rect2(p-Vector2(145,14+extra/2),Vector2(290,28+extra)),I.CARVAO)
    _texto(p-Vector2(0,2+extra/2),saldo,12,I.LUME)
    if nomes.is_empty(): nomes.append("SEM CARTAS")
    if extra>0:
        _texto(p+Vector2(0,4),"  /  ".join(nomes.slice(0,4)),10,I.OSSO,280)
        _texto(p+Vector2(0,14),"  /  ".join(nomes.slice(4)),10,I.OSSO,280)
    else: _texto(p+Vector2(0,9),"   /   ".join(nomes),11,I.OSSO,280)

func _draw() -> void:
    if not gestor or not gestor.habilitado or not jogo.distrito.campanha: return
    if jogo.modo=="pausa": _resumo()
    if jogo.modo!="jogo": return
    if not gestor.owns_pause:
        if restante<=0: return
        var aviso := mensagem+"     /     "+_saldo()
        var w := roundf(F.get_string_size(aviso,HORIZONTAL_ALIGNMENT_LEFT,-1,11).x)+16
        # No celular a faixa superior já contém Som, Luz e Pausa.
        var y: float = jogo.janela.seguro.position.y+(26 if jogo.hud.toque else 8)
        var r := Rect2(jogo.janela.seguro.end.x-w-9,y,w,17)
        _placa(r,I.CARVAO)
        _texto(r.get_center()+Vector2(0,3),aviso,11,I.LUME)
        return
