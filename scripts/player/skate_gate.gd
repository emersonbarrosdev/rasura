class_name SkateGate
extends Node
## Uma decisão por jogador. A sala fornece o piso padrão e a zona de maior
## prioridade prevalece enquanto houver contato. Empates favorecem a última entrada.
signal skate_blocked(reason: StringName)
signal availability_changed(allowed: bool)

@export var default_policy: BiomePolicy = preload("res://scripts/world/urban_dock.tres")
var active_policy: BiomePolicy:
    get: return _active_policy
var _active_policy: BiomePolicy
var _room_policy: BiomePolicy
var _zones: Dictionary[Area2D, BiomePolicy] = {}
var _cooldown_left := 0.0

func _ready() -> void:
    set_policy(null)

func set_policy(policy: BiomePolicy) -> void:
    _room_policy = policy if policy != null else default_policy
    _select_policy()

func enter_zone(zone: Area2D, policy: BiomePolicy) -> void:
    if policy == null or _zones.has(zone):
        return
    _zones[zone] = policy
    zone.tree_exiting.connect(leave_zone.bind(zone), CONNECT_ONE_SHOT)
    _select_policy()

func leave_zone(zone: Area2D) -> void:
    if not _zones.erase(zone):
        return
    var cleanup := leave_zone.bind(zone)
    if zone.tree_exiting.is_connected(cleanup):
        zone.tree_exiting.disconnect(cleanup)
    _select_policy()

func _select_policy() -> void:
    var next := _room_policy
    var priority := -INF
    for zone: Area2D in _zones:
        if zone.priority >= priority:
            next = _zones[zone]
            priority = zone.priority
    var was_allowed := can_mount_skate()
    _active_policy = next
    if was_allowed != can_mount_skate():
        availability_changed.emit(can_mount_skate())

func can_mount_skate() -> bool:
    return _active_policy != null and _active_policy.allow_skate

func try_request_skate(on_allowed: Callable = Callable()) -> bool:
    if not can_mount_skate():
        notify_blocked()
        return false
    if on_allowed.is_valid():
        on_allowed.call()
    return true

func notify_blocked() -> void:
    if can_mount_skate() or _cooldown_left > 0.0:
        return
    _cooldown_left = _active_policy.blocked_feedback_cooldown if _active_policy else 0.45
    skate_blocked.emit(&"biome_locked")

func _physics_process(delta: float) -> void:
    _cooldown_left = maxf(0.0, _cooldown_left - delta)
