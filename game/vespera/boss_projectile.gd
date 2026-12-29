class_name BossProjectile
extends Area2D
## A coroa é só luz. Limite o percurso pelo cenário antes de testar a área de dano.
signal atingiu(ponto: Vector2)
@export_range(1.0,1500.0) var speed := 320.0
@export_range(1,4) var damage := 1
@export_range(0.1,8.0) var vida_util := 3.6
@export var direction := Vector2.LEFT
static var brilho: Texture2D
var cor := Color("48ffe9")
var tempo := 0.0
var bloqueado := false
var consulta := PhysicsShapeQueryParameters2D.new()
var jogador: CharacterBody2D
@onready var nucleo: CircleShape2D = $CollisionShape2D.shape

func _ready() -> void:
    if not jogador: jogador = get_tree().get_first_node_in_group(&"player") as CharacterBody2D
    consulta.shape = nucleo
    consulta.collision_mask = collision_mask & 1
    body_entered.connect(_contato)
    $VisibleOnScreenNotifier2D.screen_exited.connect(queue_free)
    if not brilho: brilho = preload("res://game/vespera/efeitos.gd").halo()
    $Sprite2D.texture = brilho
    $Sprite2D.modulate = Color(cor,0.63)
    direction = direction.normalized()
    rotation = direction.angle()

func _contato(corpo: Node2D) -> void:
    # cast_motion desconsidera sobreposição inicial. O sinal cobre esse caso.
    if corpo is TileMapLayer or corpo is StaticBody2D: bloqueado = true

func disparar(origem: Vector2, vetor: Vector2, tom: Color) -> void:
    # A arena já executa todos os atores no mesmo passo de física.
    set_physics_process(false)
    position = origem
    speed = vetor.length()
    direction = vetor.normalized()
    cor = tom
    rotation = direction.angle()
    $Sprite2D.modulate = Color(cor,0.63)
    queue_redraw()

func _physics_process(dt: float) -> void:
    avancar(dt,false)

func avancar(dt: float, reduzido: bool) -> void:
    if is_queued_for_deletion(): return
    if bloqueado:
        queue_free()
        return
    tempo += dt
    $Sprite2D.visible = not reduzido
    var antes := global_position
    var delta := direction * speed * dt
    consulta.transform = global_transform
    consulta.motion = delta
    var limite := get_world_2d().direct_space_state.cast_motion(consulta)[0]
    global_position += delta * limite
    # A barra de vida usa a área tolerante do Herói, menor que o corpo sólido.
    # Inclui o segmento inteiro mesmo se o projétil avançar mais de um corpo por tick.
    if is_instance_valid(jogador) and jogador.is_in_group(&"player") and (jogador.collision_layer & collision_mask):
        var caixa: Rect2 = jogador.zona_dano()
        var r := caixa.grow(nucleo.radius)
        var alvo := AABB(Vector3(r.position.x,r.position.y,-1),Vector3(r.size.x,r.size.y,2))
        if caixa.has_area() and alvo.intersects_segment(Vector3(antes.x,antes.y,0),Vector3(global_position.x,global_position.y,0)) != null:
            if jogador.take_damage(damage,antes): atingiu.emit(antes)
            queue_free()
            return
    if limite<1.0 or tempo>=vida_util: queue_free()

func _draw() -> void:
    draw_colored_polygon(PackedVector2Array([Vector2(-24,0),Vector2(-2,-4),Vector2(1,4)]), Color(cor,0.48))
    draw_circle(Vector2.ZERO,7,Color("130e27"))
    draw_circle(Vector2.ZERO,6,cor)
    draw_rect(Rect2(-4,-3,8,6),Color.WHITE)
    draw_rect(Rect2(-2,-4,4,8),Color.WHITE)
    draw_rect(Rect2(-14,-1,7,2),cor)
