extends Area2D
## Origem na margem esquerda, na altura da superfície.
@export var size := Vector2(228, 90)
var clock := 0.0

func _ready() -> void:
    var box := RectangleShape2D.new()
    box.size = size
    $CollisionShape2D.shape = box
    $CollisionShape2D.position = size * 0.5
    body_entered.connect(_enter)
    body_exited.connect(_leave)

func _enter(body: Node2D) -> void:
    if body.has_method("set_water"):
        body.set_water(self, true)

func _leave(body: Node2D) -> void:
    if body.has_method("set_water"):
        body.set_water(self, false)

func _process(delta: float) -> void:
    clock += delta
    queue_redraw()

func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO,size), Color("04b9dc40"))
    for i in range(0, int(size.x), 4):
        var y := roundf(sin(i * 0.18 + clock * 3.5))
        draw_rect(Rect2(i, y, 4, 2), Color("8bfff4"))
        if i % 28 == 0:
            draw_rect(Rect2(i, 6+y, 9, 1), Color("23e3f5"))
    for i in 17:
        var y := fposmod(i * 17.0 - clock * (8 + i%4), size.y)
        draw_rect(Rect2(6 + i*13 + 3*sin(y/6), y, 2, 2), Color("a4fffa99"))
