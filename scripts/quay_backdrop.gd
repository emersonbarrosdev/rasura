extends Node2D
## Recorte do mesmo cais, sem carregar a campanha ou suas portas.
@export var bay: Texture2D
@export var arcade: Texture2D
@export var records: Texture2D
@export var pier: Texture2D
@export var floor_shape: CollisionShape2D
var clock := 0.0
var pier_end := 492.0

func _ready() -> void:
    # Na fase, o corte do piso desenhado acompanha a borda física.
    if floor_shape:
        var floor_rect := floor_shape.shape.get_rect()
        pier_end = to_local(floor_shape.to_global(floor_rect.end)).x
    # As fachadas foram importadas com mipmaps. O skatista mantém Nearest puro.
    texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS

func _process(delta: float) -> void:
    clock += delta
    material.set_shader_parameter(&"relogio", clock)
    queue_redraw()

func _draw() -> void:
    draw_texture_rect(bay, Rect2(-150, -69, 780, 439), false, Color("c5b8da"))
    for sag in [23, 31]:
        var line := PackedVector2Array()
        for i in 41:
            var u := i / 40.0
            line.append(Vector2(70 + 344*u, 61 - 17*u + 4*sag*u*(1-u)).round())
        draw_polyline(line, Color("100d20"), 1.5)
    for x in range(112, 384, 32):
        draw_rect(Rect2(x, 191, 2, 25), Color("110f22"))
        draw_rect(Rect2(x, 191, 2, 1), Color("da819d"))
    for y in [192,201,210]:
        draw_rect(Rect2(112, y, 272, 2), Color("120f23"))
        draw_rect(Rect2(112, y, 272, 0.8), Color("66435e"))
    draw_texture_rect(arcade, Rect2(-48, 46, 234, 170), false, Color("c6b0c1"))
    draw_texture_rect_region(records, Rect2(329, 39, 326, 177), Rect2(0,0,1672,890), Color("ccb8ce"))
    for ledge: Rect2 in [Rect2(-48, 46, 234, 5), Rect2(329, 39, 326, 5)]:
        var x := ledge.position.x
        var y := ledge.position.y
        var width := ledge.size.x
        var facade := arcade if x < 0 else records
        draw_texture_rect_region(facade, Rect2(x,-6,width,y+6), Rect2(0,10,1672,216), Color("493a5c"))
        draw_rect(ledge.grow(1), Color("130e21"))
        draw_rect(Rect2(x, y+1, width, 1), Color("77405b"))
    for i in 6:
        draw_rect(Rect2(-16, 151+i*10, 512, 65-i*10), Color("08051712"))
    # A marquise é o único desnível. Sua borda coincide com o colisor.
    for x in [14, 76]:
        draw_line(Vector2(x, 156), Vector2(x, 132), Color("090820"), 2.5)
        draw_line(Vector2(x, 132), Vector2(x+6, 156), Color("712744"), 1.2)
    draw_texture_rect_region(pier, Rect2(8, 156, 80, 8), Rect2(513, 0, 333, 34))
    draw_rect(Rect2(8, 156, 80, 1), Color("ffc8a6"))
    for i in 6:
        var start := -12 + i*84
        var span := minf(84, pier_end - start)
        if span <= 0:
            break
        draw_texture_rect_region(pier, Rect2(start, 216, span, 60),
            Rect2(513 + (i%3)*333, 0, 333*span/84, 260), Color("94788d"))
    draw_rect(Rect2(-12,216,pier_end+12,1),Color("ffc79e"))
    draw_rect(Rect2(-12,217,pier_end+12,1),Color("d44a60"))
    for i in 28:
        var x := i*18 - 8
        if x + 8 > pier_end:
            break
        draw_rect(Rect2(x,216,1,2), Color("5d3550"))
        draw_rect(Rect2(x+1,218,7,1), Color(Color("ff50a6"), 0.5 + 0.32*sin(x*0.075-clock*3)))
    if pier_end < 480:
        # O reflexo da baía continua visível entre a borda e a água.
        draw_rect(Rect2(pier_end,216,500-pier_end,64),Color("080921a0"))
        draw_texture_rect_region(bay, Rect2(pier_end,239,64,36),
            Rect2(bay.get_width()*0.46,bay.get_height()*0.78,bay.get_width()*0.11,bay.get_height()*0.18),
            Color("ae96b4"))
        draw_rect(Rect2(pier_end,238,64,1),Color("76284b"))
        draw_rect(Rect2(pier_end-2,216,2,25),Color("a63d56"))
        for i in 3:
            draw_line(Vector2(pier_end-21+i*7,222),Vector2(pier_end-17+i*7,217),Color("ffc378"),2)
        for i in 12:
            var x := pier_end + fposmod(17*i + clock*6,52)
            var tint := Color("ff6499") if i%3 == 0 else Color("51e3ed")
            draw_rect(Rect2(x,241+(i*7)%29,4+i%5,1),Color(tint,0.34+0.22*sin(i+clock*3)))
    # Garoa atrás das silhuetas e reflexos quebrados na superfície.
    var rain := PackedVector2Array()
    for i in 130:
        var p := Vector2(fposmod(i*77.67 - clock*37.0, 512) - 16, fposmod(i*71.27 + clock*(176+i%57), 288) - 10)
        rain.append(p)
        rain.append(p + Vector2(-1.5, 7.0))
    draw_multiline(rain, Color("b6dfff43"), 0.8)
    for i in 44:
        var tick := fposmod(clock * 2.4 + i*3.83, 1)
        if tick < 0.4 and (i*83)%480 < pier_end:
            draw_rect(Rect2((i*83)%480 - tick*6, 215 - i%6, 1+tick*14, 1),Color(1,0.72,0.78,0.44-tick))
