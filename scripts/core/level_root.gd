class_name LevelRoot
extends "res://scripts/world/level_handoff_receiver.gd"
## As salas usam o Player compartilhado. A posição de autoria é o spawn padrão.
const SUBMUNDO := "res://scenes/levels/submundo.tscn"
const QUEDA := "res://scenes/transitions/fall_loading_transition.tscn"

## Regra local da sala, nunca transportada pelo handoff.
@export var biome_policy: BiomePolicy
@export var standalone := false
@export_file("*.tscn") var default_return_scene: String
var _previous_process_mode := Node.PROCESS_MODE_INHERIT

func _ready() -> void:
    hero.skate_gate.set_policy(biome_policy)
    var incoming := TransitionRouter.consume_handoff_for_scene(scene_file_path)
    if standalone:
        return  # A bancada sempre começa com equipamento e vida locais.
    TransitionRouter.transition_started.connect(_suspend)
    TransitionRouter.transition_failed.connect(_resume)
    if incoming == null:
        TransitionRouter.solved_seals.clear()
        run_state.run_seed = randi()
        run_state.return_scene_path = default_return_scene
        return
    apply_handoff_state(incoming)

func _suspend() -> void:
    _previous_process_mode = process_mode
    process_mode = Node.PROCESS_MODE_DISABLED

func _resume(_target: String, _error: Error) -> void:
    process_mode = _previous_process_mode

func capture_handoff() -> RunHandoffState:
    var state := run_state.snapshot()
    state.hp = hero.gear.hp
    state.max_hp = hero.gear.max_hp
    state.facing = hero.facing
    # A sala controla o piso. A troca de mapa não troca nem conserta a arma.
    state.flags[&"gear"] = hero.gear.snapshot()
    return state

func enter_underworld(marker: StringName, checkpoint: StringName, fall_damage := 0) -> Error:
    var state := capture_handoff()
    state.return_scene_path = scene_file_path
    state.source_zone_id = checkpoint
    state.seal_id = &""
    state.seal_solved = false
    state.return_marker = marker
    state.checkpoint_id = checkpoint
    state.hp = maxi(0, state.hp - maxi(0, fall_damage))
    state.flags[&"fell"] = fall_damage > 0 or state.hp == 0
    return TransitionRouter.request_transition(SUBMUNDO, state, QUEDA if state.flags[&"fell"] else "")

func return_to_city() -> Error:
    var state := capture_handoff()
    return TransitionRouter.request_transition(state.return_scene_path, state)
