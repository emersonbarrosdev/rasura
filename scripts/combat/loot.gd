extends Area2D

const ICON := {
    &"repair": preload("res://art/icons/repair.png"),
    &"special": preload("res://art/icons/special.png"),
    &"stamina": preload("res://art/icons/stamina.png"),
    &"life": preload("res://art/icons/life.png"),
    &"red_jacket": preload("res://art/icons/red_jacket.png")
}
@export_enum("repair","special","stamina","life","red_jacket") var kind := "repair"
@export var reset_each_run := false
@export var refresh := 0.0
var waiting := 0.0
var age := 0.0

func _ready() -> void:
    if reset_each_run: add_to_group(&"loot_skatista")
    $Item.texture = ICON[StringName(kind)]
    body_entered.connect(_collect)
    create_tween().set_loops().tween_method(_bob, 0.0, TAU, 1.5)

func _bob(t: float) -> void:
    $Item.position.y = roundf(sin(t) * 2.0)

func _physics_process(delta: float) -> void:
    age += delta
    if not reset_each_run and refresh <= 0.0 and kind != "red_jacket" and age >= 14.0:
        queue_free()
    if waiting > 0.0:
        waiting -= delta
        if waiting <= 0.0:
            show()
            for body in get_overlapping_bodies():
                _collect(body)

func _collect(body: Node2D) -> void:
    if not visible or not body.has_method("collect_item") or not body.collect_item(StringName(kind)):
        return
    hide()
    if refresh > 0.0:
        waiting = refresh
    elif not reset_each_run:
        queue_free()

func _draw() -> void:
    draw_circle(Vector2.ZERO, 11, Color("10101c"))
    draw_arc(Vector2.ZERO, 10, 0, TAU, 12, Color("dcf5ef"), 1)
    draw_rect(Rect2(-3, 10, 6, 2), Color("ff007f"))
