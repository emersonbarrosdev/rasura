extends AnimatedSprite2D
## Vincule o balão do interlocutor no Inspetor. Sem fala, o retrato não processa.
@export var bubble: CanvasItem

func _ready() -> void:
    if is_instance_valid(bubble):
        bubble.visibility_changed.connect(_sync)
        bubble.tree_exiting.connect(_stop_talk)
    _sync()

func _sync() -> void:
    if is_instance_valid(bubble) and bubble.is_visible_in_tree():
        play(&"portrait_talk")
    else:
        _stop_talk()

func _stop_talk() -> void:
    stop()
    animation = &"portrait_idle"
