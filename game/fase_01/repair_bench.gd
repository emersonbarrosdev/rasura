class_name RepairBench
extends Area2D
## Um contato por passagem. Pular por cima não grava o jogador no ar.
signal ativada(jogador: CharacterBody2D, ponto: Vector2)
@export var full_heal := true
@export var full_skate_repair := true
@export var automatica := true
@export var acao: StringName = &"usar"
@export var acesa := Color("68ffce")
@export var espera := Color("ff9051")
var is_activated := false
var ativa: bool:
    get: return is_activated
@onready var status_light: PointLight2D = $Efeitos/Luz
@onready var particles: GPUParticles2D = $Efeitos/Faiscas
var dentro := false
@export var manual := false

func _ready() -> void:
    set_physics_process(not manual)
    marcar(false)

func _physics_process(_dt: float) -> void:
    var h := get_tree().get_first_node_in_group(&"player") as CharacterBody2D
    if h: avaliar(h)

func marcar(ligada: bool) -> void:
    is_activated = ligada
    $Efeitos.tonalidade(acesa if ativa else espera)
    queue_redraw()

func avaliar(h: CharacterBody2D) -> void:
    # A lista do servidor de física ainda pode refletir o tick anterior ao reinício.
    if not overlaps_body(h) or not $Contato.shape.get_rect().has_point($Contato.to_local(h.global_position+Vector2.UP)):
        dentro = false
        return
    if not h.is_in_group(&"player") or h.fim>0 or not h.is_on_floor(): return
    if not ((automatica and not dentro) or Input.is_action_just_pressed(acao)): return
    dentro = true
    var skate := h.get_node_or_null("SkateboardSystem")
    if full_skate_repair and skate: h.reparar_ferramentas(maxi(100, skate.max_durability))
    if full_heal and h.has_method("heal"): h.heal(999)
    h.last_safe_position = global_position
    if not is_activated:
        marcar(true)
        $Efeitos.emitir()
    var audio = get_node_or_null("/root/AudioManager")
    if audio: audio.play_sfx("repair_bench",0.025)
    ativada.emit(h, global_position)

func _draw() -> void:
    var led := acesa if ativa else espera
    var tinta := Color("100f1e")
    var caixa := Color("613141")
    draw_rect(Rect2(-21,-24,42,24),tinta)
    draw_rect(Rect2(-19,-22,38,18),caixa)
    for i in 3:
        var y := -20+i*5
        draw_rect(Rect2(-17,y,20,4),Color("271724"))
        draw_rect(Rect2(-15,y,16,1),Color("b65450"))
        draw_rect(Rect2(-10,y+1,6,1),Color("f8a275"))
    for x in [6,10,14]: draw_rect(Rect2(x,-19,2,12),tinta)
    draw_rect(Rect2(9,-44,4,20),tinta)
    draw_rect(Rect2(1,-48,20,20),tinta)
    draw_rect(Rect2(2,-47,18,18),led,false,1.0)
    if ativa:
        for i in 4: draw_rect(Rect2(6+i,-39+i,3,3),led)
        for i in 7: draw_rect(Rect2(9+i,-36-i,3,3),led)
    else:
        draw_rect(Rect2(6,-40,11,4),led)
        draw_rect(Rect2(10,-44,3,12),led)
    draw_rect(Rect2(-22,-26,44,4),tinta)
    draw_rect(Rect2(-21,-25,42,2),led)
    for i in 3:
        draw_rect(Rect2(-17+i*4,-31,3,5),Color("d4a077"))
    draw_rect(Rect2(-18,-32,12,2),Color("665369"))
    draw_rect(Rect2(-20,-3,40,1),led.darkened(0.5))
    for x in [-19,17]:
        draw_rect(Rect2(x,-22,2,19),Color("86404b"))
        for y in [-21,-6]: draw_rect(Rect2(x,y,2,1),Color("e39166"))
    for x in [4,8,12]:
        draw_rect(Rect2(x,-3,2,2),tinta)
        draw_rect(Rect2(x+1,-4,2,2),tinta)
    draw_rect(Rect2(-20,-24,40,1),Color("f9d3a7"))
    draw_rect(Rect2(5,-45,11,1),Color(led,0.35))
