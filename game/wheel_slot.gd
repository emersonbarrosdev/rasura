extends Control
## A região tocável acompanha o setor inteiro, inclusive a borda, sem sobrepor os vizinhos.
func _has_point(point: Vector2) -> bool:
    var delta := point - size * 0.5
    return delta.length() >= 22.0 and delta.length() <= 77.0 and get_parent().sector(delta) == get_index()
