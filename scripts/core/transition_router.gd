extends Node
## Autoload. Só a raiz de destino consome o estado, durante seu _ready().
signal handoff_consumed(handoff: RunHandoffState)
signal transition_started
signal transition_failed(target_scene: String, error: Error)
signal scene_ready_for_handoff(handoff: RunHandoffState)

const WAKE_TIMEOUT_MS := 5000
var pending_handoff: RunHandoffState = null
var is_transitioning := false
var _accepting := false
var _target_path := ""
# Espelho dos selos da tentativa recebida, sem salvar progresso entre sessões.
var solved_seals: Dictionary = {}
var _curtain: Node
var _awake := false

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS

func request_handoff_transition(path: String, state: RunHandoffState, overlay: String = "") -> Error:
    if state == null or state.hp <= 0:
        return ERR_INVALID_PARAMETER
    return request_transition(path, state, overlay)

func request_transition(target_scene: String, handoff: RunHandoffState, transition_scene: String = "") -> Error:
    if is_transitioning:
        return ERR_BUSY
    if handoff == null or target_scene.is_empty():
        return ERR_INVALID_PARAMETER
    for path in [target_scene, transition_scene]:
        if not path.is_empty() and not ResourceLoader.exists(path, "PackedScene"):
            return ERR_FILE_NOT_FOUND

    is_transitioning = true
    _target_path = target_scene
    pending_handoff = handoff.snapshot()
    _release_inputs()
    # Uma Area2D pode solicitar a viagem enquanto a física está emitindo contatos.
    _travel.call_deferred(target_scene, transition_scene)
    return OK

func consume_handoff() -> RunHandoffState:
    return consume_handoff_for_scene(_target_path)

func consume_handoff_for_scene(path: String) -> RunHandoffState:
    # Na descida, return_scene_path ainda é a cidade. Confira o destino do pedido.
    if not _accepting or path != _target_path or pending_handoff == null:
        return null
    var state := pending_handoff.snapshot()
    pending_handoff = null
    solved_seals = state.flags.get(&"solved_seals", {}).duplicate(true)
    if state.seal_solved and not state.seal_id.is_empty():
        solved_seals[state.seal_id] = true
    state.flags[&"solved_seals"] = solved_seals.duplicate(true)
    handoff_consumed.emit(state.snapshot())
    return state

# A cortina autoriza a troca. Só _travel possui o PackedScene carregado.
func commit_packed_scene(sender: Node, target: String) -> void:
    if not is_transitioning or _awake or target != _target_path:
        return
    if is_instance_valid(_curtain) and sender == _curtain:
        _awake = true

func _load_scene(path: String) -> PackedScene:
    if ResourceLoader.load_threaded_request(path, "PackedScene") != OK:
        return null
    while ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
        await get_tree().process_frame
    if ResourceLoader.load_threaded_get_status(path) != ResourceLoader.THREAD_LOAD_LOADED:
        return null
    return ResourceLoader.load_threaded_get(path) as PackedScene

func _travel(target: String, transition: String) -> void:
    transition_started.emit()
    # A cortina pertence ao autoload. Um erro de leitura preserva a sala de origem.
    if not transition.is_empty():
        var overlay := await _load_scene(transition)
        if not overlay or not overlay.can_instantiate():
            _fail(target, ERR_CANT_OPEN)
            return
        _curtain = overlay.instantiate()
        if not _curtain:
            _fail(target, ERR_CANT_CREATE)
            return
        _curtain.process_mode = Node.PROCESS_MODE_ALWAYS
        if _curtain.has_method(&"configure_handoff"):
            _curtain.configure_handoff(target, pending_handoff.snapshot())
        add_child(_curtain)

    var destination := await _load_scene(target)
    if not destination or not destination.can_instantiate():
        _fail(target, ERR_CANT_OPEN)
        return
    if not transition.is_empty():
        var deadline := Time.get_ticks_msec() + WAKE_TIMEOUT_MS
        while not _awake:
            if not is_instance_valid(_curtain) or Time.get_ticks_msec() >= deadline:
                _fail(target, ERR_TIMEOUT)
                return
            await get_tree().process_frame

    # A Godot 4.8 permite validar a raiz antes de descartar a sala de origem.
    var level := destination.instantiate()
    if not level is LevelRoot:
        if level:
            level.free()
        _fail(target, ERR_UNCONFIGURED)
        return
    _release_inputs()
    var error := get_tree().change_scene_to_node(level)
    if error != OK:
        level.free()
        _fail(target, error)
        return
    # A origem já saiu da árvore. O destino receberá _ready no fim do quadro.
    var delivered := pending_handoff.snapshot()
    _accepting = true
    await get_tree().scene_changed
    if pending_handoff != null:
        _fail(target, ERR_UNCONFIGURED)
        return
    delivered.flags[&"solved_seals"] = solved_seals.duplicate(true)
    _finish()
    scene_ready_for_handoff.emit(delivered)

func _finish() -> void:
    if is_instance_valid(_curtain):
        _curtain.queue_free()
    _curtain = null
    _awake = false
    _target_path = ""
    _accepting = false
    pending_handoff = null
    is_transitioning = false

func _fail(target: String, error: Error) -> void:
    _finish()
    transition_failed.emit(target, error)

func _notification(what: int) -> void:
    if what in [NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_FOCUS_OUT]:
        _release_inputs()

func _release_inputs() -> void:
    InputRouter.clear_all_inputs(false)
