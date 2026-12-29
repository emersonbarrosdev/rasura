extends Node2D
## Pai dos apoios estáticos, no mesmo mundo físico do jogador.
func barreira(corpo: StaticBody2D, area: Rect2, cima := false) -> void:
	var forma := CollisionShape2D.new()
	forma.shape = RectangleShape2D.new()
	forma.shape.size = area.size
	forma.one_way_collision = cima
	corpo.position = area.get_center()
	corpo.add_child(forma)
	add_child(corpo)
