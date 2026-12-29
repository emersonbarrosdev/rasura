class_name MovingPlatform
extends AnimatableBody2D
## Origem no centro do topo. O transporte pertence ao move_and_slide do passageiro.
signal partiu(origem: Vector2, destino: Vector2)
@export var move_offset := Vector2(160,0)
@export_range(0.1, 10.0, 0.01) var move_duration := 2.0
@export_range(0.0, 3.0, 0.01) var wait_time := 0.5
@export var wait_for_player := false
@export var manual := false
@export var suave := true
var origem: Vector2
var viagem: Tween
var ativa := false
var largura: float
var anterior: Vector2

func _ready() -> void:
    sync_to_physics = true
    set_physics_process(not manual)
    origem = position
    largura = $Chapa.shape.size.x
    add_to_group(&"piso_vazado")
    reiniciar()

func _physics_process(dt: float) -> void:
    var h := get_tree().get_first_node_in_group(&"player") as CharacterBody2D
    avancar(h,dt)

func reiniciar() -> void:
    if viagem: viagem.kill()
    ativa = false
    constant_linear_velocity = Vector2.ZERO
    position = origem
    anterior = origem
    if not wait_for_player: partir()
    queue_redraw()

func partir() -> void:
    if ativa or move_offset.is_zero_approx(): return
    ativa = true
    viagem = create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
    viagem.pause() # O Distrito avança uma única vez por tick, inclusive em câmera lenta.
    if suave:
        viagem.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    viagem.tween_property(self, "position", origem+move_offset, move_duration).from(origem)
    viagem.tween_interval(wait_time)
    viagem.tween_property(self, "position", origem, move_duration).from(origem+move_offset)
    viagem.tween_interval(wait_time)
    partiu.emit(origem, origem+move_offset)
    queue_redraw()

func avancar(h: CharacterBody2D, dt: float) -> void:
    # O detector exclui passagem por baixo. Só o contato de cima liga o trilho.
    var detector := get_node_or_null("PlayerDetector") as Area2D
    if not ativa and h and (not detector or detector.overlaps_body(h)) and absf(to_local(h.global_position).y)<1 and h.is_in_group(&"player") and h.is_on_floor():
        for i in h.get_slide_collision_count():
            var contato := h.get_slide_collision(i)
            if contato.get_collider() == self and contato.get_normal().dot(Vector2.UP) > 0.85:
                partir()
                break
    if ativa and dt>0.0:
        # O corpo sincronizado recebe a posição do servidor antes de cada tick.
        # A próxima posição vai ao servidor para o passo seguinte. A velocidade
        # atual continua correta mesmo ao sair de uma pausa ou da roda de armas.
        constant_linear_velocity = (position-anterior)/dt
        anterior = position
        viagem.custom_step(dt)

func _draw() -> void:
    if largura<=0: return
    var x := -largura * 0.5
    var led := Color("6effe3") if ativa else Color("ffb679")
    draw_rect(Rect2(x,0,largura,11),Color("100e20"))
    draw_rect(Rect2(x+1,1,largura-2,7),Color("60314b"))
    draw_rect(Rect2(x,0,largura,2),led)
    draw_rect(Rect2(x+2,4,largura-4,4),Color("251a30"))
    for i in range(5,int(largura)-5,8):
        draw_line(Vector2(x+i-2,8),Vector2(x+i+1,4),Color("ac5861"),2)
    draw_rect(Rect2(x+5,9,largura-10,1),Color("9e4962"))
    for k in [-1,1]:
        var u: float = k * (largura*0.5-6)
        draw_rect(Rect2(u-4,3,8,9),Color("170f22"))
        draw_rect(Rect2(u-2,5,4,4),led)
        draw_rect(Rect2(u-2,5,3,1),Color.WHITE)
        for n in 3:
            draw_rect(Rect2(u+k*(n+2),6,1,1),Color(led,0.5-n*0.12))
