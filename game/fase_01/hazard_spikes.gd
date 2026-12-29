class_name HazardSpikes
extends Area2D
signal atingiu(jogador: CharacterBody2D, impulso: Vector2)
@export_range(1, 8) var damage := 1
@export var knockback_force := Vector2(220,-320)
@export_range(0, 100) var skate_wear_damage := 15
@export var manual := false
@export_range(0.1, 3.0) var imunidade := 1.1
@export_range(0, 64) var margem_segura := 22
static var pontas: Texture2D

func _ready() -> void:
    set_physics_process(not manual)
    if not pontas:
        var img := Image.create(30,14,false,Image.FORMAT_RGBA8)
        img.fill_rect(Rect2i(0,11,30,3), Color("4d102a"))
        img.fill_rect(Rect2i(0,12,30,1), Color("ff3651"))
        for i in 3:
            var x := i*10+5
            for y in 12:
                var r := y*4/10
                img.fill_rect(Rect2i(x-r-1,y,2*r+2,1),Color("390e27"))
                img.fill_rect(Rect2i(x-r,y,r+1,1),Color("fb2246"))
                img.set_pixel(x-r,y,Color("fff3d4"))
                if r>0:
                    img.set_pixel(x+1,y,Color("fc3055"))
                    img.set_pixel(x-r+1,y,Color("ff975b"))
                if r>1: img.set_pixel(x+2,y,Color("a40c37"))
        pontas = ImageTexture.create_from_image(img)
    $Dentes.texture = pontas

func inseguro(p: Vector2) -> bool:
    var delta := to_local(p).abs()
    return delta.y < 42 and delta.x < $Contato.shape.size.x*0.5 + margem_segura

func _physics_process(_delta: float) -> void:
    for corpo in get_overlapping_bodies():
        if corpo is CharacterBody2D and corpo.is_in_group(&"player"):
            avaliar(corpo)

func avaliar(h: CharacterBody2D) -> void:
    # Conferir sobreposição contínua permite que a proteção expire sobre os dentes.
    if not h.is_in_group(&"player") or not overlaps_body(h) or not inseguro(h.global_position) or h.fim>0: return
    # A fonte informa o desgaste ao próprio Herói. Evita cobrar 25 + 15.
    if not h.take_damage(damage, global_position, skate_wear_damage): return
    var lado := 1.0 if h.global_position.x>=global_position.x else -1.0
    var forca := Vector2(lado*absf(knockback_force.x),knockback_force.y)
    if h.fim<=0:
        h.velocity = forca
        h.protecao = imunidade
        h.piscar_espinho = true
    $Efeitos.emitir()
    atingiu.emit(h, forca)
