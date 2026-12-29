extends RefCounted

enum Mode { SKATE, YOYO, BAT }
const MAX_DURABILITY := 100
var mode := Mode.SKATE
var costs := [12, 8, 10]
var special_cost := 25.0
var durability := [100, 100, 100]
var max_hp := 100
var hp := 100
var stamina := 100.0
var special := 100.0
var adrenaline := 50

func snapshot() -> Dictionary:
    return {"mode": mode, "adrenaline": adrenaline, "special": special, "stamina": stamina, "durability": durability.duplicate()}

func restore(data: Dictionary) -> void:
    adrenaline = clampi(data.get("adrenaline",adrenaline),0,100)
    mode = clampi(data.get("mode", mode), Mode.SKATE, Mode.BAT) as Mode
    special = clampf(data.get("special", special), 0, 100)
    stamina = clampf(data.get("stamina", stamina), 0, 100)
    var wear: Array = data.get("durability", [])
    for i in mini(wear.size(), durability.size()):
        durability[i] = clampi(wear[i], 0, MAX_DURABILITY)

func spend_special() -> bool:
    if durability[mode] <= 0 or special < special_cost:
        return false
    special -= special_cost
    durability[mode] = maxi(0, durability[mode] - costs[mode])
    return true

func hurt(amount: int) -> int:
    var lost := clampi(amount,0,hp)
    hp -= lost
    return lost

func repair(slot: Mode, amount: int) -> void:
    durability[slot] = clampi(durability[slot] + amount, 0, MAX_DURABILITY)

func collect(kind: StringName) -> bool:
    match kind:
        &"life":
            if hp == max_hp:
                return false
            hp = mini(max_hp, hp + 30)
        &"stamina":
            if stamina >= 100.0:
                return false
            stamina = minf(100.0, stamina + 45.0)
        &"special":
            if special >= 100.0:
                return false
            special = minf(100.0, special + 50.0)
        &"repair":
            if durability.min() >= MAX_DURABILITY:
                return false
            for slot in durability.size():
                repair(slot, 40)
        _:
            return false
    return true
