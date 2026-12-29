extends RefCounted
## Um material por combatente. Nunca escreve no material de perfil ou em outra instância.
const SHADER := preload("res://game/vespera/hit_flash.gdshader")
var material := ShaderMaterial.new()
var normal: Material
var alvo: CanvasItem
var restante := 0.0
var reduzido := false

func _init() -> void:
    material.shader = SHADER

func piscar(sprite: CanvasItem, cor := Color.WHITE, duracao := 0.1) -> void:
    if reduzido: return
    if alvo != sprite: limpar()
    alvo = sprite
    restante = duracao
    material.set_shader_parameter("flash_color", cor)
    material.set_shader_parameter("flash_amount", 1.0)
    reaplicar()

func reaplicar() -> void:
    # A pose pode ter virado de lado durante o contato. Guarde o perfil mais recente.
    if is_instance_valid(alvo) and alvo.material != material:
        normal = alvo.material
        alvo.material = material

func avancar(menos: bool, delta: float) -> void:
    reduzido = menos
    if not alvo: return
    restante -= delta
    if menos or restante <= 0.00001: limpar()

func limpar() -> void:
    if is_instance_valid(alvo) and alvo.material == material: alvo.material = normal
    restante = 0.0
    alvo = null
    normal = null
