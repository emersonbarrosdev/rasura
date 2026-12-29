extends CanvasLayer
## A animação informa seu término. O roteador aguarda também a carga do destino.
@onready var animation: AnimationPlayer = $AnimationPlayer

var ascending := false
var _target := ""

func configure_handoff(target: String, handoff: RunHandoffState) -> void:
    _target = target
    ascending = handoff.seal_solved and target == handoff.return_scene_path

func _ready() -> void:
    animation.animation_finished.connect(_finished)
    if ascending:
        animation.play(&"ascend")
    else:
        animation.play(&"wake_up")

func _finished(clip: StringName) -> void:
    if clip == (&"ascend" if ascending else &"wake_up"):
        TransitionRouter.commit_packed_scene(self, _target)
