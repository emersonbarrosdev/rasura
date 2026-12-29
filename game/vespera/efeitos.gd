extends Node2D
## Componente da câmera. A cena dona da física consome os passos de hitstop.
signal congelar(passos: int)
@export_range(0.01, 0.08, 0.001) var pausa_pesada := 0.03
@export_range(0.0, 6.0) var tremor_maximo := 3.2
@export_range(2, 10) var limite_emissores := 6
var camera: Camera2D
var reduzido := false
var base := Vector2.ZERO
var tremor := 0.0
var eixos := Vector2.ONE
var fase := 0.0
var emissores: Array[GPUParticles2D] = []
var residuos: Array[Dictionary] = []
var proximo := 0
var rng := RandomNumberGenerator.new()

static func aditivo() -> CanvasItemMaterial:
    var mat := CanvasItemMaterial.new()
    mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
    mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
    return mat

static func halo() -> GradientTexture2D:
    var mapa := GradientTexture2D.new()
    mapa.width = 96
    mapa.height = 96
    mapa.fill = GradientTexture2D.FILL_RADIAL
    mapa.fill_from = Vector2(0.5, 0.5)
    mapa.fill_to = Vector2(0.5, 0.0)
    mapa.gradient = Gradient.new()
    mapa.gradient.offsets = PackedFloat32Array([0, 0.23, 0.6, 1])
    mapa.gradient.colors = PackedColorArray([Color.WHITE, Color("ffffff8f"), Color("ffffff20"), Color("ffffff00")])
    return mapa

func iniciar(cam: Camera2D) -> void:
    camera = cam
    base = cam.offset
    rng.seed = 1987
    for i in limite_emissores: emissores.append(criar_emissor())

func criar_emissor() -> GPUParticles2D:
    var p := GPUParticles2D.new()
    p.emitting = false
    p.one_shot = true
    p.explosiveness = 1.0
    p.fixed_fps = 60
    p.local_coords = false
    p.visibility_rect = Rect2(-130, -110, 260, 220)
    p.amount = 22
    p.lifetime = 0.38
    p.material = aditivo()
    var imagem := Image.create(2, 5, false, Image.FORMAT_RGBA8)
    imagem.fill(Color.WHITE)
    p.texture = ImageTexture.create_from_image(imagem)
    var m := ParticleProcessMaterial.new()
    m.particle_flag_disable_z = true
    m.particle_flag_align_y = true
    m.direction = Vector3(0, -1, 0)
    m.spread = 78
    m.initial_velocity_min = 55
    m.initial_velocity_max = 182
    m.scale_min = 0.5
    m.scale_max = 1.2
    m.gravity = Vector3(0, 420, 0)
    var grad := GradientTexture1D.new()
    grad.gradient = Gradient.new()
    grad.gradient.colors = PackedColorArray([Color.WHITE, Color("ffffff00")])
    m.color_ramp = grad
    p.process_material = m
    add_child(p)
    return p

func _deslocar(delta_p: Vector2) -> void:
    if camera is DynamicCamera:
        camera.set_shake(delta_p)
    else:
        camera.offset = base + delta_p

func configurar(pausado: bool, menos: bool) -> void:
    reduzido = menos
    for p in emissores:
        p.speed_scale = 0.0 if pausado else 1.0
        p.visible = not menos
    if menos:
        tremor = 0.0
        _deslocar(Vector2.ZERO)


func emitir(ponto: Vector2, cor: Color, no_piso := false, lado := 0) -> void:
    if reduzido or emissores.is_empty(): return
    var p := emissores[proximo]
    proximo = (proximo + 1) % emissores.size()
    p.global_position = ponto
    p.modulate = cor
    var m := p.process_material as ParticleProcessMaterial
    m.direction = Vector3(lado,-0.62,0) if lado else Vector3.UP
    m.spread = 48.0 if lado else 54.0 if no_piso else 180.0
    p.amount_ratio = 1.0 if no_piso else 0.62
    p.restart()
    if not no_piso: return
    # Os fragmentos já pousados são marcas baratas, sem corpos físicos.
    for i in 9:
        if residuos.size() >= 54: residuos.pop_front()
        var pos := to_local(ponto) + Vector2(rng.randf_range(-31, 31), rng.randf_range(0, 5))
        residuos.append({"p":pos.round(), "t":rng.randf_range(0.38, 1.1), "cor":cor})

func choque(forca: float, pesado := false) -> void:
    if pesado: congelar.emit(maxi(1, roundi(pausa_pesada * Engine.physics_ticks_per_second)))
    if not reduzido: tremor = maxf(tremor, clampf(forca, 0.0, 1.0))

# Avança até durante o hitstop, sem atrasar a volta da cor nem a câmera.
func avancar(dt: float) -> void:
    fase += dt * 91.0
    tremor = move_toward(tremor, 0.0, dt * 6.7)
    _deslocar(eixos * Vector2(sin(fase), cos(fase * 1.53)) * tremor * tremor * tremor_maximo)
    if residuos.is_empty(): return
    for i in range(residuos.size() - 1, -1, -1):
        residuos[i].t -= dt
        if residuos[i].t <= 0: residuos.remove_at(i)
    queue_redraw()

func limpar() -> void:
    if is_instance_valid(camera): _deslocar(Vector2.ZERO)

func _exit_tree() -> void:
    limpar()

func _draw() -> void:
    if reduzido: return
    for ponto in residuos:
        draw_rect(Rect2(ponto.p, Vector2(3, 1)), Color(ponto.cor, minf(1, ponto.t)))
