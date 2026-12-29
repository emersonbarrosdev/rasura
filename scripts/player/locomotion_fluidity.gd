extends RefCounted
## Um relógio só, o do AnimatedSprite2D. A passada e a oscilação do
## quadril são desenhadas na mesma fase pelo gerador do atlas.
const GAITS := [&"walk", &"run"]
const LEAN_MAX_DEG := 6.5
const MAX_RATE := 1.45

var transferring := false
var last_speed := 0.0

# O gerador normaliza a soma dos pesos para o número de quadros.
# Assim, FPS * comprimento / quadros é a velocidade do desenho a 1x.
func reference_speed(bank: SpriteFrames, clip: StringName) -> float:
    var key := &"run_stride" if clip == &"run" else &"walk_stride"
    var stride := float(bank.get_meta(key, 0.0))
    return stride * bank.get_animation_speed(clip) / maxi(1, bank.get_frame_count(clip))

func rate(sprite: AnimatedSprite2D, speed: float, fallback: float) -> float:
    var ref := reference_speed(sprite.sprite_frames, sprite.animation)
    if ref <= 0.0:
        return clampf(speed / maxf(fallback,1.0), 0.75, MAX_RATE)
    return minf(speed / ref, MAX_RATE)

# Conservar a fração do tempo de apoio ao trocar walk e run.
# Este cálculo só roda na troca. Não há escrita de frame a cada tick.
func phase(sprite: AnimatedSprite2D) -> float:
    var bank := sprite.sprite_frames
    var clip := sprite.animation
    var elapsed := sprite.frame_progress * bank.get_frame_duration(clip, sprite.frame)
    for i in sprite.frame:
        elapsed += bank.get_frame_duration(clip, i)
    return fposmod(elapsed / bank.get_frame_count(clip), 1.0)

func enter(sprite: AnimatedSprite2D, clip: StringName, previous: StringName) -> void:
    var fraction := 0.0
    if previous in GAITS and sprite.animation in GAITS:
        fraction = phase(sprite)
    elif previous == &"turn":
        fraction = 0.115 # Peso recebido pelo pé da frente durante a virada.
    elif previous == &"land_step":
        fraction = 0.16 # O contato já foi exibido no pouso.
    transferring = true
    sprite.play(clip)
    if fraction > 0.0:
        var bank := sprite.sprite_frames
        var count := bank.get_frame_count(clip)
        var time := fraction * count
        for i in count:
            var duration := bank.get_frame_duration(clip, i)
            if time < duration or i == count-1:
                sprite.set_frame_and_progress(i, clampf(time / duration, 0.0, 1.0))
                break
            time -= duration
    transferring = false

func lean(sprite: AnimatedSprite2D, vx: float, delta: float) -> float:
    if sprite.animation not in GAITS and sprite.animation != &"turn":
        last_speed = 0.0
        return 0.0
    var accel := (vx - last_speed) / maxf(delta,0.001)
    last_speed = vx
    var drive := clampf(vx / 220.0, -1.0, 1.0)
    var load := clampf(accel / 3000.0, -1.0, 1.0)
    var amount := clampf(0.58 * drive + 0.65 * load, -1.0, 1.0)
    # Inclina ao redor da sola. O pé nunca orbita o centro do desenho.
    return lerpf(sprite.skew, deg_to_rad(LEAN_MAX_DEG) * amount, 1.0-exp(-22.0*delta))
