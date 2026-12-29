extends Area2D
## A sala continua viva durante a leitura. Somente o herói e o HUD de ações
## cedem o controle ao selo. A transição é sempre propriedade do roteador.
const Puzzle := preload("res://scripts/world/capsule_puzzle_state.gd")
@export var seal_id := &"submundo_01_selo"
@export var upper_return_marker := &"post_capsule_exit"
@export var puzzle_sequence: Array[int] = [0,2,1]
@export_range(1,5) var max_attempts := 3
@export_range(0.25,3.0,0.05) var lockout_duration := 1.5
@export_range(1,100) var hp_penalty := 25
@onready var level: LevelRoot = get_parent()
@onready var panel := $Overlay/Seal
@onready var hud := $"../Indicators"
@onready var controls := $"../Indicators/Controls"
@onready var settings := $"../Indicators/Settings"
@onready var lamp := $"../Lamp"
var puzzle := Puzzle.new()
var inside := false
var checkpoint := false
var dismissed := false
var _clock := 0.0
var _saved_mode := Node.PROCESS_MODE_INHERIT

func _ready() -> void:
    puzzle.configure(puzzle_sequence, max_attempts, lockout_duration)
    puzzle.failed_round.connect(_penalty)
    puzzle.solved.connect(_ascend)
    panel.selected.connect(_choose)
    panel.cancelled.connect(_dismiss)
    controls.layout_changed.connect(_fit_controls)
    TransitionRouter.transition_failed.connect(_retry)
    body_entered.connect(_presence.bind(true))
    body_exited.connect(_presence.bind(false))

func _fit_controls() -> void:
    if panel.visible:
        panel.fit_panel(controls.safe_rect)

func _presence(body: Node2D, entered: bool) -> void:
    if body != level.hero:
        return
    inside = entered
    if not entered:
        _dismiss()
        dismissed = false

func _physics_process(delta: float) -> void:
    var actor = level.hero
    if not checkpoint and actor.global_position.x >= lamp.global_position.x:
        checkpoint = true
        actor.origin = lamp.global_position
        level.run_state.checkpoint_id = lamp.name
        AudioManager.play_sfx("pickup",0.02,-14)
    puzzle.tick(delta)
    _clock += delta
    queue_redraw()
    if panel.visible:
        panel.queue_redraw()
        return
    if not inside or dismissed or not actor.is_on_floor() or not actor.can_start_action() or actor.gear.hp <= 0:
        return
    if level.seal_completed(seal_id):
        _ascend()
        return
    InputRouter.clear_all_inputs(false)
    actor.velocity = Vector2.ZERO
    actor.visual.sync_motion(Vector2.ZERO,actor.facing,true,false,0.0,false)
    _saved_mode = actor.process_mode
    actor.process_mode = Node.PROCESS_MODE_DISABLED
    controls.process_mode = Node.PROCESS_MODE_DISABLED
    settings.process_mode = Node.PROCESS_MODE_DISABLED
    hud.hide()
    puzzle.open()
    panel.open(puzzle, actor.gear, controls.safe_rect)

func _choose(symbol: int) -> void:
    if not inside or puzzle.phase != Puzzle.Phase.SOLVING or puzzle.wait_left > 0:
        return
    puzzle.submit(symbol)
    AudioManager.play_sfx("hit_block" if puzzle.wait_left > 0 else "pickup",0.04,-12)

func _dismiss() -> void:
    if not panel.visible or puzzle.phase == Puzzle.Phase.ASCENDING:
        return
    panel.hide()
    dismissed = true
    puzzle.close()
    level.hero.process_mode = _saved_mode
    controls.process_mode = Node.PROCESS_MODE_INHERIT
    settings.process_mode = Node.PROCESS_MODE_ALWAYS
    hud.show()
    InputRouter.clear_all_inputs(false)

func _penalty() -> void:
    var hero = level.hero
    hero.last_safe = lamp.global_position
    hero.apply_hazard_damage(hp_penalty, &"capsule_seal_backfire")
    if hero.gear.hp == 0:
        _dismiss()

func _ascend() -> void:
    var state := level.capture_handoff()
    state.source_zone_id = &"underworld_capsule_room"
    state.return_marker = upper_return_marker
    state.seal_id = seal_id
    state.seal_solved = true
    state.facing = 1
    puzzle.phase = Puzzle.Phase.ASCENDING
    var error := TransitionRouter.request_handoff_transition(state.return_scene_path,state,level.QUEDA)
    if error != OK:
        _retry(state.return_scene_path,error)

func _retry(_path: String, _error: Error) -> void:
    if puzzle.phase != Puzzle.Phase.ASCENDING:
        return
    puzzle.close()
    if panel.visible:
        puzzle.open()
    else:
        dismissed = true

func _draw() -> void:
    # Livro em pé, lacre de cera e lâmpada que registra a travessia.
    var lamp_x: float = lamp.position.x - position.x
    var gold := Color("ffcf75")
    var jade := Color("72efd1")
    var ink := Color("171126")
    var lit := jade if checkpoint else Color("947882")
    draw_rect(Rect2(lamp_x-2,-22,4,22),ink)
    draw_rect(Rect2(lamp_x-5,-26,10,13),ink)
    draw_rect(Rect2(lamp_x-3,-24,6,9),lit)
    draw_circle(Vector2(lamp_x,-20),11,Color(lit,0.15))
    for side in [-1,1]:
        var x: int = side*10
        draw_rect(Rect2(x-10,-45,20,45),ink)
        draw_rect(Rect2(x-8,-43,16,40),Color("623145"))
        draw_rect(Rect2(x-7,-41,14,36),Color("321e36"))
        for y in [-42,-7]:
            draw_rect(Rect2(x-7,y,14,2),gold)
        draw_line(Vector2(x+side*6,-39),Vector2(x+side*6,-7),Color("b17058"))
    draw_rect(Rect2(-1,-45,2,45),gold)
    var center := Vector2(0,-23+roundf(sin(_clock*3)))
    draw_circle(center,10,ink)
    draw_circle(center,8,Color("d83855"))
    draw_circle(center,6,Color("932444"))
    draw_polyline(PackedVector2Array([center+Vector2(-3,0),center+Vector2(0,-4),center+Vector2(3,0),
        center+Vector2(0,4),center+Vector2(-3,0)]),gold,1.5)
    for i in 4:
        var t := fposmod(_clock*0.55+i*0.25,1.0)
        draw_rect(Rect2(roundf(sin(i*7+t)*15),-44-roundf(t*14),2,2),Color(jade,1-t))
