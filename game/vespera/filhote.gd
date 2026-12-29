extends CharacterBody2D
## Mariposas de tinta. Nascem fora do alcance imediato, perseguem e travam o bote.
signal mordeu(ponto: Vector2)
@export_range(80.0, 250.0) var rapidez := 151.0
@export var espera := 0.37
@export var sobrevida := 9.5
var tempo := 0.0
var bote := 0.0
var fase := 0.0
var alvo := Vector2.ZERO
var avisando := false
var abatida := false
var flash := preload("res://game/vespera/hit_flash.gd").new()

func cair(menos: bool) -> void:
    abatida = true
    avisando = false
    if menos:
        queue_free()
        return
    flash.piscar(self,Color.WHITE,0.1)
    queue_redraw()

func concluir(dt: float, menos: bool) -> void:
    flash.avancar(menos,dt)
    if not flash.alvo: queue_free()

func caixa() -> Rect2:
    return Rect2(global_position - Vector2(11,10), Vector2(22,20))

func avancar(dt: float, jogador: Vector2, dano: Rect2) -> void:
    if abatida: return
    tempo += dt
    if tempo >= sobrevida:
        queue_free()
        return
    var direcao := jogador - position
    if tempo < 0.4:
        position.y -= dt * 43.0
    elif avisando:
        bote -= dt
        if bote <= 0.0:
            avisando = false
            velocity = (alvo - position).normalized() * 250
            bote = 0.29
    elif bote > 0:
        position += velocity * dt
        bote -= dt
        if caixa().intersects(dano):
            mordeu.emit(global_position)
            queue_free()
    elif direcao.length() < 58:
        alvo = jogador
        avisando = true
        bote = espera
    else:
        var flutuar := Vector2(0, sin(tempo * 8 + fase) * 22)
        velocity = velocity.move_toward(direcao.normalized() * rapidez + flutuar, dt * 760)
        position += velocity * dt
    position.x = clampf(position.x, -291, 291)
    position.y = clampf(position.y, -206, -12)
    queue_redraw()

func _draw() -> void:
    var cor := Color("ff8746") if avisando else Color("baff39")
    if avisando:
        draw_dashed_line(Vector2.ZERO, alvo-position, cor, 1, 4)
    var asa := roundf(sin(tempo * 23 + fase) * 6)
    var zoom := smoothstep(0, 0.27, tempo)
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * zoom)
    for lado in [-1, 1]:
        var a := Vector2(lado*19, -9+asa)
        var b := Vector2(lado*10, 8+asa*0.55)
        var pontos := PackedVector2Array([Vector2(0,-3),a,Vector2(lado*17,asa),
            Vector2(lado*13,asa*0.6),Vector2(lado*15,5+asa*0.6),b,Vector2(0,10)])
        draw_colored_polygon(pontos, Color("40244e"))
        draw_polyline(pontos, Color("090920"), 2)
        draw_line(a, Vector2(lado*5,0), cor, 2)
        draw_line(a+Vector2(-lado*3,4),Vector2(lado*7,2),Color("54bea7"),2)
        draw_line(Vector2(lado*5,3), b, Color("fe55a0"), 2)
        draw_line(Vector2(lado*3,-5),Vector2(lado*7,-11),Color("ed823c"),2)
    draw_circle(Vector2.ZERO, 8, Color("080c20"))
    for lado in [-1,1]:
        draw_line(Vector2(lado*6,-3), Vector2(lado*2,1), cor, 3)
    draw_rect(Rect2(-1,6,2,3), Color("ffb344"))

func is_targetable() -> bool:
    return not abatida and not is_queued_for_deletion()

func board_reaction(_direction: int) -> StringName:
    return &"contact"

func take_hit(amount: int, _facing: int, _knock: bool) -> void:
    if not is_targetable(): return
    var arena = get_parent().get_parent()
    arena.derrotas_bando += 1
    arena.h.registrar_impacto()
    arena.jogo.distrito.feedback.mostrar(amount,global_position,global_position+Vector2.UP*22)
    cair(arena.menor)
