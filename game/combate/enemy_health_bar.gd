class_name EnemyHealthBar
extends ProgressBar

@export var hide_when_full := true

func setup(max_hp: int) -> void:
    # O tema padrão pode aplicar a altura da fonte antes de ocultar a porcentagem.
    size = Vector2(32,4)
    max_value = maxi(1, max_hp)
    update_health(max_hp)

func update_health(current_hp: int) -> void:
    value = clampi(current_hp, 0, int(max_value))
    visible = value > 0 and (not hide_when_full or value < max_value)
