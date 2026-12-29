extends RefCounted
## Um único canal. Ações só podem ser interrompidas por dano, água ou respawn.
enum State { MOVE, CROUCH, CLIMB, SWIM, RIDE, ATTACK, AIR_KICK, THROW, SPECIAL_DASH, COMBO, KNOCKDOWN, DROWN, DEATH, COLLECT }

signal entered(next: State)

var state := State.MOVE
var elapsed := 0.0
var action_locked: bool:
    get:
        return state in [State.ATTACK, State.AIR_KICK, State.THROW, State.SPECIAL_DASH,
            State.COMBO, State.KNOCKDOWN, State.DROWN, State.DEATH, State.COLLECT]

func change(next: State) -> void:
    if state == next:
        return
    state = next
    elapsed = 0.0
    entered.emit(next)

func tick(delta: float) -> void:
    elapsed += delta
