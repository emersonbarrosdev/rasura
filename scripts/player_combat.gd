extends "res://scripts/player.gd"
## Variante da sala de combate. MOVE delega todo o passo ao Player original.
# A 30 FPS a sola chega à frente no 4º quadro e estende nos dois seguintes.
# A física determina a janela mesmo quando a tela descarta um desenho.
const KICK_START := 9.0 / 60.0
const KICK_END := 12.0 / 60.0
# Um tick de folga mantém a guarda quando o hitstop interrompe a exposição.
const KICK_DURATION := 10.0 / 30.0 + 1.0 / 60.0
const FLYING_END := 16.0 / 60.0
const FLYING_DURATION := 12.0 / 30.0

const FSM := preload("res://scripts/combat/state_machine.gd")
const State := FSM.State
const Loadout := preload("res://scripts/combat/loadout.gd")
const Mode := Loadout.Mode
const Actions := preload("res://scripts/combat/actions.gd")
const Hurtbox := preload("res://scripts/combat/hurtbox.gd")
const Board := preload("res://scenes/combat/skate_projectile.tscn")
const DECK := 8
const FOE := 4
const STAND_HEIGHT := 40.0
const CROUCH_HEIGHT := 29.0

signal hit_confirmed
signal action_changed(next: int)
signal respawned(point: Vector2)
signal picked_up(kind: StringName)
signal overdrive_triggered(center: Vector2)

@export_group("Jaqueta vermelha")
@export var has_red_jacket := false
@export_range(0,100,1) var jacket_hp_bonus := 30
@export_range(0.0,1.0,0.01) var jacket_damage_reduction := 0.25
@export_range(16.0,96.0,1.0) var jacket_radius := 48.0
var jacket_overdrive_charges := 0
var protected_targets: Array[Node2D] = []


@export_group("Combate")
@export var initial_mode := Mode.SKATE
@export var throw_range := 156.0
@export var contact_window := 0.40
@export var approach_speed := 620.0
@export var approach_time := 0.31
@export_range(10.0,26.0) var combo_distance := 14.0
@export var ride_speed := 235.0
@export var bail_speed := 0.0
@export var bail_duration := 0.67
@export var direct_hit_only := false
@export_group("Travessia")
@export var oxygen_seconds := 6.0
@export var climb_speed := 90.0
@export var swim_speed := 114.0
@export_range(4.0,23.0,0.5) var float_depth := 16.0

@onready var capsule: CollisionShape2D = $CollisionShape2D
@onready var effects := $CombatEffects
var machine := FSM.new()
var gear := Loadout.new()
var action_locked: bool:
    get: return machine.action_locked
var state: int:
    get: return machine.state
@onready var skate_gate: SkateGate = $SkateGate

var ladder: Area2D
var water: Area2D
var oxygen := 0.0
var last_safe := Vector2.ZERO
var attack := &""
var flying_kick := false
var hits: Array[Node2D] = []
var target: CharacterBody2D
var cast: Area2D
var sliding_board: Area2D
var dismount_requested := false
var combo_step := -1
var upright := CapsuleShape2D.new()
var hit_shape := RectangleShape2D.new()

func _ready() -> void:
    super()
    Actions.install()
    gear.mode = initial_mode
    oxygen = oxygen_seconds
    last_safe = global_position
    capsule.shape = capsule.shape.duplicate()
    upright.height = STAND_HEIGHT
    upright.radius = capsule.shape.radius
    collision_mask |= DECK
    floor_probe.collision_mask = collision_mask
    visual.sprite.play(&"idle")
    machine.entered.connect(_entered)
    skate_gate.availability_changed.connect(_on_skate_availability)
    if has_red_jacket:
        _apply_jacket()

# O canal volta a MOVE antes da animação de saída. A cápsula, o apoio
# e a velocidade continuam sob a física normal, inclusive no ar.
func _on_skate_availability(allowed: bool) -> void:
    if allowed or state not in [State.RIDE, State.AIR_KICK, State.THROW, State.SPECIAL_DASH, State.COMBO]:
        return
    var mounted := state == State.RIDE
    if state == State.SPECIAL_DASH:
        # O impulso de aproximação pertence ao especial, não ao passo seguinte.
        velocity.x = clampf(velocity.x, -run_speed, run_speed)
    _cancel_projectiles()
    if mounted and is_on_floor():
        if visual.sprite.animation != &"skate_dismount":
            _dismount()
    else:
        visual.sync_motion(velocity, facing, is_on_floor(), false, 0.0, false)
    skate_gate.notify_blocked()

func set_ladder(zone: Area2D, active: bool) -> void:
    if active:
        ladder = zone
    elif ladder == zone:
        ladder = null

func set_water(zone: Area2D, active: bool) -> void:
    if active:
        water = zone
    elif water == zone:
        water = null

func collect_item(kind: StringName) -> bool:
    if state in [State.DROWN, State.DEATH]:
        return false
    if kind == &"red_jacket":
        if not equip_red_jacket():
            return false
    elif not gear.collect(kind):
        return false
    picked_up.emit(kind)
    effects.burst(Vector2(0,-18), Color("00f0ff"))
    return true

func equip_red_jacket() -> bool:
    if has_red_jacket:
        return false
    has_red_jacket = true
    _apply_jacket()
    return true

func _apply_jacket() -> void:
    gear.max_hp += jacket_hp_bonus
    gear.hp = mini(gear.max_hp,gear.hp+jacket_hp_bonus)
    jacket_overdrive_charges = 1
    visual.set_jacket_palette(Color("ff2244"))

func apply_incoming_damage(amount: int) -> int:
    var ratio := 1.0-jacket_damage_reduction if has_red_jacket else 1.0
    return gear.hurt(roundi(maxi(0,amount)*ratio))

func _overdrive(primary: Node2D, direction: int) -> void:
    if not has_red_jacket or jacket_overdrive_charges <= 0 or not is_instance_valid(primary):
        return
    jacket_overdrive_charges -= 1
    var center := primary.global_position + Vector2.UP*20
    var circle := CircleShape2D.new()
    circle.radius = jacket_radius
    var query := PhysicsShapeQueryParameters2D.new()
    query.shape = circle
    query.transform = Transform2D(0,center)
    query.collision_mask = FOE
    query.collide_with_areas = true
    var affected: Array[Node2D] = [primary]
    var space := get_world_2d().direct_space_state
    for hit in space.intersect_shape(query):
        var body := Hurtbox.resolve(hit.collider)
        if body == null or body in affected:
            continue
        var ray := PhysicsRayQueryParameters2D.create(center,body.global_position+Vector2.UP*20,1)
        if space.intersect_ray(ray).is_empty():
            affected.append(body)
    for body in affected:
        var dx := body.global_position.x-center.x
        if body.has_method("receive_shockwave"):
            body.receive_shockwave(direction if is_zero_approx(dx) else int(signf(dx)))
    if state == State.RIDE:
        protected_targets.assign(affected)
    effects.shockwave(center,jacket_radius)
    overdrive_triggered.emit(center)

func apply_repair(slot: Loadout.Mode, amount: int) -> void:
    gear.repair(slot, amount)

func can_start_action() -> bool:
    return not action_locked and state == State.MOVE and dash_left <= 0 and not is_instance_valid(sliding_board)

func equip(slot: Loadout.Mode) -> bool:
    if not can_start_action():
        return false
    if slot == Mode.SKATE and not skate_gate.try_request_skate():
        return false
    gear.mode = slot
    return true

func _entered(next: int) -> void:
    dismount_requested = false
    if next != State.RIDE:
        protected_targets.clear()
    hits.clear()
    combo_step = -1
    if next != State.MOVE:
        buffer_left = 0
        dash_buffer_left = 0
        dash_left = 0
        releasing_dash = false
        visual.streaks.emitting = false
    if next != State.CLIMB:
        collision_mask |= DECK
    action_changed.emit(next)

func _pose(clip: StringName, rate := 1.0) -> void:
    visual.sprite.flip_h = facing < 0
    visual._play(clip)
    visual.sprite.speed_scale = rate

func _physics_process(delta: float) -> void:
    # A tentativa também pode dar retorno durante o nado. Nunca consome outro comando.
    var ride_requested := inputs.pressed(&"ride") and skate_gate.try_request_skate()
    var axis := inputs.axis(&"move_left", &"move_right")
    var vertical := inputs.axis(&"up", &"down")
    if state != State.DROWN and is_instance_valid(water) and global_position.y > water.global_position.y + 2.0 and velocity.y >= 0 and state != State.SWIM:
        _cancel_projectiles()
        _height(STAND_HEIGHT)
        machine.change(State.SWIM)
    if can_start_action():
        if is_on_floor() and _safe_floor():
            last_safe = global_position
        if axis != 0:
            facing = int(signf(axis))
        _read_action(vertical, ride_requested)
    if state == State.MOVE:
        super(delta)
        gear.stamina = minf(100.0,gear.stamina + 24*delta)
        return
    # Os outros estados são exclusivos. Nenhum deles move o corpo diretamente.
    # Ações aéreas também gastam o prazo do último apoio.
    if is_on_floor():
        last_support = global_position
    else:
        coyote_left = maxf(0.0,coyote_left-delta)
    machine.tick(delta)
    cooldown_left = maxf(0.0,cooldown_left-delta)
    match state:
        State.CLIMB: _climb(vertical,axis,delta)
        State.SWIM: _swim(axis,vertical,delta)
        State.DROWN:
            velocity = Vector2(0,28)
            if machine.elapsed >= 0.8:
                _respawn()
                return
        State.CROUCH: _crawl(axis,vertical,delta)
        State.RIDE: _ride(axis,delta)
        State.SPECIAL_DASH: _approach(delta)
        State.COMBO: _combo()
        State.THROW: _throw(delta)
        State.ATTACK: _attack(delta)
        State.AIR_KICK:
            _gravity(delta)
            _kick_contact(true, true)
            # O shape solto continua sua própria trajetória, sem segurar o corpo.
            if machine.elapsed >= FLYING_DURATION or (is_on_floor() and velocity.y >= 0.0):
                _finish()
        State.KNOCKDOWN:
            velocity.x = move_toward(velocity.x,0.0,500*delta)
            _gravity(delta)
            if machine.elapsed >= bail_duration:
                if capsule.shape.height < STAND_HEIGHT and not _can_stand():
                    machine.change(State.CROUCH)
                    _pose(&"crouch")
                else:
                    _height(STAND_HEIGHT)
                    _finish()
    var impact_y := velocity.y
    var ride_impact := absf(velocity.x)
    var before := is_on_floor()
    move_and_slide()
    if not before and is_on_floor():
        _on_support()
        cooldown_left = 0.0
    if state == State.RIDE:
        _check_ride_impact(ride_impact)
    elif state == State.SPECIAL_DASH and is_on_wall():
        _finish()
    elif state == State.CLIMB and is_instance_valid(ladder):
        # safe_margin pode deixar a cápsula um subpixel antes do piso.
        # Soltar a tecla nesse instante também precisa soltar a escada.
        var tolerance := safe_margin + 0.01
        var at_top: bool = global_position.y <= ladder.global_position.y - ladder.height + tolerance
        var at_base := global_position.y >= ladder.global_position.y - tolerance
        if (at_top and vertical <= 0) or (at_base and vertical >= 0):
            velocity = Vector2.ZERO
            _finish()
            # A máscara do patamar só volta depois da travessia.
            apply_floor_snap()
            _on_support()
            _pose(&"climb_exit" if at_top and visual._count(&"climb_exit") else &"idle")
            return
        if (at_top or at_base) and absf(global_position.x-ladder.global_position.x)>0.1:
            visual.sync_motion(velocity,int(signf(velocity.x)),true,false,0.0,true)
        else:
            _sync_climb(vertical)
    if state == State.AIR_KICK and not before and is_on_floor():
        _finish()
        visual.land(impact_y, true)
    if state == State.MOVE:
        visual.sync_motion(velocity,facing,is_on_floor(),false,0.0,false)

func _read_action(vertical: float, ride_requested: bool) -> void:
    # No ar só há pegada quando as mãos já alcançam os montantes.
    var reach := 15.0 if is_on_floor() else 3.0
    if is_instance_valid(ladder) and vertical != 0.0 and absf(global_position.x-ladder.global_position.x) <= reach:
        var top: float = ladder.global_position.y - ladder.height
        var below_top := global_position.y > top + 1.0
        # A caixa inclui a área acima da passarela. Ela permite reconhecer
        # a escada, mas nunca puxa um salto de volta ao topo.
        var can_descend := global_position.y >= top - 0.1 and global_position.y < ladder.global_position.y - 1.0
        if (vertical < 0 and below_top) or (vertical > 0 and can_descend):
            machine.change(State.CLIMB)
            collision_mask &= ~DECK
            coyote_left = 0.0
            return
    if vertical > 0 and is_on_floor():
        machine.change(State.CROUCH)
        _height(CROUCH_HEIGHT)
        return
    if inputs.pressed(&"cycle"):
        var slot := (gear.mode + 1) % 3
        if slot == Mode.SKATE and not skate_gate.can_mount_skate():
            slot = Mode.YOYO
        equip(slot as Loadout.Mode)
    for slot in 3:
        if inputs.pressed([&"equip_skate",&"equip_yoyo",&"equip_bat"][slot]):
            equip(slot as Loadout.Mode)
    if inputs.pressed(&"special") and try_special():
        return
    if ride_requested and is_on_floor() and gear.mode == Mode.SKATE and gear.durability[Mode.SKATE] > 0:
        machine.change(State.RIDE)
    else:
        _basic_attack(inputs.take_attack(self))

func _basic_attack(command: StringName) -> void:
    match command:
        &"punch": _strike(&"punch",6)
        &"kick": _strike(&"kick",10)

func _strike(clip: StringName, cost: int) -> void:
    if gear.stamina < cost:
        return
    gear.stamina -= cost
    attack = clip
    machine.change(State.ATTACK)
    flying_kick = clip == &"kick" and not is_on_floor()
    _pose(&"air_kick" if flying_kick else clip)

func try_special() -> bool:
    if not can_start_action() or not is_on_floor():
        return false
    if gear.mode == Mode.SKATE and not skate_gate.try_request_skate():
        return false
    if not gear.spend_special():
        return false
    velocity = Vector2.ZERO
    match gear.mode:
        Mode.SKATE:
            machine.change(State.THROW)
            _pose(&"board_throw")
        Mode.YOYO: _strike(&"yoyo_cast",0)
        Mode.BAT: _strike(&"bat_swing",0)
    return true

func _throw(delta: float) -> void:
    _gravity(delta)
    if machine.elapsed < 0.15:
        return
    if is_instance_valid(cast):
        return
    # Um lançamento por uso. O fim da janela, inclusive com projétil externo
    # removido, sempre libera o canal.
    if attack == &"released":
        _finish()
        return
    attack = &"released"
    cast = Board.instantiate()
    cast.reach = throw_range
    cast.window = contact_window
    cast.impact.connect(_overdrive,CONNECT_ONE_SHOT)
    cast.contact.connect(_on_contact.bind(cast),CONNECT_ONE_SHOT)
    cast.missed.connect(_on_miss.bind(cast),CONNECT_ONE_SHOT)
    get_parent().add_child(cast)
    cast.launch(global_position + Vector2(facing*12,-21),facing,false)

func _on_miss(source: Area2D) -> void:
    if state == State.THROW and source == cast:
        _finish()

func _on_contact(enemy: CharacterBody2D, reaction: StringName, source: Area2D) -> void:
    if state != State.THROW or source != cast:
        return
    cast = null
    target = enemy
    if direct_hit_only and reaction != &"contact":
        _finish()
        return
    if not reaction in [&"contact",&"retreat",&"dodge"] or not _reachable() or source.age > contact_window:
        _finish()
        return
    effects.burst(to_local(target.global_position) + Vector2.UP*20,Color("00f0ff"))
    machine.change(State.SPECIAL_DASH)
    _pose(&"close_dash")
    trail.begin(visual.sprite, absf(target.global_position.x-global_position.x))

func _reachable() -> bool:
    if not is_instance_valid(target) or not target.is_in_group(&"enemies") or not target.is_targetable():
        return false
    var gap := target.global_position - global_position
    var reach := approach_speed*approach_time + combo_distance + 2.0
    # Um recuo previsível além do orçamento de movimento também é uma falha.
    if state == State.THROW and target.has_method("retreat_destination"):
        if absf(target.retreat_destination() - global_position.x) > reach:
            return false
    if absf(gap.y) > 18 or absf(gap.x) > reach:
        return false
    var ray := PhysicsRayQueryParameters2D.create(global_position+Vector2.UP*20,target.global_position+Vector2.UP*20,1)
    return get_world_2d().direct_space_state.intersect_ray(ray).is_empty()

func _approach(delta: float) -> void:
    velocity = Vector2.ZERO
    if machine.elapsed > approach_time or not _reachable() or not is_on_floor():
        _finish()
        return
    var dx := target.global_position.x-global_position.x
    if absf(dx) <= combo_distance + 4.0:
        machine.change(State.COMBO)
        _pose(&"spin_combo")
        return
    facing = int(signf(dx))
    visual.sprite.flip_h = facing < 0
    trail.sample(visual.sprite,absf(get_position_delta().x))
    velocity.x = facing * minf(approach_speed,(absf(dx)-combo_distance)/delta)
    velocity.y = 1.0

func _combo() -> void:
    velocity = Vector2(0,1)
    var time := machine.elapsed
    if time >= 0.5 or (combo_step < 2 and not _reachable()):
        _finish()
        return
    var stage := 2 if time >= 9.0/24 else (1 if time >= 5.0/24 else (0 if time >= 1.0/24 else -1))
    if stage == combo_step:
        return
    combo_step = stage
    hits.clear()
    if not target in _targets(Vector2(13,-21),Vector2(28,23)):
        _finish()
        return
    _hit(target,[9,12,25][stage],stage==2)

func _gravity(delta: float) -> void:
    velocity.y = minf(terminal_speed,velocity.y + (gravity_up if velocity.y < 0 else gravity_down)*delta)

func _kick_contact(airborne: bool, from_board := false) -> void:
    var until := FLYING_END if airborne else KICK_END
    if machine.elapsed + 0.00001 < KICK_START or machine.elapsed + 0.00001 >= until:
        return
    # A sola aponta para a frente. A caixa acompanha o tênis, não o arco inteiro.
    var center := Vector2(16, -15 if airborne else -20)
    _sweep(center, Vector2(16, 12), 24 if from_board else 18, from_board)

func _attack(delta: float) -> void:
    velocity.x = move_toward(velocity.x,0,braking*delta)
    _gravity(delta)
    var time := machine.elapsed
    match attack:
        &"punch":
            if time >= 0.10 and time < 0.20:
                _sweep(Vector2(17,-26),Vector2(18,12),12)
            if time >= 0.25: _finish()
        &"kick":
            _kick_contact(flying_kick)
            if time + 0.00001 >= (FLYING_DURATION if flying_kick else KICK_DURATION) or (flying_kick and is_on_floor()):
                _finish()
        &"bat_swing":
            if time >= 3.0/16 and time < 6.0/16:
                _sweep(Vector2(23,-23),Vector2(34,26),40,true)
            if time >= 0.5: _finish()
        &"yoyo_cast":
            # Preparação na mão, lançamento e retorno com apenas um acerto por alvo.
            if time < 1.0/12.0:
                effects.line_to(Vector2(facing*effects.grip.x,effects.grip.y+8.0))
                return
            var t := inverse_lerp(1.0/12.0,0.25,time) if time < 0.25 else inverse_lerp(0.5,0.25,time)
            var x := 15.0 + 99.0*sin(PI*0.5*clampf(t,0.0,1.0))
            effects.line_to(Vector2(facing*x,-23))
            _sweep(Vector2(x,-23),Vector2(16,16),24)
            if time >= 0.5: _finish()

func _targets(center: Vector2, size: Vector2) -> Array[Node2D]:
    var query := PhysicsShapeQueryParameters2D.new()
    hit_shape.size = size
    query.shape = hit_shape
    query.collision_mask = FOE
    query.collide_with_areas = true
    query.transform = Transform2D(0,global_position + Vector2(center.x*facing,center.y))
    var bodies: Array[Node2D] = []
    for hit in get_world_2d().direct_space_state.intersect_shape(query):
        var body := Hurtbox.resolve(hit.collider)
        if body and not bodies.has(body):
            var ray := PhysicsRayQueryParameters2D.create(global_position+Vector2.UP*20,body.global_position+Vector2.UP*20,1)
            if get_world_2d().direct_space_state.intersect_ray(ray).is_empty():
                bodies.append(body)
    return bodies

func _sweep(center: Vector2, size: Vector2, damage: int, knock := false) -> void:
    for body in _targets(center,size):
        if not hits.has(body):
            _hit(body,damage,knock)

func _hit(body: Node2D, amount: int, knock: bool) -> void:
    hits.append(body)
    _overdrive(body,facing)
    if body.has_method("blocks_attack") and body.blocks_attack():
        effects.burst(to_local(body.global_position)+Vector2.UP*20,Color("9bfff3"))
        return
    body.take_hit(amount,facing,knock)
    hit_confirmed.emit()
    effects.burst(to_local(body.global_position) + Vector2.UP*20,Color("ffe600") if knock else Color("ff007f"))
    gear.special = minf(100,gear.special+4)

func _finish() -> void:
    effects.clear_line()
    attack = &""
    target = null
    cast = null
    machine.change(State.MOVE)

func _cancel_projectiles() -> void:
    for projectile in [cast,sliding_board]:
        if is_instance_valid(projectile):
            projectile.set_physics_process(false)
            projectile.queue_free()
    sliding_board = null
    _finish()

func _bail(amount: int) -> void:
    take_damage(amount)

func take_damage(amount: int, _source_pos := Vector2.ZERO, _wear := -1) -> bool:
    if amount <= 0 or state in [State.DROWN,State.DEATH,State.KNOCKDOWN]:
        return false
    if apply_incoming_damage(amount)==0:
        return false
    _cancel_projectiles()
    if gear.hp == 0:
        _on_zero_hp()
        return true
    machine.change(State.KNOCKDOWN)
    velocity = Vector2(-facing*105,-106)
    effects.burst(Vector2(0,-16),Color("ff2244"))
    _pose(&"sit_fall")
    return true

func _check_ride_impact(speed: float) -> void:
    # A proteção cobre só o contato que disparou a onda, até separar os corpos.
    var touching := _targets(Vector2(5,-16),Vector2(14,28))
    for i in range(protected_targets.size()-1,-1,-1):
        if not is_instance_valid(protected_targets[i]) or not protected_targets[i] in touching:
            protected_targets.remove_at(i)
    if speed < bail_speed:
        return
    if is_on_wall():
        _bail(16)
        return
    for body in touching:
        if body not in protected_targets:
            _overdrive(body,facing)
        if body not in protected_targets:
            _bail(16)
            return

func _dismount() -> void:
    _finish()

func _board_attack_pressed() -> bool:
    return inputs.pressed(&"kick")

func _ride(axis: float, delta: float) -> void:
    if machine.elapsed > delta and inputs.pressed(&"ride"):
        dismount_requested = not dismount_requested
    # A prancha termina o salto com o skatista. Outro toque cancela a saída.
    if dismount_requested and is_on_floor():
        dismount_requested = false
        _dismount()
        return
    if axis != 0.0:
        facing = int(signf(axis))
    velocity.x = move_toward(velocity.x,axis * ride_speed,950.0*delta)
    _gravity(delta)
    if inputs.pressed(&"jump") and is_on_floor():
        coyote_left = 0.0
        velocity.y = -jump_speed
    if gear.stamina >= 15 and _board_attack_pressed():
        gear.stamina -= 15
        machine.change(State.AIR_KICK)
        velocity.x = facing*145
        if is_on_floor():
            # Arco baixo para o tênis alcançar o tronco antes de passar pelo alvo.
            coyote_left = 0.0
            velocity.y = -jump_speed * 0.60
        _pose(&"air_kick")
        sliding_board = Board.instantiate()
        get_parent().add_child(sliding_board)
        sliding_board.impact.connect(_overdrive,CONNECT_ONE_SHOT)
        sliding_board.launch(global_position + Vector2(facing*8,-5),facing,true)
        return
    _ride_pose(delta)

func _ride_pose(_delta: float) -> void:
    _pose(&"ride",clampf(absf(velocity.x)/ride_speed,0.32,1.3))

func _safe_floor() -> bool:
    if is_instance_valid(water) or is_instance_valid(ladder):
        return false
    for side in [-1,1]:
        var p := global_position+Vector2(18*side,-3)
        var ray := PhysicsRayQueryParameters2D.create(p,p+Vector2.DOWN*9,1)
        if get_world_2d().direct_space_state.intersect_ray(ray).is_empty():
            return false
    return true

func _height(h: float) -> void:
    # Forma local à instância, sem escala e com a base sempre em (0,0).
    capsule.shape.height = h
    capsule.position.y = -h*0.5

func _can_stand() -> bool:
    var query := PhysicsShapeQueryParameters2D.new()
    query.shape = upright
    query.transform = Transform2D(0,global_position + Vector2.UP*(STAND_HEIGHT/2 + 0.1))
    query.collision_mask = 1
    return get_world_2d().direct_space_state.intersect_shape(query,1).is_empty()

func _crawl(axis: float, vertical: float, delta: float) -> void:
    if (vertical <= 0 or not is_on_floor()) and _can_stand():
        _height(STAND_HEIGHT)
        _finish()
        return
    velocity.x = move_toward(velocity.x,axis*76,braking*delta)
    _gravity(delta)
    if axis != 0.0:
        facing = int(signf(axis))
    _pose(&"crawl" if absf(velocity.x)>1 else &"crouch")

func _climb(vertical: float, axis: float, delta: float) -> void:
    if not is_instance_valid(ladder) or (absf(axis)>0.5 and is_zero_approx(vertical)):
        if not is_zero_approx(axis):
            facing = int(signf(axis))
        velocity = Vector2(axis*walk_speed,0)
        _finish()
        return
    var dx := ladder.global_position.x - global_position.x
    velocity.x = clampf(dx/delta,-walk_speed,walk_speed)
    # Termine o passo de aproximação antes de agarrar o primeiro degrau.
    if absf(dx) > walk_speed * delta:
        velocity.y = 0.0
        return
    velocity.y = maxf(vertical * climb_speed,(ladder.global_position.y-ladder.height-global_position.y)/delta)

func _sync_climb(vertical: float) -> void:
    _pose(&"climb",absf(vertical))

func is_submerged() -> bool:
    return is_instance_valid(water) and global_position.y - water.global_position.y > 29.0

func _swim(axis: float, vertical: float, delta: float) -> void:
    if not is_instance_valid(water):
        oxygen = oxygen_seconds
        _finish()
        return
    if axis != 0:
        facing = int(signf(axis))
    var depth := global_position.y - water.global_position.y
    if is_submerged():
        oxygen = maxf(0, oxygen-delta)
    else:
        oxygen = minf(oxygen_seconds,oxygen + delta*4)
    if oxygen <= 0.0:
        machine.change(State.DROWN)
        _pose(&"drown")
        return
    velocity.x = move_toward(velocity.x,axis*swim_speed,620*delta)
    var buoyancy := clampf((float_depth-depth)*6.0,-80.0,72.0)
    velocity.y = move_toward(velocity.y,vertical*90.0 if vertical!=0 else buoyancy,830.0*delta)
    _pose(&"swim",0.68+absf(axis)*0.5)
    if depth <= 23 and (inputs.pressed(&"jump") or vertical < 0):
        _finish()
        velocity.y = -jump_speed
        coyote_left = 0
        oxygen = oxygen_seconds
        air_jumps_left = 0
        jumping = false
        visual.take_off(global_position,true,jump_speed,gravity_up)

func _on_zero_hp() -> void:
    _respawn()

func apply_hazard_damage(amount: int, reason: StringName) -> void:
    if state in [State.DEATH, State.DROWN] or gear.hp <= 0:
        return
    gear.hurt(amount)
    if gear.hp == 0:
        _on_zero_hp()
    elif reason == &"pit":
        _return_to_safe_floor()

func _respawn() -> void:
    gear.hp = gear.max_hp
    _return_to_safe_floor()
    respawned.emit(last_safe)

func _return_to_safe_floor() -> void:
    _cancel_projectiles()
    _height(STAND_HEIGHT)
    global_position = last_safe
    reset_physics_interpolation()
    velocity = Vector2.ZERO
    water = null
    ladder = null
    oxygen = oxygen_seconds
    dash_left = 0
    releasing_dash = false
    jumping = false
    visual.floor_y = last_safe.y
    coyote_left = 0
    air_jumps_left = 0
    _pose(&"idle")
