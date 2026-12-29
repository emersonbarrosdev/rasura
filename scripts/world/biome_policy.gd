class_name BiomePolicy
extends Resource
## Dados compartilhados. O estado de contato e o intervalo ficam em cada SkateGate.
@export var biome_id: StringName = &"urban_dock"
@export var allow_skate: bool = true
@export_range(0.0, 3.0, 0.01, "or_greater") var blocked_feedback_cooldown := 0.45
