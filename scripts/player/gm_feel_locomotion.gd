class_name GMFeelLocomotion
extends AnimationPlayer
## O mixer do Visual é o único dono de escala, cor e poeira.
## O corpo e a cápsula são externos à raiz das trilhas.

@export_range(18.0, 30.0, 0.5) var recover_speed := 21.0
const AUTHORED_RATE := 18.0

func pulse(clip: StringName) -> void:
    var interrupted := is_playing()
    if current_animation == clip:
        stop(true)
    # O dash tem duração própria, sincronizada com o início do rastro.
    var rate := 1.0 if clip == &"dash_flash" else recover_speed / AUTHORED_RATE
    play(clip, 0.0, rate)
    if not interrupted:
        advance(0.0)

func settle_for_board() -> void:
    if not is_playing():
        return
    # A montagem pode começar no próprio tick seguinte ao contato.
    # Aplique a pose neutra antes de mostrar as rodas, sem repetir a poeira.
    play(&"RESET", 0.0)
    advance(0.0)
    stop(true)
