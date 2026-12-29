extends SceneTree
## Usa a mesma sonda do APK de verificação. Não é distribuída no jogo.
func _initialize() -> void:
    start.call_deferred()

func start() -> void:
    change_scene_to_file("res://scenes/sandbox/playground_combate.tscn")
    await scene_changed
    root.get_node("PlaygroundCombate").add_child(preload("res://tests/gm_feel_probe.gd").new())
