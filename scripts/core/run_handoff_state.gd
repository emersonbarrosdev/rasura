class_name RunHandoffState
extends RefCounted
## Dados de uma viagem. Nunca guarde referências aos nós da sala em flags.
var hp: int = 100
var max_hp: int = 100
var return_scene_path: String = ""
var return_marker: StringName = &""
var checkpoint_id: StringName = &""
var facing: int = 1
var run_seed: int = 0
var source_zone_id: StringName
var seal_id: StringName
var seal_solved := false
var flags: Dictionary = {}

func snapshot() -> RunHandoffState:
    var copy := RunHandoffState.new()
    copy.max_hp = maxi(1, max_hp)
    copy.hp = clampi(hp, 0, copy.max_hp)
    copy.return_scene_path = return_scene_path
    copy.return_marker = return_marker
    copy.checkpoint_id = checkpoint_id
    copy.facing = -1 if facing < 0 else 1
    copy.run_seed = run_seed
    copy.source_zone_id = source_zone_id
    copy.seal_id = seal_id
    copy.seal_solved = seal_solved
    copy.flags = flags.duplicate(true)
    return copy

func arrival_hp() -> int:
    # A queda fatal conserva o zero no registro. O renascimento segue a regra do cais.
    var limit := maxi(1, max_hp)
    return limit if hp <= 0 else mini(hp, limit)
