class_name BiomeZone
extends Area2D
## Sensor sem colisão sólida. A prioridade do Area2D resolve áreas sobrepostas.
@export var policy: BiomePolicy

func _ready() -> void:
    body_entered.connect(_enter_body)
    body_exited.connect(_exit_body)

func _enter_body(body: Node2D) -> void:
    var gate := body.get_node_or_null("SkateGate") as SkateGate
    if gate:
        gate.enter_zone(self, policy)

func _exit_body(body: Node2D) -> void:
    var gate := body.get_node_or_null("SkateGate") as SkateGate
    if gate:
        gate.leave_zone(self)
