extends Area2D
## A janela ativa consulta as hurtboxes já neste passo de física.
## Não depende do atraso de area_entered nem de sobreposições do passo anterior.
@onready var collider: CollisionShape2D = $CollisionShape2D

func contacts(center: Vector2, size: Vector2) -> Array[Area2D]:
    position = center
    collider.shape.size = size
    var query := PhysicsShapeQueryParameters2D.new()
    query.shape = collider.shape
    query.transform = collider.global_transform
    query.collision_mask = collision_mask
    query.collide_with_bodies = false
    query.collide_with_areas = true
    var found: Array[Area2D] = []
    for hit in get_world_2d().direct_space_state.intersect_shape(query):
        found.append(hit.collider)
    return found
