extends Node2D
## Conecta derrotas reais. A troca de cena descarta também as marcas restantes.
const BURST := preload("res://scenes/fx/ink_burst.tscn")
const PALETTE := [Color("12151c"),Color("b87a2c"),Color("8f2d38")]
# A cor da campanha acompanha o inimigo, mesmo se os setores forem reordenados.
const CAMPAIGN_INKS := {
    &"Fagulha": Color("12151c"),
    &"Bote": Color("b87a2c"),
    &"Disparo": Color("8f2d38"),
}
@export var targets: Array[NodePath] = []
@export var campaign := false
signal ink_started(effect: Node2D)

func _ready() -> void:
    for i in targets.size():
        var enemy := get_node_or_null(targets[i]) as CharacterBody2D
        if enemy == null or not enemy.has_signal(&"defeated"):
            push_warning("InkDeaths sem alvo válido em %s" % targets[i])
            continue
        var tint: Color = PALETTE[i % PALETTE.size()]
        if campaign:
            tint = CAMPAIGN_INKS.get(enemy.name,tint)
        if enemy.has_signal(&"struck"):
            enemy.connect(&"struck",_on_strike.bind(enemy,tint))
        var on_death := _on_defeat.bind(enemy,tint)
        if not enemy.is_connected(&"defeated",on_death):
            enemy.connect(&"defeated",on_death)

func _on_strike(_damage: int, _down: bool, enemy: CharacterBody2D, tint: Color) -> void:
    # O golpe final já emitiu defeated. Ele só deve gerar uma mancha.
    if enemy.get("hp") <= 0 or (campaign and (enemy.reduzido or enemy.sem_luz)):
        return
    var fx := BURST.instantiate()
    if campaign:
        enemy.get_parent().add_child(fx)
        fx.z_index = enemy.z_index
    else: add_child(fx)
    var dir := signf(enemy.velocity.x)
    fx.global_position = enemy.global_position + Vector2(-dir*5,-22)
    fx.hitstop_requested.connect(_hold.bind(enemy),CONNECT_ONE_SHOT)
    fx.splash(tint,Vector2(dir,0))

func _on_defeat(feet: Vector2, enemy: CharacterBody2D, tint: Color) -> void:
    if campaign and (enemy.get("reduzido") or enemy.get("sem_luz")):
        return
    var fx := BURST.instantiate()
    # A campanha transfere Setores para seu SubViewport depois do _ready.
    # Só o pai do inimigo garante a mesma câmera na hora do impacto.
    if campaign:
        enemy.get_parent().add_child(fx)
        fx.z_index = enemy.z_index
    else:
        add_child(fx)
    fx.global_position = feet + Vector2.UP*18
    var dir := signf(enemy.velocity.x)
    if is_zero_approx(dir) and campaign:
        dir = -signf(enemy.get("sentido"))
    fx.hitstop_requested.connect(_hold.bind(enemy),CONNECT_ONE_SHOT)
    fx.burst(tint, Vector2(dir,0))
    ink_started.emit(fx)

func _hold(seconds: float, enemy: CharacterBody2D) -> void:
    # Só o relógio local do Distrito controla o hitstop da campanha.
    # Evita restaurar uma escala que pertença à pausa ou à roda de armas.
    if campaign:
        var stage := get_parent()
        var ticks := roundi(seconds * Engine.physics_ticks_per_second)
        stage.set("congelar",maxi(stage.get("congelar"),ticks))
    else:
        enemy.call(&"hold_defeat_pose",seconds)
