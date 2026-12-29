extends Node
## Entrada da bancada e das salas de viagem. O teclado e o controle ficam
## no InputMap. Soltar um toque nunca solta a tecla de mesma ação.
signal inputs_cleared

@export_range(0.0, 0.25, 0.005) var jump_buffer_sec := 0.12
@export_range(0.0, 0.25, 0.005) var attack_buffer_sec := 0.10

var _actor: CharacterBody2D
var _held: Dictionary[StringName, bool] = {}
var _pending: Dictionary[StringName, bool] = {}
var _edges: Dictionary[StringName, bool] = {}
var _jump_left := 0.0
# Até duas batidas futuras. O relógio do lutador congela no impacto.
@export_range(0.10, 0.55, 0.01) var chain_buffer_sec := 0.50
var _attacks: Array[float] = []
var _cleared_frame := -1
var _clearing := false
var _focus_mask := 0
var _owns_pause := false

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    process_physics_priority = -100

func attach(player: CharacterBody2D) -> void:
    _actor = player
    jump_buffer_sec = player.jump_buffer
    cancel_touch()
    _reset_buffers()

func detach(player: CharacterBody2D) -> void:
    if _actor != player:
        return
    cancel_touch()
    _reset_buffers()
    _actor = null
    _focus_mask = 0
    _resume()

func set_touch(action: StringName, down: bool) -> void:
    if down:
        if get_tree().paused or _clearing or _held.has(action):
            return
        _held[action] = true
        _pending[action] = true
    else:
        _held.erase(action)

func held(action: StringName) -> bool:
    return _held.has(action) or Input.is_action_pressed(action)

func axis(negative: StringName, positive: StringName) -> float:
    var touch := int(_held.has(positive)) - int(_held.has(negative))
    return float(touch) if touch != 0 else Input.get_axis(negative, positive)

func pressed(action: StringName) -> bool:
    if _cleared_frame == Engine.get_physics_frames():
        return false
    return _edges.has(action) or Input.is_action_just_pressed(action)

func _physics_process(delta: float) -> void:
    if not is_instance_valid(_actor) or get_tree().paused:
        return
    # Conservar inclusive toques pressionados e soltos entre dois passos.
    var old := _edges
    _edges = _pending
    _pending = old
    _pending.clear()
    _jump_left = maxf(0.0, _jump_left - delta)
    if _actor.can_process():
        for i in range(_attacks.size()-1,-1,-1):
            _attacks[i] -= delta
            if _attacks[i] <= 0.000001:
                _attacks.remove_at(i)
    # Só o deslocamento a pé e a recuperação de um golpe aceitam fila.
    # Manobras de skate, escada e água recebem o comando imediato.
    if _actor.state != _actor.State.MOVE and _actor.state != _actor.State.ATTACK:
        _reset_buffers()
        return
    if pressed(&"jump"):
        _jump_left = jump_buffer_sec
    var linking: bool = _actor.state == _actor.State.ATTACK and _actor.attack in [&"combo_1",&"combo_2",&"kick"]
    if _actor.state == _actor.State.ATTACK and not linking:
        _attacks.clear()
    elif pressed(&"punch") and _attacks.size() < 2:
        _attacks.append(chain_buffer_sec if linking else attack_buffer_sec)

# O Player assume só o prazo restante. Não abre outra janela ao sair do hitstop.
func take_jump_window(body: CharacterBody2D, duration: float) -> float:
    if body != _actor:
        return duration if pressed(&"jump") else 0.0
    var remaining := _jump_left
    _jump_left = 0.0
    return remaining

func take_attack(body: CharacterBody2D) -> StringName:
    if body != _actor:
        # Os ensaios antigos sem HUD de arena ainda têm ações individuais.
        if pressed(&"punch"):
            return &"punch"
        return &"kick" if pressed(&"kick") else &""
    if _attacks.is_empty():
        return &""
    _attacks.pop_front()
    return &"punch"

func discard_attacks() -> void:
    _attacks.clear()

func _reset_buffers() -> void:
    _jump_left = 0.0
    discard_attacks()

func cancel_touch() -> void:
    _held.clear()
    _pending.clear()
    _edges.clear()

func clear_all_inputs(flush := true) -> void:
    if _clearing:
        return
    _clearing = true
    if flush:
        Input.flush_buffered_events()
    for action: StringName in InputMap.get_actions():
        if Input.is_action_pressed(action):
            Input.action_release(action)
    _cleared_frame = Engine.get_physics_frames()
    cancel_touch()
    _reset_buffers()
    if is_instance_valid(_actor):
        _actor.buffer_left = 0.0
        _actor.dash_buffer_left = 0.0
        _actor.dismount_requested = false
    inputs_cleared.emit()
    _clearing = false

func _notification(what: int) -> void:
    match what:
        NOTIFICATION_WM_WINDOW_FOCUS_OUT: _focus(1, false)
        NOTIFICATION_WM_WINDOW_FOCUS_IN: _focus(1, true)
        NOTIFICATION_APPLICATION_FOCUS_OUT: _focus(2, false)
        NOTIFICATION_APPLICATION_FOCUS_IN: _focus(2, true)
        NOTIFICATION_APPLICATION_PAUSED: _focus(4, false)
        NOTIFICATION_APPLICATION_RESUMED: _focus(4, true)

func _focus(bit: int, active: bool) -> void:
    if not is_inside_tree():
        return
    if active:
        if (_focus_mask & bit) == 0:
            return
        _focus_mask &= ~bit
        if _focus_mask == 0:
            clear_all_inputs()
            _resume()
        return
    clear_all_inputs()
    if not is_instance_valid(_actor):
        return
    _focus_mask |= bit
    if not get_tree().paused:
        _owns_pause = true
        get_tree().paused = true

func _resume() -> void:
    if _owns_pause:
        _owns_pause = false
        get_tree().paused = false
