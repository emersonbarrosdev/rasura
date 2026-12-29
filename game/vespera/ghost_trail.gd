class_name GhostTrail
extends Node2D
## Retratos no mesmo SubViewport, independentes do movimento do dono.
## Em modo manual o relógio da fase também controla a pausa e o hitstop.
@export var target_sprite: Node2D
@export var ghost_color := Color(0.2,0.9,1.0,0.7)
@export_range(0.02,0.2) var spawn_interval := 0.04
@export_range(0.04,0.35) var fade_duration := 0.25
@export var manual := false
@export var is_emitting := false
var proxima := 0.0
var copias: Array[Sprite2D] = []
var fades: Array[Tween] = []
var cursor := 0
var extra: Texture2D
var transformacao_extra: Transform2D
var tinta := ShaderMaterial.new()

func _ready() -> void:
    tinta.shader = preload("res://game/eco_dash_87.gdshader")
    set_physics_process(not manual)

func _physics_process(dt: float) -> void:
    avancar(dt)

func limpar() -> void:
    for i in copias.size():
        copias[i].hide()
        if fades[i]: fades[i].kill()
        fades[i] = null
    is_emitting = false
    extra = null
    proxima = 0.0

func avancar(dt: float) -> void:
    for i in fades.size():
        if fades[i] and not fades[i].custom_step(dt):
            copias[i].hide()
            fades[i] = null
    if not is_emitting or not is_instance_valid(target_sprite) or not target_sprite.is_visible_in_tree():
        proxima = 0.0
        return
    proxima -= dt
    if proxima > 0.0: return
    proxima = maxf(0, proxima + spawn_interval)
    fotografar()

func fotografar() -> void:
    var fonte := target_sprite
    if not (fonte is Sprite2D or fonte is AnimatedSprite2D): return
    if copias.size() < mini(18, ceili(fade_duration / spawn_interval) + 1):
        var nova := Sprite2D.new()
        nova.top_level = true
        nova.z_as_relative = false
        nova.z_index = 2
        nova.material = tinta
        add_child(nova)
        var detalhe := Sprite2D.new()
        detalhe.centered = false
        detalhe.material = tinta
        detalhe.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
        nova.add_child(detalhe)
        copias.append(nova)
        fades.append(null)
        cursor = copias.size() - 1
    var foto := copias[cursor]
    if fonte is Sprite2D:
        foto.texture = fonte.texture
        foto.hframes = fonte.hframes
        foto.vframes = fonte.vframes
        foto.frame = fonte.frame
        foto.region_enabled = fonte.region_enabled
        foto.region_rect = fonte.region_rect
    elif fonte is AnimatedSprite2D:
        if not fonte.sprite_frames or not fonte.sprite_frames.has_animation(fonte.animation): return
        foto.hframes = 1
        foto.vframes = 1
        foto.region_enabled = false
        foto.texture = fonte.sprite_frames.get_frame_texture(fonte.animation, fonte.frame)
    foto.texture_filter = fonte.texture_filter
    foto.centered = fonte.centered
    foto.offset = fonte.offset
    foto.flip_h = fonte.flip_h
    foto.flip_v = fonte.flip_v
    foto.global_transform = fonte.global_transform
    foto.modulate = ghost_color
    var detalhe: Sprite2D = foto.get_child(0)
    detalhe.texture = extra
    if extra: detalhe.global_transform = transformacao_extra
    foto.reset_physics_interpolation()
    foto.show()
    if fades[cursor]: fades[cursor].kill()
    var tween := foto.create_tween()
    tween.pause()
    tween.tween_property(foto, "modulate:a", 0.0, fade_duration).set_trans(Tween.TRANS_LINEAR)
    fades[cursor] = tween
    cursor = (cursor + 1) % copias.size()
