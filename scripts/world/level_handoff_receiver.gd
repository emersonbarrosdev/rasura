extends Node2D
## Base de LevelRoot. O identificador do marcador nunca é interpretado como caminho.
@export var markers: Node2D
@onready var hero := $Fighters/Player
var run_state := RunHandoffState.new()

func apply_handoff_state(incoming: RunHandoffState) -> void:
    run_state = incoming.snapshot()
    if markers and not run_state.return_marker.is_empty():
        # IDs literais. Nunca interpretar o identificador como um caminho de nós.
        for point in markers.get_children():
            if point is Marker2D and point.name == run_state.return_marker:
                hero.global_position = point.global_position
                break
    hero.velocity = Vector2.ZERO
    hero.last_safe = hero.global_position
    hero.visual.floor_y = hero.global_position.y
    hero.gear.max_hp = run_state.max_hp
    hero.gear.hp = run_state.arrival_hp()
    if run_state.flags.has(&"gear"):
        hero.gear.restore(run_state.flags[&"gear"])
    hero.facing = run_state.facing
    hero.sprite.flip_h = hero.facing < 0
    hero.reset_physics_interpolation()


func seal_completed(id: StringName) -> bool:
    return (run_state.seal_id == id and run_state.seal_solved) or run_state.flags.get(&"solved_seals", {}).has(id)
