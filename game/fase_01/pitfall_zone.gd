class_name PitfallZone
extends Area2D
## O Distrito pode avançar a espera no mesmo relógio da cortina e do jogador.
signal caiu(jogador: CharacterBody2D)
signal retornou(jogador: CharacterBody2D)
@export_range(1, 4) var fall_damage := 1
@export_range(0.05, 1.0, 0.01) var respawn_delay := 0.25
@export var manual := false
var jogador: CharacterBody2D
var tempo := 0.0

func _ready() -> void:
    set_physics_process(not manual)
    body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
    if jogador or not body is CharacterBody2D or not body.is_in_group(&"player"): return
    if body.fim>0: return
    jogador = body
    jogador.velocity = Vector2.ZERO
    tempo = 0.0
    caiu.emit(jogador)

func cancelar() -> void:
    jogador = null
    tempo = 0.0

func _physics_process(dt: float) -> void:
    avancar(dt)

func avancar(dt: float) -> bool:
    if not is_instance_valid(jogador): return false
    jogador.velocity = Vector2.ZERO
    tempo += dt
    if tempo+0.00001 < respawn_delay: return false
    var h := jogador
    cancelar()
    if h.fim>0: return false
    var carga: int = h.energia
    var destino: Vector2 = h.last_safe_position
    # Uma queda atravessa i-frames. No último ponto, a morte normal assume.
    h.ferir(true,fall_damage)
    if h.fim<=0:
        h.global_position = destino + Vector2.UP*8
        h.velocity = Vector2.ZERO
        h.energia = carga
        retornou.emit(h)
    return true
