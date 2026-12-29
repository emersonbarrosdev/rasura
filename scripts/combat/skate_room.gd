extends Node2D
## Bancada de ensaio do skate. Nenhum dado persistente.
@onready var dummy := $Dummy
@onready var player := $Player

func _ready() -> void:
    if get_tree().current_scene==self:
        get_window().title = "Rasura · Skate"

func _unhandled_key_input(event: InputEvent) -> void:
    if not event.is_pressed() or event.is_echo():
        return
    if event.keycode == KEY_V and not player.action_locked:
        dummy.evading = not dummy.evading
        dummy.guarding = false
    if event.keycode == KEY_G and not player.action_locked and dummy.is_targetable():
        dummy.guarding = not dummy.guarding
        dummy.evading = false
    if event.keycode == KEY_B and not player.action_locked:
        player.collect_item(&"red_jacket")
    if event.keycode == KEY_R and get_tree().current_scene==self:
        get_tree().reload_current_scene.call_deferred()

func _draw() -> void:
    # Painéis de luz do galpão e régua de distância sob o piso.
    draw_rect(Rect2(-20,-20,560,330),Color("0c0d19"))
    for x in range(0,512,64):
        var glow := Color("00f0ff") if x < 256 else Color("ff007f")
        draw_rect(Rect2(x+1,52,62,145),Color("17172a"))
        draw_rect(Rect2(x+3,55,58,140),Color("111426"))
        for y in range(62,193,11):
            draw_rect(Rect2(x+5,y,54,1),Color("1a1d31"))
        for y in [57,189]:
            for side in [5,57]:
                draw_rect(Rect2(x+side,y,2,2),Color("53546a"))
        if x in [64,384]:
            draw_rect(Rect2(x-7,46,78,10),Color("080c18"))
            draw_rect(Rect2(x-4,50,72,2),glow)
            draw_rect(Rect2(x,50,64,1),Color.WHITE)
            for i in 8:
                var spread := 5*i
                draw_colored_polygon(PackedVector2Array([Vector2(x,52),Vector2(x+64,52),Vector2(x+64+spread,207),Vector2(x-spread,207)]),Color(glow,0.012))
    for x in [0,508]:
        draw_rect(Rect2(x,52,4,156),Color("44516c"))
    draw_rect(Rect2(0,208,512,80),Color("10121f"))
    draw_rect(Rect2(0,208,512,2),Color("c2c7dd"))
    for x in range(0,512,16):
        var glow := Color("00f0ff") if x<256 else Color("ff007f")
        draw_rect(Rect2(x+1,210,14,2),Color(glow,0.6))
        draw_rect(Rect2(x,215,1,7 if x%64==0 else 3),Color("737992"))
        if x%64==0:
            draw_rect(Rect2(x+2,226,60,31),Color("1a1b2b"))
            draw_rect(Rect2(x+3,227,58,29),Color("131625"))
            for j in 3:
                draw_rect(Rect2(x+19,236+j*4,26,2),Color("090d19"))
    for x in [44,92,164,304]:
        draw_rect(Rect2(x-9,206,18,2),Color("ffdc84"))
