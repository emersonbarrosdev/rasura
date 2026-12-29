extends Area2D
## Normaliza o contato de uma área filha ou do corpo do treino geral.
static func resolve(collider: Node2D) -> CharacterBody2D:
    if collider is Area2D:
        if not collider.is_in_group(&"hurtboxes"):
            return null
        collider = collider.get_parent()
    if collider is CharacterBody2D and collider.is_in_group(&"enemies") and collider.has_method("is_targetable") and collider.is_targetable():
        return collider
    return null
