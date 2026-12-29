class_name TelegraphedAoE
extends Area2D
## Os colchetes mostram a área desde o início. A escala do aviso não altera a colisão.
signal detonou(ponto: Vector2)
signal atingiu(ponto: Vector2)
@export_range(0.5,2.0,0.05) var warning_duration := 0.85
@export_range(1,4) var damage := 1
@export_range(18.0,65.0) var raio := 36.0
@export_range(15.0,75.0) var altura := 43.0
@onready var sprite: Sprite2D = $Sprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var particles: GPUParticles2D = $GPUParticles2D
var tempo := 0.0
var explodiu := false
var sonora := true
var menos := false
var jogador: CharacterBody2D
var aviso: Tween
static var circulo: Texture2D

func _ready() -> void:
    if not jogador: jogador = get_tree().get_first_node_in_group(&"player") as CharacterBody2D
    collision.disabled = true
    collision.shape.size = Vector2(raio*2,altura+1)
    collision.position.y = (1-altura)*0.5
    if not circulo:
        var img := Image.create(72,22,false,Image.FORMAT_RGBA8)
        for y in 22:
            for x in 72:
                if Vector2((x-35.5)/36.0,(y-10.5)/11.0).length_squared()<=1.0:
                    img.set_pixel(x,y,Color.WHITE)
        circulo = ImageTexture.create_from_image(img)
    sprite.texture = circulo
    sprite.modulate = Color(1,0.1,0.25,0.3)
    var final := Vector2.ONE*raio/36.0
    sprite.scale = final*0.2
    aviso = create_tween().set_parallel()
    aviso.pause()
    aviso.tween_property(sprite,"scale",final,warning_duration).set_trans(Tween.TRANS_QUAD)
    aviso.tween_property(sprite,"modulate:a",0.9,warning_duration)

func _physics_process(dt: float) -> void:
    avancar(dt,false)

func avancar(dt: float, reduzido: bool) -> void:
    if is_queued_for_deletion(): return
    tempo += dt
    menos = reduzido
    if aviso and not aviso.custom_step(dt): aviso = null
    if not explodiu and tempo+0.000001>=warning_duration:
        detonar()
    elif explodiu:
        collision.disabled = true
        if tempo>=warning_duration+0.3: queue_free()
    queue_redraw()

func detonar() -> void:
    if explodiu: return
    explodiu = true
    var audio = get_node_or_null("/root/AudioManager")
    if sonora and audio: audio.play_sfx("aoe_explode",0.05,-4.0)
    collision.disabled = false
    sprite.modulate = Color(1,0.9,0.9,1)
    if not menos: particles.restart()
    if aviso: aviso.kill()
    aviso = create_tween()
    aviso.pause()
    aviso.tween_property(sprite,"modulate:a",0.0,0.25)
    detonou.emit(global_position)
    # A lista de sobreposição seria a do passo anterior. O mesmo retângulo do
    # sensor resolve o golpe agora, uma vez, contra a zona justa do jogador.
    if not is_instance_valid(jogador) or not jogador.is_in_group(&"player"): return
    if (collision_mask & jogador.collision_layer)==0: return
    var caixa: Rect2 = collision.global_transform * collision.shape.get_rect()
    if caixa.intersects(jogador.zona_dano()) and jogador.take_damage(damage,global_position):
        atingiu.emit(global_position)

func _draw() -> void:
    var f := minf(1.0, tempo / warning_duration)
    var bordo := Color("ff2f51")
    var nucleo := Color("ffb27d") if f < 0.76 else Color("fff1bb")
    # Um círculo visto de perfil. Os colchetes assinalam as bordas letais.
    draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.29))
    draw_circle(Vector2.ZERO, raio, Color("520b2750"))
    draw_arc(Vector2.ZERO, raio, 0, TAU, 32, bordo, 3)
    if f > 0.0: draw_arc(Vector2.ZERO, raio - 4, -PI/2, TAU*f-PI/2, 32, nucleo, 3)
    draw_set_transform(Vector2.ZERO)
    for lado in [-1, 1]:
        var x: float = lado * raio
        draw_line(Vector2(x,2), Vector2(x,-9), bordo, 3)
        draw_line(Vector2(x,-9), Vector2(x-lado*5,-9), nucleo, 2)
    if not explodiu:
        var y := roundf(-altura - (1.0 - f) * 17)
        draw_rect(Rect2(-1,y+5,2,-y-5), Color(bordo, 0.32))
        for i in 2:
            draw_polyline(PackedVector2Array([Vector2(-6,y), Vector2(0,y+5), Vector2(6,y)]), nucleo if i else bordo, 2)
            y -= 6
        return
    var t := clampf((tempo - warning_duration) / 0.3, 0.0, 1.0)
    for i in range(-4,5):
        var a := Vector2(i * (raio - 4) / 4, 0)
        var alto: float = altura * (1.0 - 0.069 * abs(i)) * (1 - t*t)
        var b := a + Vector2(i * 0.8, -alto)
        draw_line(a, b, Color(bordo, 1-t), 7)
        draw_line(a, b * Vector2(1, 0.73), Color(nucleo, 1-t), 3 if menos else 5)
