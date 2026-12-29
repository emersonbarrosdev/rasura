extends Node2D
## Estado do equipamento de Sete Pontes. Posições de voo em coordenadas da fase.
const R:=preload("res://game/rua.gd")
const ORDEM:=[R.SKATE,R.IOIO,R.TACO]
const NOMES:=["SKATE","IO-IÔ","TACO DE BEISEBOL"]
var selecionando:=false
var aviso:=""
var restante:=0.
var argolas:Array[Area2D]=[]
var h

func _ready() -> void:
 h=get_parent()

func nome(id:int) -> String:
 return NOMES[ORDEM.find(id)]

func disponivel(id:int) -> bool:
 return id in ORDEM and (id!=R.SKATE or h.skate.current_durability>0)

func anunciar(msg:String) -> void:
 aviso=msg
 restante=1.35

func pedir(id:int) -> void:
 if disponivel(id) and h.can_start_action():
  h.rua.equipar(h,id)
 else:
  anunciar("SEM TROCA")

func reiniciar() -> void:
 h.skate.repair(h.skate.max_durability)
 restante=0

func argola_proxima() -> Area2D:
 var melhor:Area2D
 var menor:=INF
 for a in argolas:
  var delta:Vector2=a.global_position-h.global_position
  if delta.x*h.sentido<14 or delta.y> -34 or delta.length()>161:continue
  if delta.length()<menor:
   menor=delta.length()
   melhor=a
 return melhor
