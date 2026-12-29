extends Node2D
## AnimatedSprite2D controla o ciclo de poses. AnimationPlayer cuida dos efeitos.
@onready var sprite: AnimatedSprite2D = $Silhouette
const Feel := preload("res://scripts/player/gm_feel_locomotion.gd")
@onready var effects: Feel = $AnimationPlayer
@onready var dust: GPUParticles2D = $"../Dust"
@onready var streaks: GPUParticles2D = $"../SpeedLines"

# O banco da cena define a duração de cada passada.
const Locomotion := preload("res://scripts/player/locomotion_fluidity.gd")
var gait := Locomotion.new()
const RUN_ENTER := 133.0
const RUN_EXIT := 113.0
# Entrada e saída distintas. A queda não volta ao ápice sem novo impulso.
const APEX_IN := 68.0
const APEX_OUT := 96.0
const GAITS := Locomotion.GAITS

var walk_base_speed := 144.0
var run_base_speed := 185.0
var rise_clip := &"jump_up"
var idle_clip := &"idle"
var state: StringName
var fall_gravity := 1950.0
var floor_y := 0.0
var fall_target_y := 0.0
var zero_step := false
var dash_has_painted_trail := false

func _ready() -> void:
    floor_y = global_position.y
    if _count(&"jump") > 0:
        rise_clip = &"jump"
    _play(&"idle")

func _count(clip: StringName) -> int:
    var bank := sprite.sprite_frames
    return bank.get_frame_count(clip) if bank and bank.has_animation(clip) else 0

func _play(next: StringName) -> void:
    if state == next and sprite.animation == next and sprite.visible:
        return
    if next in [&"skate_mount", &"skate_ride", &"skate_flip", &"skate_dismount"]:
        effects.settle_for_board()
    var clip := next
    if next in [&"run", &"turn"] and _count(next) < 2:
        clip = &"walk"
    if clip == &"land_step" and not _count(clip):
        clip = &"land"
    if not _count(clip):
        clip = &"idle"
    if not _count(clip):
        sprite.hide()
        return
    sprite.show()
    if state != &"" and sprite.animation == clip:
        state = next
        return
    var previous := state
    state = next
    sprite.speed_scale = 1.0
    if clip in GAITS:
        gait.enter(sprite,clip,previous)
    else:
        if previous in GAITS or previous == &"turn":
            sprite.skew = 0.0
        sprite.play(clip)

# Nos clipes de duração uniforme o motor distribui as poses no tempo disponível.
func _fit(seconds: float) -> void:
    if not sprite.visible or sprite.animation != state:
        return
    var fps := sprite.sprite_frames.get_animation_speed(state)
    var left := _count(state) - sprite.frame - sprite.frame_progress
    if fps > 0.0 and left > 0.0:
        sprite.speed_scale = clampf(left / (fps * maxf(seconds, 0.025)), 0.35, 3.0)

# O evento do AnimationPlayer usa o contato salvo antes de move_and_slide().
func dust_burst() -> void:
    dust.restart()

func take_off(contact: Vector2, in_air: bool, speed: float, gravity: float) -> void:
    floor_y = contact.y
    # Um novo impulso ainda na subida é um novo ciclo, mesmo com o mesmo nome.
    if in_air and sprite.animation == rise_clip:
        sprite.stop()
        sprite.play(rise_clip)
    _play(rise_clip)
    shorten_rise(speed, gravity)
    if not in_air:
        dust.global_position = contact
        dust.amount_ratio = 0.48
    effects.pulse(&"air_jump" if in_air else &"take_off")

func shorten_rise(speed: float, gravity: float) -> void:
    # Um corte altera a velocidade de reprodução uma vez, sem trocar a pose.
    if state == rise_clip and gravity > 0.0:
        _fit((speed - APEX_IN) / gravity)

func land(speed: float, moving: bool) -> void:
    _play(&"land_step" if moving else &"land")
    dust.global_position = global_position
    dust.amount_ratio = clampf(speed / 470.0, 0.4, 1.0)
    effects.pulse(&"land_soft" if speed < 370.0 else &"land_squash")

func start_dash(facing: int, duration: float) -> void:
    sprite.flip_h = facing < 0
    _play(&"dash")
    # O emissor segue o tronco, cada risco já emitido segue no espaço global.
    var spray := streaks.process_material as ParticleProcessMaterial
    spray.direction = Vector3(-facing, 0, 0)
    streaks.position.x = -facing * 6.0
    streaks.restart()
    _fit(duration)
    effects.pulse(&"dash_flash")

func _in_transition() -> bool:
    # A sinalização de término pode chegar depois da última exposição completa.
    if not sprite.is_playing() or sprite.animation != state:
        return false
    return sprite.frame < _count(state) - 1 or sprite.frame_progress < 0.99999

func sync_motion(motion: Vector2, facing: int, grounded: bool, dashing: bool,
        sprint_speed: float, moving: bool) -> void:
    if dashing and dash_has_painted_trail:
        return  # A cauda desenhada conserva o lado da arrancada.
    var turned := sprite.flip_h != (facing < 0)
    sprite.flip_h = facing < 0
    if not dashing and streaks.emitting:
        streaks.emitting = false
    if dashing:
        return  # start_dash já iniciou o clipe antes da primeira cópia do rastro.
    if not grounded:
        _air(motion.y)
        return

    floor_y = global_position.y
    var speed := absf(motion.x)
    var handoff := moving and not zero_step and speed < 0.3
    zero_step = speed < 0.3
    # A saída forçada da prancha é só visual. Salto, dash e golpes têm prioridade.
    if state == &"skate_dismount" and _in_transition():
        return
    # Empurrar a parede da recuperação não significa que a passada começou.
    if state == &"climb_exit" and not moving and _in_transition():
        return
    if (state == &"land_step" or (state == &"land" and speed < 0.3)) and _in_transition():
        return
    if turned and state in GAITS and motion.x * facing < -28.0:
        _play(&"turn")
        return
    if state == &"turn" and _in_transition() and moving and not turned:
        return
    if speed < 0.3 and not (handoff and state in GAITS):
        _play(idle_clip)
        return

    # O sprint exige comando explícito. Histerese evita oscilações no analógico.
    var sprinting := state == &"run" or state == &"turn"
    var fast := sprint_speed > (RUN_EXIT if sprinting else RUN_ENTER)
    if not sprinting and speed < RUN_EXIT:
        fast = false
    _play(&"run" if fast else &"walk")
    if sprite.visible and sprite.animation in GAITS:
        var base := run_base_speed if sprite.animation == &"run" else walk_base_speed
        sprite.speed_scale = gait.rate(sprite,speed,base)

func sync_ladder(height_px: float, total: float, rung: float) -> void:
    # O skatista está de costas. Virá-lo aqui trocaria o skate de ombro.
    sprite.flip_h = false
    var last_step := height_px >= total - rung and _count(&"climb_top") > 0
    var clip := &"climb_top" if last_step else &"climb"
    var count := _count(clip)
    if count == 0:
        _play(&"idle")
        return
    if state != clip:
        _play(clip)
        sprite.pause()  # Um único relógio. O avanço vertical escolhe a célula.
    var step := height_px / rung
    var phase := 1.0 - (total-height_px)/rung if last_step else fposmod(step,2.0)*0.5
    var cell := clampi(roundi(phase*count),0,count-1) if last_step else roundi(phase*count)%count
    if cell != sprite.frame:
        sprite.set_frame_and_progress(cell,0.0)

func _air(vertical: float) -> void:
    if vertical < -APEX_IN:
        _play(rise_clip)
        return
    if state in [rise_clip, &"apex"] and vertical <= APEX_OUT:
        _play(&"apex")
        return
    # Sair andando da borda entra direto em queda. Ao cruzar a outra borda,
    # ajuste só a cadência restante e mantenha o quadro que já está em curso.
    if state != &"fall" or absf(floor_y - fall_target_y) > 1.0:
        _play(&"fall")
        fall_target_y = floor_y
        var height := maxf(0.0, floor_y - global_position.y)
        var impact := sqrt(vertical * vertical + 2.0 * fall_gravity * height)
        _fit((impact - vertical) / maxf(fall_gravity, 1.0))

# O playground sem equipamento não precisa carregar os recursos de combate.
func set_jacket_palette(color: Color) -> void:
    var palette = load("res://scripts/combat/jacket_palette.gd").new()
    palette.bind_to(sprite,color)
