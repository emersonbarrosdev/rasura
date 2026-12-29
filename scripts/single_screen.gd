extends "res://scripts/core/level_root.gd"
## O relógio da sala, a câmera e a tinta continuam durante o impacto.
const ArenaCameraRig := preload("res://scripts/camera/arena_camera_rig.gd")
@export var ink_burst: PackedScene
@onready var fighters := $Fighters
@onready var enemy := $Fighters/Borrador
@onready var camera: ArenaCameraRig = $Camera2D
var freeze_left := 0.0
var _previous_mode := Node.PROCESS_MODE_INHERIT

func _ready() -> void:
    super()
    hero.origin = hero.global_position
    get_window().title = "Rasura · Bancada de combate" if standalone else "Rasura · Fase 01 · Ensaio no cais"
    hero.hurt.connect(_on_player_hurt)
    enemy.impact.connect(_on_enemy_impact)
    enemy.died.connect(_on_enemy_died)
    enemy.respawned.connect(hero.refill)
    AudioManager.play_stage_theme()

func _exit_tree() -> void:
    AudioManager.stop_session()

func _physics_process(delta: float) -> void:
    if freeze_left > 0.0:
        freeze_left -= delta
        if freeze_left <= 0.0:
            _release_hitstop()
    AudioManager.set_skate_rolling(hero.state == hero.State.RIDE and absf(hero.velocity.x) > 1,
        absf(hero.velocity.x) / hero.ride_speed, freeze_left > 0)

func _stop(direction: int, heavy: bool) -> void:
    if not can_process():
        return
    camera.add_trauma(direction, heavy)
    if hero.tuning.hitstop <= 0.0:
        return
    if freeze_left <= 0.0:
        _previous_mode = fighters.process_mode
        fighters.process_mode = Node.PROCESS_MODE_DISABLED
    freeze_left = maxf(freeze_left, hero.tuning.hitstop)

func _release_hitstop() -> void:
    freeze_left = 0.0
    if fighters.process_mode == Node.PROCESS_MODE_DISABLED:
        fighters.process_mode = _previous_mode

func _notification(what: int) -> void:
    if what in [NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_PAUSED]:
        if freeze_left > 0.0:
            _release_hitstop()

func _spawn_ink(at: Vector2, direction: int, tint: Color, stain := false) -> void:
    var ink := ink_burst.instantiate()
    ink.hitstop_sec = 0.0 # A sala já controla a retenção local dos dois lutadores.
    add_child(ink)
    ink.global_position = at
    if stain:
        ink.burst(tint, Vector2.RIGHT * direction)
    else:
        ink.splash(tint, Vector2.RIGHT * direction)

func _on_player_hurt(at: Vector2, direction: int) -> void:
    _stop(direction, true)
    AudioManager.play_sfx("player_hurt")
    _spawn_ink(at, direction, Color("00d6d4"))

func _on_enemy_impact(at: Vector2, direction: int, lethal: bool) -> void:
    if lethal:
        return # A baixa já disparou died. Não duplicar o efeito ou o áudio.
    _stop(direction, false)
    AudioManager.play_sfx("hit_flesh")
    _spawn_ink(at, direction, Color("df479a"))

func _on_enemy_died(at: Vector2, direction: int) -> void:
    _stop(direction, true)
    AudioManager.play_sfx("aoe_explode")
    _spawn_ink(at, direction, Color("9529a3"), true)
