extends CanvasLayer
## Adaptador entre a janela principal, os controles de toque e o mundo do Herói.
const A := preload("res://game/arsenal_87.gd")
const BOTAO := Vector2(350,155)
const WHEEL := preload("res://game/weapon_wheel.gd")
@onready var tela: WHEEL = $WheelRoot
var j
var aberto: bool:
    get: return is_instance_valid(tela) and tela.is_open
var foco: int:
    get: return tela.selected_index
var dedo := -1
var arrastou := false
var toque_livre := false
var bloqueio := false
var ultima_mira := Vector2.ZERO
var origem := Vector2.ZERO

func _ready() -> void:
    hide()
    if get_parent().has_method("controles"): conectar(get_parent())

func conectar(jogo: Node) -> void:
    j = jogo
    tela.heroi = j.heroi
    tela.weapon_selected.connect(j.heroi.equipar_roda)
    tela.slot_pressed.connect(_direto)
    hide()

func permitido() -> bool:
    return j.modo=="jogo" and j.heroi.fim<=0 and j.distrito.canal.transito==0 and j.distrito.fase.sentido==0

func centro() -> Vector2:
    return tela.position+tela.C

func abrir() -> void:
    if aberto or not permitido() or bloqueio: return
    var h = j.heroi
    h.arsenal.selecionando = true
    h.dash_buffer_left = 0.0
    h.fila_ataque = 0.0
    h.fila_especial = 0.0
    h.solicitar_troca = false
    h.fila = 0.0
    arrastou = false
    show()
    tela.posicionar(j.janela.area,j.hud.toque)
    tela.open_wheel()
    ultima_mira = h.mira_arma()
    if dedo < 0: tela.apontar(ultima_mira)

func fechar(confirmar := false) -> void:
    if not aberto: return
    hide()
    dedo = -1
    toque_livre = false
    bloqueio = Input.is_action_pressed("weapon_wheel")
    var valido := confirmar and is_instance_valid(j.heroi) and permitido()
    if is_instance_valid(j.heroi): j.heroi.arsenal.selecionando = false
    tela.close_wheel(valido)
    if valido and tela.atalho >= 0: j.heroi.arsenal.pedir(tela.atalho)

func _exit_tree() -> void:
    fechar()

func _direto(_index: int) -> void:
    fechar(true)

func atualizar() -> void:
    var segurando := Input.is_action_pressed("weapon_wheel")
    if not segurando: bloqueio = false
    if not permitido():
        fechar()
        return
    if not segurando and dedo < 0 and not toque_livre:
        fechar(true)
    elif segurando and not aberto:
        abrir()
    if not aberto: return
    if tela.area != j.janela.area: tela.posicionar(j.janela.area,j.hud.toque)
    _ler_direcao()
    tela.queue_redraw()

func _ler_direcao() -> void:
    # Mantém a escolha por número ou mouse até que o direcional realmente se mova.
    var vetor: Vector2 = j.heroi.mira_arma()
    if not vetor.is_equal_approx(ultima_mira):
        ultima_mira = vetor
        tela.apontar(vetor)

func _atalho(id: int) -> void:
    var indice := tela.ARMAS.find(id)
    if indice >= 0: tela.highlight(indice)
    else: tela.atalho = id
    tela.queue_redraw()

func _toque(ui,e: InputEventScreenTouch) -> bool:
    if not e.pressed:
        if e.index == dedo:
            dedo = -1
            if e.canceled or arrastou: fechar(not e.canceled)
            else: toque_livre = true  # Um toque abre e deixa o polegar livre para escolher.
            return true
        if ui.dedos.has(e.index):
            ui.levantar(e.index)
            return true
        return aberto
    var pos: Vector2 = j.game_hud.button_coords(e.position) if j.game_hud else ui.para_base(e.position)
    if aberto:
        # Deixar o Viewport enviar o evento ao gui_input do setor.
        if e.position.distance_to(centro()) > 77.0 or e.position.distance_to(centro()) < 22.0:
            fechar()
        return true
    if pos.distance_to(BOTAO) < 16:
        if not bloqueio:
            dedo = e.index
            origem = e.position
            abrir()
        return true
    return false

func entrada(ui,e: InputEvent) -> bool:
    # O toque físico é tratado por índice para permitir arrastar ou tocar duas vezes.
    if e is InputEventAction and ui.toque and e.action==&"weapon_wheel": return true
    if e.is_action_released("weapon_wheel"):
        if Input.is_action_pressed("weapon_wheel"): return true
        if aberto:
            _ler_direcao()
            fechar(true)
        bloqueio = false
        return true
    if not permitido(): return false
    if e is InputEventScreenTouch and ui.toque: return _toque(ui,e)
    if e.is_action_pressed("weapon_wheel"):
        abrir()
        return true
    if not aberto: return false
    if e.is_action_pressed("pausar"):
        fechar()
        return true
    if e is InputEventKey and e.pressed and e.keycode >= KEY_1 and e.keycode <= KEY_3:
        _atalho(tela.ARMAS[e.keycode-KEY_1])
    elif e is InputEventJoypadButton and e.pressed and e.button_index in [JOY_BUTTON_LEFT_STICK,JOY_BUTTON_RIGHT_STICK]:
        _atalho(A.R.SKATE if e.button_index == JOY_BUTTON_LEFT_STICK else tela.ARMAS[(foco+1)%3])
    elif e is InputEventMouseMotion and e.device != -1 and dedo < 0:
        tela.apontar((e.position-centro())/53.0)
    elif e is InputEventScreenDrag and e.index == dedo:
        var v: Vector2 = e.position-centro()
        if v.length() <= 92.0:
            if v.length() >= 16.0:
                arrastou = true
                tela.apontar(v/50.0)
        elif e.position.distance_to(origem) >= 12.0:
            arrastou = true
            tela.apontar((e.position-origem)/36.0)
    elif e is InputEventMouseButton and e.pressed:
        if e.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]:
            tela.highlight(foco+(1 if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1))
    elif e is InputEventJoypadMotion or e is InputEventKey or e is InputEventJoypadButton:
        _ler_direcao()
    return true
