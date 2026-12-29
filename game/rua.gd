extends RefCounted
## Conversão dos identificadores de equipamento salvos para a roda do skatista.
enum { IOIO = 2, SKATE = 4, TACO = 5 }
var equipamento := SKATE
const Skate := preload("res://game/skateboard_system.gd")
var skate: Skate
var montado: bool:
	get: return skate != null and skate.is_equipped
	set(value):
		if skate: skate.is_equipped = value

func interromper() -> void:
	montado = false

func equipar(h, item: int) -> void:
	if not h.arsenal.disponivel(item): return
	equipamento = item
	h.equipment_changed.emit(item)
	h.corrente = item == IOIO
	montado = false
	h.troca = h.TROCA
	h.efeito.emit("sinal")
