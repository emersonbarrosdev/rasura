class_name DamagePopup
extends Marker2D
## Movimenta apenas o número. Nunca herda o recuo, o clarão ou o fim do alvo.
@export var lifetime := 0.45
@onready var label: Label = $Label
var manual := false
var reduzido := false
var animacao: Tween
var inicio := Vector2.ZERO
var desvio := 0.0
var pesado := false

func show_damage(amount: int, is_heavy := false, lado := 1) -> void:
    inicio = position
    pesado = is_heavy
    desvio = (22.0 if pesado else 16.0)*lado
    label.text = str(amount)
    label.modulate = Color("ffac37") if pesado else Color.WHITE
    scale = Vector2.ONE*(1.3 if pesado else 1.0)
    if animacao: animacao.kill()
    animacao = create_tween()
    animacao.pause()
    animacao.tween_method(_pose,0.0,1.0,lifetime)
    _pose(0.0)

func _pose(t: float) -> void:
    var u := 1.0-(1.0-t)*(1.0-t)
    var salto := Vector2(desvio*u,-38*u-5*sin(t*PI))
    position = (inicio + (Vector2.UP*6*u if reduzido else salto)).round()
    modulate.a = 1.0-smoothstep(0.34,1.0,t)

func _process(delta: float) -> void:
    if not manual: advance(delta)

func advance(delta: float) -> void:
    if animacao and not animacao.custom_step(delta):
        animacao = null
        queue_free()
