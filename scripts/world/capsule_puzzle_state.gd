extends RefCounted
## A rodada pertence à sala. O selo só viaja depois do último acerto.
enum Phase { LOCKED, SOLVING, BACKFIRE, ASCENDING }
signal failed_round
signal solved

var phase := Phase.LOCKED
var sequence: Array[int]
var max_attempts := 3
var remaining := 3
var progress := 0
var delay := 1.5
var wait_left := 0.0

func configure(symbols: Array[int], attempts: int, lockout: float) -> void:
    sequence = symbols.duplicate()
    if sequence.is_empty() or sequence.size() > 8 or sequence.any(func(i): return i < 0 or i > 2):
        sequence = [0,2,1]
    max_attempts = maxi(1, attempts)
    remaining = max_attempts
    delay = maxf(0.25, lockout)

func open() -> void:
    if phase == Phase.LOCKED:
        phase = Phase.SOLVING

func close() -> void:
    phase = Phase.LOCKED
    progress = 0

func tick(delta: float) -> void:
    wait_left = maxf(0,wait_left-delta)
    if wait_left <= 0 and phase == Phase.BACKFIRE:
        phase = Phase.SOLVING

func submit(symbol: int) -> void:
    if phase != Phase.SOLVING or wait_left > 0.0 or symbol < 0 or symbol > 2:
        return
    if symbol == sequence[progress]:
        progress += 1
        if progress == sequence.size():
            phase = Phase.ASCENDING
            solved.emit()
        return
    progress = 0
    remaining -= 1
    phase = Phase.BACKFIRE
    wait_left = delay if remaining == 0 else delay * 0.5
    if remaining == 0:
        remaining = max_attempts
        failed_round.emit()
