class_name BossHealthBar
extends Control
## O HUD usa a área segura real. A faixa de toque fica logo abaixo dos comandos.
@export var delay_seconds := 0.35
@export var defeat_seconds := 1.0
@onready var name_label: Label = $BossNameLabel
@onready var hp_bar: ProgressBar = $HealthBar
@onready var damage_delay_bar: ProgressBar = $DamageDelayBar
var alvo: Node
var atraso: Tween
var restante := -1.0
var exibindo := false
var manual := false

func _draw() -> void:
    draw_rect(Rect2(2,0,size.x-4,size.y),Color("100911f3"))
    for x in [0.0,size.x-2]:
        draw_rect(Rect2(x,2,2,size.y-4),Color("6b1b32"))
        draw_rect(Rect2(x,4,2,size.y-8),Color("ff384e"))

func layout(area: Rect2, toque: bool, livre: bool) -> void:
    size = Vector2(136,12 if toque else 19)
    position = Vector2(area.get_center().x-size.x*0.5,area.end.y-size.y-(0 if toque else 6)).round()
    name_label.size = Vector2(51 if toque else 136,11)
    name_label.position = Vector2(3 if toque else 0,0)
    for bar in [hp_bar,damage_delay_bar]:
        bar.position = Vector2(56,4) if toque else Vector2(6,12)
        bar.size = Vector2(74 if toque else 124,4)
    visible = exibindo and livre

func bind_boss(boss: Node, titulo: String, max_hp: int) -> void:
    reset()
    alvo = boss
    show_boss(titulo,max_hp)
    alvo.health_changed.connect(update_health)
    alvo.boss_defeated.connect(finish)

func reset() -> void:
    if is_instance_valid(alvo):
        alvo.health_changed.disconnect(update_health)
        alvo.boss_defeated.disconnect(finish)
    alvo = null
    if atraso: atraso.kill()
    atraso = null
    restante = -1
    exibindo = false
    hide()

func show_boss(boss_name: String, max_hp: int) -> void:
    if atraso: atraso.kill()
    atraso = null
    restante = -1
    name_label.text = boss_name.to_upper()
    for bar in [hp_bar,damage_delay_bar]:
        bar.max_value = maxi(1,max_hp)
        bar.value = max_hp
    exibindo = true
    show()

func update_health(current_hp: int, max_hp := 0) -> void:
    if max_hp > 0:
        hp_bar.max_value = max_hp
        damage_delay_bar.max_value = max_hp
    hp_bar.value = current_hp
    if atraso: atraso.kill()
    atraso = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
    atraso.pause()
    atraso.tween_property(damage_delay_bar,"value",hp_bar.value,delay_seconds)
    if current_hp <= 0: finish()

func finish() -> void:
    if restante < 0: restante = defeat_seconds

func _process(delta: float) -> void:
    if not manual: advance(delta)

func advance(delta: float) -> void:
    if atraso and not atraso.custom_step(delta): atraso = null
    if restante < 0: return
    restante -= delta
    if restante <= 0.00001: reset()
