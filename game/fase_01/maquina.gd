extends Node2D
## Gabinete sem colisão. O letreiro só acende ao alcance do Herói.
const I := preload("res://game/simbolos_87.gd")
const F := preload("res://assets/fontes/Jersey10-Regular.ttf")
var perto := false
var toque := false

func acender(ativa: bool, touch: bool) -> void:
    if perto==ativa and toque==touch: return
    perto = ativa
    toque = touch
    queue_redraw()

func _ready() -> void:
    z_index = 2
    texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _r(x:int,y:int,w:int,h:int,c:Color) -> void:
    draw_rect(Rect2(x,y,w,h),c)

func _draw() -> void:
    var metal := Color("392235")
    var luz := I.ROSA if perto else I.ACO
    _r(-15,-2,31,2,I.CARVAO)
    _r(-13,-55,24,54,I.CARVAO)
    _r(-11,-56,20,2,metal)
    _r(-12,-53,4,50,metal)
    _r(-8,-54,22,10,I.CARVAO)
    _r(-7,-53,20,7,luz)
    for i in 3:
        _r(-6+i*6,-52,3,4,I.VINHO)
        _r(-5+i*6,-52,3,2,I.OSSO)
    _r(-7,-44,17,19,metal)
    _r(-5,-42,14,15,I.CARVAO)
    _r(-4,-41,12,12,Color("742344"))
    for i in 6: _r(-4,-41+i*2,12,1,I.VINHO)
    _r(0,-39,5,8,I.ROSA)
    _r(-2,-37,9,4,I.ROSA)
    _r(1,-38,2,6,I.OSSO)
    _r(-8,-25,23,5,I.CARVAO)
    _r(-7,-25,21,2,luz)
    _r(0,-29,1,4,I.ACO)
    _r(-1,-30,3,3,I.LUME)
    _r(8,-26,4,1,I.OSSO)
    _r(-7,-20,16,17,metal)
    _r(0,-18,6,8,I.CARVAO)
    _r(2,-17,2,4,I.LUME)
    for i in 3: _r(-6,-10+2*i,4,1,I.CARVAO)
    _r(-11,-43,1,39,luz)
    if perto:
        _r(-35,-76,70,15,I.CARVAO)
        _r(-34,-76,68,1,I.ROSA)
        _r(-2,-61,5,2,I.ROSA)
        draw_string(F,Vector2(-35,-65),"FLIPERAMA" if toque else "E   FLIPERAMA",HORIZONTAL_ALIGNMENT_CENTER,70,12,I.OSSO)

func ficha(ponto: Vector2, h: CharacterBody2D, reduzir: bool) -> void:
    var moeda := Node2D.new()
    add_child(moeda)
    moeda.z_index = 6
    moeda.global_position = ponto+Vector2.UP*25
    moeda.draw.connect(func():
        moeda.draw_rect(Rect2(-3,-6,6,12),I.CARVAO)
        moeda.draw_rect(Rect2(-5,-4,10,8),I.CARVAO)
        moeda.draw_rect(Rect2(-4,-3,8,6),I.LUME)
        moeda.draw_rect(Rect2(-2,-5,4,10),I.LUME)
        moeda.draw_rect(Rect2(-1,-3,2,6),I.VINHO)
        moeda.draw_rect(Rect2(-3,-3,1,4),I.OSSO))
    var anim := moeda.create_tween()
    anim.tween_property(moeda,"position:y",moeda.position.y-(5 if reduzir else 21),0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    if not reduzir:
        anim.tween_property(moeda,"global_position",h.global_position+Vector2.UP*24,0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
    anim.tween_property(moeda,"modulate:a",0.0,0.12)
    anim.tween_callback(moeda.queue_free)

func onda(ponto: Vector2, raio: float, cor: Color, reduzir: bool) -> void:
    var anel := Line2D.new()
    add_child(anel)
    anel.z_index = 5
    anel.global_position = ponto
    anel.width = 1 if reduzir else 2
    anel.default_color = cor
    anel.closed = true
    for i in 24:
        var r := raio*(0.83 if i%2==1 and not reduzir else 1.0)
        anel.add_point((Vector2.RIGHT.rotated(TAU*i/24.0)*r).round())
    var anim := anel.create_tween().set_parallel()
    if not reduzir: anim.tween_property(anel,"scale",Vector2.ONE,0.14).from(Vector2.ONE*0.22)
    anim.tween_property(anel,"modulate:a",0.0,0.23)
    anim.chain().tween_callback(anel.queue_free)
