extends Area2D
## Só uma fenda marcada viaja. Um buraco comum devolve ao apoio nesta sala.
enum Route { RIFT, FALL, RETURN, PIT }
@export var route := Route.RIFT
@export var return_marker: StringName
@export var checkpoint_id: StringName
@export var seal_id: StringName
@export_range(1, 100, 1) var fall_damage := 25
@onready var level: LevelRoot = get_parent()

func _ready() -> void:
    body_entered.connect(_crossed)
    if route == Route.PIT:
        area_entered.connect(_fallen_enemy)
    _refresh.call_deferred()

func _refresh() -> void:
    if not seal_id.is_empty() and level.seal_completed(seal_id):
        monitoring = false
        hide()

# O Borrador tem corpo sem camada física. A hurtbox permite que ele
# caia por recuo e siga o mesmo ciclo de baixa e retorno do combate.
func _fallen_enemy(area: Area2D) -> void:
    var enemy := area.get_parent()
    if area.is_in_group(&"hurtboxes") and enemy.is_in_group(&"enemies") and enemy.has_method("take_hit"):
        enemy.take_hit.call_deferred(enemy.hp, -1)

func _crossed(body: Node2D) -> void:
    if body != level.hero or TransitionRouter.is_transitioning:
        return
    if not seal_id.is_empty() and level.seal_completed(seal_id):
        return
    match route:
        Route.PIT:
            InputRouter.clear_all_inputs(false)
            body.apply_hazard_damage.call_deferred(fall_damage, &"pit")
        Route.RETURN:
            level.return_to_city()
        Route.RIFT, Route.FALL:
            level.enter_underworld(return_marker, checkpoint_id, fall_damage if route == Route.FALL else 0)
