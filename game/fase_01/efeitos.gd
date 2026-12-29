extends Node2D
## Luz curta e faíscas compartilhadas. Nenhuma regra de jogo depende do renderizador.
@export var cor := Color("ff4261")
@export_range(0.0, 2.0) var intensidade := 0.85
@onready var luz: PointLight2D = $Luz
@onready var faiscas: GPUParticles2D = $Faiscas
var reduzido := false
static var halo: Texture2D

func _ready() -> void:
    if DisplayServer.get_name() == "headless" or OS.get_cmdline_user_args().has("--sem-faiscas"):
        hide()
        return
    if not halo:
        var grad := Gradient.new()
        grad.colors = PackedColorArray([Color.WHITE, Color(1,1,1,0.24), Color.TRANSPARENT])
        var tex := GradientTexture2D.new()
        tex.width = 80
        tex.height = 80
        tex.gradient = grad
        tex.fill = GradientTexture2D.FILL_RADIAL
        tex.fill_from = Vector2(0.5,0.5)
        tex.fill_to = Vector2(1,0.5)
        halo = tex
    luz.texture = halo
    luz.energy = intensidade
    tonalidade(cor)

func tonalidade(nova: Color) -> void:
    cor = nova
    luz.color = cor
    faiscas.modulate = cor.lightened(0.32)

func ajustar(economico: bool) -> void:
    if reduzido == economico: return
    reduzido = economico
    luz.enabled = not economico
    if reduzido: faiscas.emitting = false

func emitir() -> void:
    if not reduzido and is_visible_in_tree(): faiscas.restart()
