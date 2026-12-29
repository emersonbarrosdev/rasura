class_name UpgradeSelectionUI
extends Control
## O foco numérico também inclui as ações abaixo das cartas. As entradas ficam
## aqui durante a pausa para a confirmação não acionar combate ou movimento.
const I := preload("res://game/simbolos_87.gd")
const SETORES := ["","CAIS","TRILHOS","FLAMINGO","CISTERNA"]
@export var upgrade_manager: UpgradeManager
@onready var cards: Array[Button] = [$CardsContainer/Card0,$CardsContainer/Card1,$CardsContainer/Card2]
@onready var acoes: Array[Button] = [$Restart,$Continue]
var jogo
var foco := 0
var dica := ""
var area: Rect2
var eixo := Vector2i.ZERO
var itens: Array = []
var _pad := false
var _hud_visivel := true

func _ready() -> void:
    hide()
    process_mode = Node.PROCESS_MODE_ALWAYS
    # HBoxContainer restaura scale ao organizar seus filhos, inclusive na primeira abertura.
    $CardsContainer.sort_children.connect(_aplicar_foco)
    for i in 3:
        cards[i].pressed.connect(_confirm_choice.bind(i))
        cards[i].mouse_entered.connect(_set_focus.bind(i))
    for i in 2:
        var btn := acoes[i]
        btn.pressed.connect(_confirm_choice.bind(i+3))
        btn.mouse_entered.connect(_set_focus.bind(i+3))
        for estilo in ["normal","hover","pressed","focus"]:
            btn.add_theme_stylebox_override(estilo,StyleBoxEmpty.new())
    if upgrade_manager: _ligar()

func instalar(gestor: UpgradeManager, cena: Node) -> void:
    jogo = cena
    $"../ProgressInfo".instalar(gestor,cena)
    upgrade_manager = gestor
    _ligar()

func _ligar() -> void:
    if upgrade_manager.upgrades_offered.is_connected(_on_upgrades_offered): return
    upgrade_manager.upgrades_offered.connect(_on_upgrades_offered)
    upgrade_manager.shop_opened.connect(_loja)
    upgrade_manager.closed.connect(_fechar)

func avisar(texto: String) -> void:
    $"../ProgressInfo".avisar(texto)

func abrir_perto(e: InputEvent) -> bool:
    if not upgrade_manager or visible or not jogo: return false
    var toque: bool = e is InputEventScreenTouch and e.pressed and not e.canceled
    var clique: bool = e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
    if not (clique or toque or e.is_action_pressed("usar")) or not upgrade_manager.perto(): return false
    if toque or clique:
        var p: Vector2 = jogo.janela.projetar(upgrade_manager.maquina.global_position)
        if not Rect2(p-Vector2(28,60),Vector2(56,55)).has_point(e.position): return false
    get_viewport().set_input_as_handled()
    upgrade_manager.abrir_loja()
    return true

func _loja() -> void:
    _mostrar(upgrade_manager.LOJA.ITENS)

func _on_upgrades_offered(choices: Array[Dictionary]) -> void:
    _mostrar(choices)

func _mostrar(lista: Array) -> void:
    itens = lista.slice(0,3)
    if itens.is_empty(): return
    if jogo:
        if jogo.hud.toque: jogo.hud.soltar()
        jogo.distrito.roda.fechar()
        _hud_visivel = jogo.hud.visible
        jogo.hud.hide()
        jogo.game_hud.touch_controls.hide()
        $"../ProgressInfo".hide()
    eixo = Vector2i.ZERO
    dica = ""
    _pad = not Input.get_connected_joypads().is_empty()
    foco = 0
    show()
    _layout()

func _fechar() -> void:
    hide()
    itens = []
    if jogo:
        jogo.hud.visible = _hud_visivel
        jogo.game_hud.layout()
        $"../ProgressInfo".show()
        $"../ProgressInfo".queue_redraw()

func _area() -> Rect2:
    return jogo.janela.seguro if jogo else Rect2(Vector2.ZERO,size)

func _process(_dt: float) -> void:
    if visible and _area()!=area: _layout()

func _layout() -> void:
    area = _area()
    var centro := area.get_center().round()
    var largura := floorf(minf(104,(area.size.x-22)/3))
    for i in 3:
        cards[i].visible = i<itens.size()
        cards[i].custom_minimum_size = Vector2(largura,101)
    var w := largura*itens.size()+7*(itens.size()-1)
    $CardsContainer.position = centro-Vector2(roundf(w*0.5),51)
    $CardsContainer.size = Vector2(w,101)
    for i in itens.size():
        # O container fará o mesmo cálculo no fim do frame.
        cards[i].position = Vector2((largura+7)*i,0)
        cards[i].size = Vector2(largura,101)
    var faixa := Vector2(area.size.x,20)
    $Kicker.position = Vector2(area.position.x,centro.y-91)
    $Kicker.size = faixa
    $TitleLabel.position = Vector2(area.position.x,centro.y-78)
    $TitleLabel.size = Vector2(area.size.x,22)
    $MessageLabel.position = Vector2(area.position.x,centro.y+52)
    $MessageLabel.size = Vector2(area.size.x,14)
    var duas := upgrade_manager.encerrada and not upgrade_manager.vitoria
    for i in 2:
        acoes[i].visible = upgrade_manager.visiting and (i==0 or duas)
        acoes[i].size = Vector2(134,19)
        acoes[i].position = centro+Vector2(-67+(i*144-72 if duas else 0),68)
    _atualizar()

func _aplicar_foco() -> void:
    for i in itens.size(): cards[i].destacar(i==foco)

func _atualizar() -> void:
    var g = upgrade_manager
    var perfil = g.progresso
    var touch: bool = jogo and jogo.hud.toque
    if g.visiting:
        var saldo := "1 FICHA" if perfil.tokens==1 else "%d FICHAS"%perfil.tokens
        $Kicker.text = "FLIPERAMA     /     "+saldo
        $TitleLabel.text = "LOJA DE FICHAS"
        if g.encerrada:
            var titulo := "VITÓRIA" if g.vitoria else "FIM DE TENTATIVA"
            $Kicker.text = "%s   +%d     /     SALDO   %s"%[titulo,g.fichas_ganhas,saldo]
        $Restart.text = "REINICIAR FASE" if g.encerrada else "VOLTAR"
        $Continue.text = "RETOMAR DO MARCO"
        var instrucao := "MELHORIAS PERMANENTES" if touch else "DIRECIONAL PARA BAIXO    /    SAIR" if _pad else "1  2  3   COMPRAR       /       ESC   VOLTAR"
        if g.encerrada: instrucao = "CHEFE   +10 FICHAS" if g.chefe_pago else "MELHORIAS PERMANENTES"
        $MessageLabel.text = instrucao if dica.is_empty() else dica
    else:
        $Kicker.text = "SETOR  %02d     /     %s"%[g.setor,SETORES[g.setor]] if g.setor else "BÔNUS DA TENTATIVA"
        $TitleLabel.text = "ESCOLHA UMA MELHORIA"
        $MessageLabel.text = "VÁLIDA ATÉ MORRER OU RECOMEÇAR"
    for i in itens.size():
        var card: Dictionary = itens[i]
        var nivel: int = perfil.meta_upgrades[card.id] if g.visiting else 0
        var rotulo := "ESCOLHER" if touch or _pad else "TECLA  %d"%(i+1)
        if g.visiting:
            var custo: int = g.LOJA.preco(card.id,nivel)
            rotulo = "NÍVEL MÁXIMO" if custo==0 else "NV %d   /   %d FICHAS"%[nivel,custo]
        cards[i].preparar(card,i,g.visiting,nivel,rotulo)
    _aplicar_foco()
    for i in 2:
        var cor := I.CARVAO if foco==i+3 else I.OSSO
        for estilo in ["font_color","font_hover_color","font_pressed_color"]:
            acoes[i].add_theme_color_override(estilo,cor)
        var caixa := StyleBoxFlat.new()
        caixa.bg_color = I.LUME if foco==3+i else I.VINHO
        caixa.border_color = I.LUME if foco==3+i else Color("965265")
        caixa.set_border_width_all(1)
        caixa.set_corner_radius_all(2)
        for estado in ["normal","hover","pressed"]:
            acoes[i].add_theme_stylebox_override(estado,caixa)

func carta(i: int) -> Rect2:
    return cards[i].get_global_rect()

func sair() -> Rect2:
    return acoes[0].get_global_rect()

func _set_focus(idx: int) -> void:
    if not visible or idx==foco: return
    if idx<0 or (idx<3 and idx>=itens.size()) or (idx>=3 and (idx>=5 or not acoes[idx-3].visible)): return
    foco = idx
    dica = ""
    _atualizar()

func _confirm_choice(i: int) -> void:
    if not visible or i<0: return
    if i>=3:
        if i<5 and acoes[i-3].visible: upgrade_manager.sair_da_loja(i==3)
        return
    if i>=itens.size(): return
    var item: Dictionary = itens[i]
    if not upgrade_manager.visiting:
        upgrade_manager.select_upgrade(item.id,upgrade_manager.player)
        return
    foco = i
    var perfil = upgrade_manager.progresso
    var preco := upgrade_manager.LOJA.preco(item.id,perfil.meta_upgrades[item.id])
    var faltam: int = preco-perfil.tokens
    if not perfil.leitura_ok: dica = "ERRO AO LER PERFIL"
    elif preco==0: dica = "NÍVEL MÁXIMO"
    elif faltam>0: dica = "FALTA 1 FICHA" if faltam==1 else "FALTAM %d FICHAS"%faltam
    elif upgrade_manager.comprar(item.id): dica = "COMPRA SALVA   /   NÍVEL %d"%perfil.meta_upgrades[item.id]
    else: dica = "ERRO AO SALVAR"
    _atualizar()

func _navegar(x: int, y: int) -> void:
    if y>0 and upgrade_manager.visiting: _set_focus(3)
    elif y<0: _set_focus(0)
    elif x!=0:
        if foco<3: _set_focus(posmod(foco+x,itens.size()))
        elif acoes[1].visible: _set_focus(4 if foco==3 else 3)

func _input(e: InputEvent) -> void:
    if not visible: return
    get_viewport().set_input_as_handled()
    var toque: bool = e is InputEventScreenTouch and e.pressed and not e.canceled
    var clique: bool = e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT and e.device!=InputEvent.DEVICE_ID_EMULATION
    if toque or clique or e is InputEventMouseMotion:
        for i in 5:
            var btn := cards[i] if i<3 else acoes[i-3]
            if btn.visible and btn.get_global_rect().has_point(e.position):
                _set_focus(i)
                if toque or clique: _confirm_choice(i)
                break
        return
    if e is InputEventJoypadMotion:
        if e.axis not in [JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y]: return
        var direcao := int(signf(e.axis_value)) if absf(e.axis_value)>=0.6 else 0
        if eixo[e.axis]==direcao: return
        eixo[e.axis] = direcao
        if direcao:
            _pad = true
            if e.axis==JOY_AXIS_LEFT_X: _navegar(direcao,0)
            else: _navegar(0,direcao)
        return
    if not e.is_pressed() or e.is_echo(): return
    _pad = e is InputEventJoypadButton
    if e is InputEventKey and e.keycode>=KEY_1 and e.keycode<=KEY_3:
        _confirm_choice(e.keycode-KEY_1)
    elif e.is_action_pressed("ui_left") or e.is_action_pressed("move_left") or e.is_action_pressed("esquerda"): _navegar(-1,0)
    elif e.is_action_pressed("ui_right") or e.is_action_pressed("move_right") or e.is_action_pressed("direita"): _navegar(1,0)
    elif e.is_action_pressed("ui_down") or e.is_action_pressed("move_down"): _navegar(0,1)
    elif e.is_action_pressed("ui_up") or e.is_action_pressed("move_up"): _navegar(0,-1)
    elif upgrade_manager.visiting and (e.is_action_pressed("pausar") or e.is_action_pressed("ui_cancel")):
        upgrade_manager.sair_da_loja(false)
    elif e.is_action_pressed("usar") or e.is_action_pressed("ui_accept") or e.is_action_pressed("jump") or e.is_action_pressed("attack"):
        if jogo:
            jogo.heroi.buffer_left = 0.0
            jogo.heroi.dash_buffer_left = 0.0
        _confirm_choice(foco)
