class_name WeaponWheel
extends Control
## Índices públicos da roda. Os códigos salvos do Arsenal são independentes.
signal weapon_selected(weapon_index: int, weapon_name: String)
signal slot_pressed(index: int)

const I := preload("res://game/simbolos_87.gd")
const F := preload("res://assets/fontes/Jersey10-Regular.ttf")
const A := preload("res://game/arsenal_87.gd")
const ARMAS := [A.R.SKATE, A.R.IOIO, A.R.TACO]
const USOS := ["Arremesso e combo", "Alcance longo", "Quebra a guarda"]
const SETOR := TAU / 3.0
const C := Vector2(77,77)

@export_range(0.05, 1.0, 0.05) var slow_mo_scale := 0.25
@export var weapon_names: Array[String] = ["Skate","Io-iô","Taco de Beisebol"]
@onready var slots: Array[Control] = [$Slot0, $Slot1, $Slot2]
var selected_index := 0
var is_open := false
var anterior := 1.0
var heroi
var atalho := -1
var area := Rect2()
var toque := false

func _ready() -> void:
    hide()
    for i in slots.size():
        slots[i].gui_input.connect(_slot_input.bind(i))

func _slot_input(event: InputEvent, index: int) -> void:
    if not is_open: return
    if (event is InputEventScreenTouch and event.pressed and not event.canceled) or (
        event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and event.device != -1):
        slots[index].accept_event()
        highlight(index)
        slot_pressed.emit(index)

func open_wheel() -> void:
    if is_open: return
    anterior = Engine.time_scale
    Engine.time_scale = slow_mo_scale
    is_open = true
    var audio = get_node_or_null("/root/AudioManager")
    if audio: audio.set_bullet_time_audio(true)
    atalho = -1
    if heroi:
        selected_index = maxi(0, ARMAS.find(heroi.rua.equipamento))
    show()
    queue_redraw()

func close_wheel(confirmar := true) -> void:
    if not is_open: return
    is_open = false
    hide()
    Engine.time_scale = anterior
    var audio = get_node_or_null("/root/AudioManager")
    if audio: audio.set_bullet_time_audio(false)
    if confirmar and atalho < 0:
        weapon_selected.emit(selected_index, weapon_names[selected_index])

func _exit_tree() -> void:
    close_wheel(false)

func posicionar(retangulo: Rect2, mobile: bool) -> void:
    area = retangulo
    toque = mobile
    position = area.get_center().round() - C
    queue_redraw()

func sector(v: Vector2) -> int:
    # De -150° até -30° é o setor superior. As outras duas fatias têm 120°.
    return posmod(floori((v.angle() + PI * 0.5) / SETOR + 0.5), 3)

func apontar(v: Vector2) -> void:
    if v.length() >= 0.3: highlight(sector(v))

func highlight(index: int) -> void:
    atalho = -1
    selected_index = posmod(index,3)
    queue_redraw()

func texto(p: Vector2, s: String, tam: int, cor: Color) -> void:
    draw_string(F,(p-Vector2(96,0)).round(),s,HORIZONTAL_ALIGNMENT_CENTER,192,tam,cor)

func anel(ang: float, r1: float, r2: float, cor: Color) -> void:
    var pts := PackedVector2Array()
    for k in 33:
        pts.append(C+Vector2.from_angle(ang+(k/32.0-0.5)*(SETOR-3.0/r2))*r2)
    for k in range(32,-1,-1):
        pts.append(C+Vector2.from_angle(ang+(k/32.0-0.5)*(SETOR-3.0/r1))*r1)
    draw_colored_polygon(pts,cor)

func _draw() -> void:
    if not is_open or not heroi: return
    var arsenal = heroi.arsenal
    var pad := not Input.get_connected_joypads().is_empty()
    draw_rect(Rect2(area.position-position,area.size),Color("100815af"))
    draw_circle(C,77,Color("150d18eb"))
    for k in 3:
        var id: int = ARMAS[k]
        var ang := k * SETOR - PI * 0.5
        var ativo := atalho < 0 and k == selected_index
        var pos := (C+Vector2.from_angle(ang)*49).round()
        var tinta := I.LUME if ativo else Color("864057")
        anel(ang,25,76 if ativo else 73,tinta)
        anel(ang,26,73 if ativo else 72,Color("76253a") if ativo else Color("271523"))
        if heroi.rua.equipamento == id: anel(ang,23,25,I.ROSA)
        var dim := 24 if ativo else 18
        I.pintar(self,I.ARMAS[id],pos-Vector2(dim*0.5,dim*0.5+4),dim)
        if not arsenal.disponivel(id):
            draw_line(pos+Vector2(-10,5),pos+Vector2(10,-13),I.ROSA,2)
        var rotulo: String = ["SKATE","IO-IÔ","TACO"][k]
        if not toque and not pad: rotulo = str(k+1)+"  "+rotulo
        texto(pos+Vector2(0,16),rotulo,10,I.OSSO if ativo else Color("dcb4bb"))
    var foco: int = atalho if atalho >= 0 else ARMAS[selected_index]
    var valor: int = heroi.skate.current_durability if foco==A.R.SKATE else heroi.gear.durability[ARMAS.find(foco)]
    draw_circle(C,21,I.CARVAO)
    if valor >= 0:
        var capacidade: int = heroi.skate.max_durability if foco==A.R.SKATE else 100
        texto(C+Vector2(0,2),"%d/%d"%[valor,capacidade],11,I.OSSO)
        draw_rect(Rect2(C+Vector2(-12,6),Vector2(24,3)),I.VINHO)
        draw_rect(Rect2(C+Vector2(-12,6),Vector2(roundf(24.0*valor/capacidade),3)),I.ROSA if valor*4<=capacidade else I.LUME)
    else:
        I.pintar(self,I.ARMAS[foco],C-Vector2.ONE*10,20)
    var uso: String = USOS[selected_index]
    if valor == 0: uso = "Quebrou   /   Colete um reparo"
    elif foco == A.R.SKATE: uso = "Arremesso   /   %d pt"%heroi.skate.cost(heroi.gear.costs[0])
    var pe := C+Vector2(0,88)
    draw_rect(Rect2(pe-Vector2(73,11),Vector2(146,24)),I.CARVAO)
    draw_rect(Rect2(pe-Vector2(73,11),Vector2(2,24)),I.ROSA)
    texto(pe,arsenal.nome(foco),12,I.OSSO)
    texto(pe+Vector2(0,10),uso,9,I.LUME)
    if not toque:
        texto(C+Vector2(0,-82),"L3   Skate       R3   Trocar" if pad else "F   Montar       Q   Trocar",9,I.OSSO)
