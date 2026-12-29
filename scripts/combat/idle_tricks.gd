extends Node
## A espera pertence ao relógio do jogador. A pose não bloqueia a física,
## não move a cápsula e não consome uma carga do especial.
signal screen_booger_splat

const FLIP := &"idle_kickflip"
const SHOVE := &"idle_shove_it"
const LOOK := &"idle_look_around"
const FLICK := &"idle_nose_pick"
const MOUNTED := {
    FLIP: &"ride_kickflip", SHOVE: &"ride_shove_it",
    LOOK: &"ride_look_around", FLICK: &"ride_nose_pick",
}

@export_range(0.1, 120.0, 0.1) var initial_wait_time := 20.0
@export_range(0.0, 10.0, 0.1) var between_tricks_delay := 2.0
@export var idle_actions: Array[StringName] = [FLIP, SHOVE, LOOK, FLICK]

var elapsed := 0.0
var current_action := &""
var _last := &""
var _queue: Array[StringName] = []
var _rng := RandomNumberGenerator.new()
var _mounted := false
var _player: CharacterBody2D
var _sprite: AnimatedSprite2D

func setup(player: CharacterBody2D, sprite: AnimatedSprite2D) -> void:
    _player = player
    _sprite = sprite
    _sprite.animation_finished.connect(_finished)

func is_active() -> bool:
    return current_action != &""

func _input(event: InputEvent) -> void:
    observe(event)

func observe(event: InputEvent) -> void:
    if not is_instance_valid(_player) or not _player.visual.can_process():
        return
    if event is InputEventJoypadMotion:
        if absf(event.axis_value) <= 0.24: return
    elif not event.is_pressed() and not event is InputEventScreenDrag:
        return
    reset_cycle()

func _release_pose() -> void:
    var owned := is_active() and _sprite.animation == current_action
    current_action = &""
    _player.visual.idle_clip = &"idle"
    if owned:
        if _player.state == _player.State.RIDE:
            _player._pose(&"skate_ride",0.0)
        else:
            _player._pose(&"idle")

func reset_cycle() -> void:
    if is_active(): _release_pose()
    _queue.clear()
    elapsed = 0.0

func _available(action: StringName) -> bool:
    if action in [FLIP, SHOVE] and (not _player.skate_gate.can_mount_skate() or _player.gear.durability[_player.Mode.SKATE] <= 0):
        return false
    var clip: StringName = MOUNTED.get(action,&"") if _mounted else action
    var bank := _sprite.sprite_frames
    return bank.has_animation(clip) and bank.get_frame_count(clip)>0 \
        and bank.get_animation_speed(clip)>0.0 and not bank.get_animation_loop(clip)

func _shuffle() -> void:
    for action in idle_actions:
        if _available(action) and action not in _queue:
            _queue.append(action)
    # O primeiro gesto de cada rodada é uma manobra, quando há prancha.
    for i in range(_queue.size()-1,0,-1):
        var j := _rng.randi_range(0,i)
        var tmp := _queue[i]
        _queue[i] = _queue[j]
        _queue[j] = tmp
    for action in _queue:
        if action in [FLIP,SHOVE] and action != _last:
            _queue.erase(action)
            _queue.push_front(action)
            break
    if _queue.size()>1 and _queue.front()==_last:
        _queue.push_back(_queue.pop_front())

func tick(delta: float, resting: bool, mounted: bool) -> void:
    if not resting or Input.is_anything_pressed():
        reset_cycle()
        return
    if _mounted != mounted:
        reset_cycle()
        _mounted = mounted
    if is_active():
        if _sprite.animation != current_action or not _available(_last):
            reset_cycle()
        return
    elapsed += delta
    var delay := initial_wait_time if _queue.is_empty() else between_tricks_delay
    if elapsed + 0.000001 < delay:
        return
    elapsed = 0.0
    if _queue.is_empty(): _shuffle()
    while not _queue.is_empty():
        var action: StringName = _queue.pop_front()
        if not _available(action): continue
        _last = action
        current_action = MOUNTED[action] if mounted else action
        _player.visual.idle_clip = current_action
        _player._pose(current_action)
        return

func _finished() -> void:
    if not is_active() or _sprite.animation != current_action: return
    var flick := _last == FLICK
    _release_pose()
    if flick: screen_booger_splat.emit()
