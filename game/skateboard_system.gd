class_name SkateboardSystem
extends Node
## Fonte única de durabilidade. A remada continua responsável pela aceleração.
signal durability_changed(current: int, max_val: int)
signal skateboard_broken
signal skateboard_repaired
signal emergency_used
var emergency_repairs := 0
var emergency_ready: bool:
    get: return emergency_repairs>0
var ceramic := false
var half_wear := 0

@export_range(1,500) var max_durability := 100
@export_range(0.0,400.0) var speed_bonus := 160.0
@export_range(1,100) var impact_wear := 25
var current_durability := 100
@onready var base_durability := max_durability
var is_equipped := false:
    set(value):
        is_equipped = value and current_durability>0
        if not is_equipped:
            grinding = false
            if audio: audio.set_skate_rolling(false)
var grinding := false
@onready var audio = get_node_or_null("/root/AudioManager")

func _ready() -> void:
    current_durability = max_durability

func toggle_skate() -> void:
    is_equipped = not is_equipped

func speed_limit(base: float) -> float:
    return base + speed_bonus if is_equipped else base

func update_rolling(grounded: bool, speed: float, base: float, paused: bool) -> void:
    if not audio: return
    var ratio := clampf(absf(speed)/maxf(1.0,speed_limit(base)),0.0,1.0)
    audio.set_skate_rolling(is_equipped and grounded and ratio>=0.05,ratio,paused)

func take_wear(amount: int) -> void:
    if is_equipped: spend(amount)

# Alterna 12 e 13 ao gastar 25. Consultar o custo não consome a fração.
func cost(amount: int) -> int:
    return (amount+half_wear) >> 1 if ceramic else amount

# Uma pranchada ou arremesso também consome a prancha que está na mão.
func spend(amount: int) -> void:
    if amount<=0 or current_durability<=0: return
    current_durability = maxi(0,current_durability-cost(amount))
    if ceramic: half_wear = (amount+half_wear) % 2
    if current_durability==0 and emergency_ready:
        emergency_repairs -= 1
        repair(max_durability)
        emergency_used.emit()
        return
    if current_durability==0:
        is_equipped = false
    durability_changed.emit(current_durability,max_durability)
    if current_durability==0: skateboard_broken.emit()

func set_capacity(limite: int) -> void:
    max_durability = maxi(1,limite)
    if not repair(max_durability):
        current_durability = max_durability
        durability_changed.emit(current_durability,max_durability)
    half_wear = 0

func repair(amount: int) -> bool:
    if amount<=0 or current_durability>=max_durability: return false
    var broken := current_durability==0
    current_durability = mini(max_durability,current_durability+amount)
    if current_durability==max_durability: half_wear = 0
    durability_changed.emit(current_durability,max_durability)
    if broken: skateboard_repaired.emit()
    return true
