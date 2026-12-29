extends CharacterBody2D
## Boneco de teste. A mesma cápsula recebe golpes e detecta a batida de skate.
signal defeated(feet: Vector2)
signal struck(damage: int, knocked_down: bool)
const LOOT := preload("res://scenes/combat/loot.tscn")
const REACTIONS := [&"contact", &"retreat", &"dodge"]
@export_enum("Contato","Recuo","Esquiva") var behavior := 0
@export var retreat_speed := 105.0
var home: Vector2
var hp := 60
var down := 0.0
var impact_pose := 0.0
var impact_origin := Vector2.ZERO
var impact_tick := -1
var flash := 0.0
var retreat := 0.0
var drops := 0
@export var guarding := false
var shock_left := 0.0

func blocks_attack() -> bool:
    return guarding and down <= 0

func receive_shockwave(dir: int) -> void:
    guarding = false
    retreat = 0.0
    shock_left = 0.12
    velocity.x = dir*185
    flash = 0.07

func _ready() -> void:
    home = global_position

func is_targetable() -> bool:
    return down <= 0.0 and is_inside_tree() and not is_queued_for_deletion()

func board_reaction(dir: int) -> StringName:
    if behavior != 0:
        velocity.x = dir * retreat_speed
        retreat = 0.16 if behavior == 1 else 0.23
    return REACTIONS[behavior]

func retreat_destination() -> float:
    return global_position.x + velocity.x * retreat

func take_hit(amount: int, dir: int, knockdown: bool) -> void:
    if not is_targetable() or blocks_attack():
        return
    hp = maxi(0, hp - amount)
    retreat = 0.0
    flash = 0.09
    if shock_left <= 0:
        velocity.x = dir * (145.0 if knockdown else 35.0)
    if knockdown or hp == 0:
        down = 2.15
        _drop("repair",dir*24)
        _drop(["special","stamina","life"][drops % 3],dir*50)
        drops += 1
    if hp == 0:
        defeated.emit(global_position)
    struck.emit(amount, down > 0.0)

func hold_defeat_pose(seconds: float) -> void:
    impact_tick = Engine.get_physics_frames()
    impact_origin = global_position
    impact_pose = maxf(impact_pose,seconds)

func _drop(kind: String, dx: int) -> void:
    var loot := LOOT.instantiate()
    loot.kind = kind
    get_parent().add_child(loot)
    loot.global_position = global_position + Vector2(dx,-14)

func _physics_process(delta: float) -> void:
    # Um hit antes de _physics_process ainda não teve sua primeira exposição.
    if impact_pose > 0 and Engine.get_physics_frames() != impact_tick:
        impact_pose = maxf(0.0,impact_pose-delta)
    flash = maxf(0, flash - delta)
    retreat = maxf(0, retreat - delta)
    if down > 0.0:
        down = maxf(0, down - delta)
        if down <= 0.0:
            hp = 60
    if shock_left > 0:
        shock_left = maxf(0,shock_left-delta)
        velocity.x = move_toward(velocity.x,0,1250*delta)
    elif retreat <= 0.0:
        var speed := clampf((home.x - global_position.x) * 5.0,-64.0,64.0) if down <= 0 and flash == 0 else 0.0
        velocity.x = move_toward(velocity.x,speed,850*delta)
    velocity.y = minf(velocity.y + 1400*delta,500.0)
    move_and_slide()
    queue_redraw()

func _draw() -> void:
    var hue: Color = [Color("ff633d"), Color("ff007f"), Color("ffcc50")][behavior]
    if flash > 0:
        hue = Color.WHITE
    var low := down > 0.0 and impact_pose <= 0.0
    # O desenho segura a pose no contato. A colisão e o recuo continuam normalmente.
    var hold := to_local(impact_origin) if impact_pose > 0.0 else Vector2.ZERO
    draw_set_transform(Vector2(0,-9) if low else hold,PI/2 if low else 0.0)
    draw_rect(Rect2(-7,-37,14,37),Color("0b1021"))
    draw_rect(Rect2(-6,-35,12,28),hue.darkened(.42))
    draw_rect(Rect2(-5,-34,8,26),hue)
    draw_rect(Rect2(-8,-32,16,5),Color("211931"))
    draw_rect(Rect2(-7,-31,9,2),Color.WHITE)
    for y in [-16,-12,-8]:
        draw_rect(Rect2(-6,y,12,2),Color("35223a"))
    draw_rect(Rect2(-10,-4,20,4),Color("52637a"))
    if blocks_attack():
        draw_arc(Vector2(0,-20),18,0,TAU,12,Color("97f3ff"),2)
    if not low:
        draw_rect(Rect2(-10,-43,20,2),Color("182237"))
        draw_rect(Rect2(-10,-43,roundf(hp/3.0),2),hue)
