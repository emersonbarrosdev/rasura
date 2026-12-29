extends Area2D
## O sensor varre o trecho percorrido no tick para não saltar alvos estreitos.
signal contact(target: CharacterBody2D, reaction: StringName)
signal impact(target: CharacterBody2D, direction: int)
signal missed

const Hurtbox := preload("res://scripts/combat/hurtbox.gd")

@export var speed := 440.0
@export var reach := 156.0
@export var window := 0.40

var direction := 1
var traveled := 0.0
var age := 0.0
var sliding := false
var finished := false
var fall_speed := 0.0
var sweep := RectangleShape2D.new()

func launch(origin: Vector2, facing: int, on_ground: bool) -> void:
    global_position = origin
    direction = facing
    sliding = on_ground
    if sliding:
        speed = 260.0
        reach = 152.0
        window = 0.65
        $CollisionShape2D.shape = $CollisionShape2D.shape.duplicate()
        $CollisionShape2D.shape.size = Vector2(30, 6)

func _physics_process(delta: float) -> void:
    if finished:
        return
    var step := minf(speed * clampf(window - age, 0.0, delta), reach - traveled)
    var size: Vector2 = $CollisionShape2D.shape.size
    var drop := 0.0
    if sliding:
        # A prancha solta no alto sai dos pés. A roda fica 5 px abaixo do pivô.
        fall_speed = minf(520.0,fall_speed+1950*delta)
        drop = fall_speed*delta
        var from := global_position+Vector2(direction*step,0)
        var ground := get_world_2d().direct_space_state.intersect_ray(
            PhysicsRayQueryParameters2D.create(from,from+Vector2.DOWN*(drop+5.1),9))
        if not ground.is_empty():
            drop = clampf(ground.position.y-from.y-5.0,0.0,drop)
            fall_speed = 0
    sweep.size = size + Vector2(step, drop)
    var query := PhysicsShapeQueryParameters2D.new()
    query.shape = sweep
    query.collision_mask = collision_mask
    query.collide_with_areas = true
    query.transform = Transform2D(0, global_position + Vector2(direction * step,drop) * 0.5)
    var bodies := get_world_2d().direct_space_state.intersect_shape(query)
    # Um obstáculo na mesma fatia tem precedência sobre o alvo atrás dele.
    var nearest: CharacterBody2D
    for hit in bodies:
        if hit.collider.collision_layer & 9:
            _miss()
            return
        var body := Hurtbox.resolve(hit.collider)
        if not body or not body.has_method("board_reaction"):
            continue
        if nearest == null or absf(body.global_position.x - global_position.x) < absf(nearest.global_position.x - global_position.x):
            nearest = body
    if nearest != null:
        finished = true
        var reaction: StringName = &"contact" if sliding else nearest.board_reaction(direction)
        if reaction == &"contact":
            # Primeiro quebre a guarda. Esquiva e recuo não gastam a carga.
            impact.emit(nearest,direction)
            if nearest.has_method("blocks_attack") and nearest.blocks_attack():
                reaction = &"guard"
            else:
                nearest.take_hit(10 if sliding else 6,direction,false)
        if not sliding:
            contact.emit(nearest,reaction)
        queue_free()
        return
    position += Vector2(direction * step,drop)
    if not sliding:
        $Sprite2D.rotation += direction * delta * 23.0
    traveled += step
    age += delta
    if traveled >= reach - 0.001 or age >= window:
        _miss()

func _miss() -> void:
    finished = true
    missed.emit()
    queue_free()
