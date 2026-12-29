extends Node2D
## A posição da raiz é o centro do impacto. Não segue o corpo abatido.
signal hitstop_requested(seconds: float)

@export_range(0.0,0.065,0.001) var hitstop_sec := 0.045
@export_range(0.35,1.0,0.01) var lifetime := 0.75
@export_range(0.5,6.0,0.1) var stain_lifetime := 2.6
@export_flags_2d_physics var ground_mask := 1
@onready var field: SubViewport = $InkField
@onready var core_particles: GPUParticles2D = $InkField/CoreParticles
@onready var splat_particles: GPUParticles2D = $InkField/SplatParticles
@onready var ink: Sprite2D = $Print

var pigment := Color("12151c")
var age := 0.0
var ground := Vector2.INF
var variant := 0
var active := false
var _sample_floor := false
var _widths := Vector2i.ZERO

func _ready() -> void:
    # O centro de emissão coincide com a origem do impacto no mundo.
    ink.position = Vector2(field.size) * 0.5 - core_particles.position
    ink.texture = field.get_texture()
    ink.hide()
    set_physics_process(false)

# Um impacto sem baixa usa o mesmo contorno, sem gerar poça ou consultar o piso.
func splash(tint: Color, direction: Vector2) -> void:
    if active:
        return
    lifetime = 0.35
    # Em coordenadas locais, só as gotas encolhem. Print mantém 1 texel por px.
    core_particles.scale = Vector2.ONE * 0.56
    splat_particles.scale = Vector2.ONE * 0.56
    core_particles.amount = 4
    splat_particles.amount = 10
    core_particles.lifetime = 0.32
    splat_particles.lifetime = 0.26
    burst(tint,direction,false)

func burst(tint := Color("12151c"), direction := Vector2.RIGHT, stain := true) -> void:
    if active:
        return
    pigment = tint
    variant = randi_range(0,2)
    active = true
    _sample_floor = stain
    var sign_x := -1.0 if direction.x < 0 else 1.0
    ink.material.set_shader_parameter(&"pigment",pigment)
    for emitter: GPUParticles2D in [core_particles,splat_particles]:
        var motion := emitter.process_material as ParticleProcessMaterial
        motion.direction = Vector3(0.68*sign_x,-1,0).normalized()
        emitter.restart()
    ink.show()
    field.render_target_update_mode = SubViewport.UPDATE_ALWAYS
    set_physics_process(true)
    if hitstop_sec > 0:
        hitstop_requested.emit(hitstop_sec)

func _surface(x: float) -> Vector2:
    var start := global_position + Vector2(x,0)
    var ray := PhysicsRayQueryParameters2D.create(start,start + Vector2.DOWN*76,ground_mask)
    var hit := get_world_2d().direct_space_state.intersect_ray(ray)
    if hit.is_empty() or hit.normal.y > -0.85:
        return Vector2.INF
    return hit.position

func _place_stain() -> void:
    # A poça só ocupa a parte plana sustentada, nunca a continuação de um vão.
    ground = _surface(0)
    if not ground.is_finite():
        return
    ink.material.set_shader_parameter(&"floor_row",core_particles.position.y + ground.y - global_position.y)
    for side in [-1,1]:
        for length in [4,8,12,16,20,24]:
            var support := _surface(side*length)
            if not support.is_finite() or absf(support.y-ground.y)>1.0:
                break
            if side < 0: _widths.x = length
            else: _widths.y = length

func _physics_process(delta: float) -> void:
    if _sample_floor:
        _sample_floor = false
        _place_stain()
    age += delta
    if age >= lifetime and ink.visible:
        ink.hide()
        field.render_target_update_mode = SubViewport.UPDATE_DISABLED
    if age >= lifetime and (not ground.is_finite() or age >= stain_lifetime):
        queue_free()
        return
    if ground.is_finite() and (age <= 0.34 or age >= stain_lifetime-0.34):
        queue_redraw()

func _draw() -> void:
    if not ground.is_finite() or age < 0.1:
        return
    var base := (ground-global_position).round()
    var alpha := 1.0-smoothstep(stain_lifetime-0.32,stain_lifetime,age)
    var grow := smoothstep(0.1,0.31,age)
    var rim := Color(pigment.lightened(0.32),alpha)
    var fill := Color(pigment,alpha)
    var dark := Color(Color("070910"),alpha)
    for x in range(-_widths.x,_widths.y):
        var u := x if variant != 1 else -x
        var width := 13+variant*2
        if abs(u) > 24*grow:
            continue
        var height := roundi(3*(1.0-absf(u)/width) + sin(u*0.62+variant)*0.6)
        if u in [-21,-16,-15,18,19,22]: height = 1
        if height <= 0: continue
        var p := base+Vector2(x,-height)
        draw_rect(Rect2(p,Vector2(1,height+2)),dark)
        draw_rect(Rect2(p,Vector2(1,height+1)),fill)
        if u%7 != 0: draw_rect(Rect2(p,Vector2.ONE),rim)
