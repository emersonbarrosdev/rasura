extends "res://scripts/player_sheet_controller.gd"
## Regras rápidas de ensaio, restritas à cena do skate.
@export_range(0,100) var initial_durability := 30
@export_range(1,100) var throw_cost := 15
@export_range(1,100) var energy_cost := 35
var blocked := 0.0

func _ready() -> void:
    super()
    gear.mode = Mode.SKATE
    gear.durability[Mode.SKATE] = initial_durability
    gear.costs[Mode.SKATE] = throw_cost
    gear.special_cost = energy_cost

func equip(_slot: Loadout.Mode) -> bool:
    return false

func try_special() -> bool:
    if gear.durability[Mode.SKATE] <= 0:
        blocked = 0.36
    return super()

func _physics_process(delta: float) -> void:
    blocked = maxf(0,blocked-delta)
    if state == State.MOVE:
        gear.special = minf(100.0,gear.special + 18*delta)
        if Input.is_action_just_pressed(&"ride") and gear.durability[Mode.SKATE]==0:
            blocked = 0.36
    super(delta)
