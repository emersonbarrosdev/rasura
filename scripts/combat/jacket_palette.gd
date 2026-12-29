extends ShaderMaterial
## Um material por skatista. As máscaras seguem a grade e as UVs originais.
const MASKS := {
    "res://art/sprites/player/sheet_movimento_combate.png": preload("res://art/masks/sheet_movimento_combate.png"),
    "res://art/sprites/player/sheet_especiais_travessia.png": preload("res://art/masks/sheet_especiais_travessia.png"),
    "res://art/sprites/player/sheet_estados_loot.png": preload("res://art/masks/sheet_estados_loot.png"),
}

func bind_to(sprite: AnimatedSprite2D, color: Color) -> void:
    shader = preload("res://art/red_jacket.gdshader")
    set_shader_parameter(&"fabric",color)
    sprite.animation_changed.connect(_sync.bind(sprite))
    _sync(sprite)

func _sync(sprite: AnimatedSprite2D) -> void:
    # Nenhuma sequência muda de folha no meio do clipe.
    var frames := sprite.sprite_frames
    var tex := frames.get_frame_texture(sprite.animation,0) as AtlasTexture
    var mask: Texture2D = MASKS.get(tex.atlas.resource_path) if tex and tex.atlas else null
    if tex and tex.has_meta(&"jacket_mask"):
        mask = tex.get_meta(&"jacket_mask")
    sprite.material = self if mask else null
    if mask:
        set_shader_parameter(&"jacket_mask",mask)
