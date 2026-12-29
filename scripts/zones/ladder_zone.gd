extends Area2D
## A caixa ultrapassa o patamar para permitir a descida.
const RUNG_PX := 12
@export var height := 96.0

func _ready() -> void:
    var box := RectangleShape2D.new()
    box.size = Vector2(22, height + 18)
    $CollisionShape2D.shape = box
    $CollisionShape2D.position.y = -(height + 18.0) * 0.5
    body_entered.connect(_enter)
    body_exited.connect(_leave)

func _enter(body: Node2D) -> void:
    if body.has_method("set_ladder"):
        body.set_ladder(self, true)

func _leave(body: Node2D) -> void:
    if body.has_method("set_ladder"):
        body.set_ladder(self, false)

func _draw() -> void:
    # Duas empunhaduras sobre o patamar recebem as mãos no desembarque.
    for x in [-10, 8]:
        var top := -height - 2*RUNG_PX
        draw_rect(Rect2(x - 2,top - 2,6,2-top),Color("111224"))
        draw_rect(Rect2(x,top,3,-top),Color("59858d"))
        draw_rect(Rect2(x,top,1,-top),Color("bde3d2"))
        for j in [1,2]:
            draw_rect(Rect2(x-1,-height-j*RUNG_PX,5,3),Color("e9ab64"))
    for y in range(RUNG_PX,int(height),RUNG_PX):
        draw_rect(Rect2(-8,-y,16,4),Color("182537"))
        draw_rect(Rect2(-8,-y,16,2),Color("82c7c1"))
        draw_rect(Rect2(-8,-y,4,1),Color.WHITE)
