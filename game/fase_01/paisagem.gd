extends Node2D
## O movimento vem das três Parallax2D. Cada plano mantém os comandos de
## desenho em cache, sem recalcular as janelas ou os fios por passo de física.
const BAIA := preload("res://assets/ambiente/baia_87.png")
const TORRES := preload("res://assets/ambiente/ilhas_1.png")
const FERRO := preload("res://assets/ambiente/ferro_87.png")
const NEON := preload("res://game/luzes_87.gdshader")
const CARVAO := Color("0b0c1c")
const ACO := Color("484156")
const OURO := Color("ffac55")
const MENTA := Color("58f3e5")
const MODULO := 16
@onready var mar: Parallax2D = $Horizonte
@onready var predios: Parallax2D = $Predios
@onready var rua: Parallax2D = $Rua
@onready var muros: TileMapLayer = $Rua/Muretas
var luz := ShaderMaterial.new()
var brilho: GradientTexture2D

func _ready() -> void:
    construir_muros()
    if DisplayServer.get_name()=="headless": return
    luz.shader = NEON
    predios.material = luz
    rua.material = luz
    mar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
    rua.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
    brilho = GradientTexture2D.new()
    brilho.gradient = Gradient.new()
    brilho.gradient.colors = PackedColorArray([Color.WHITE,Color(1,1,1,0.12),Color(1,1,1,0)])
    brilho.gradient.offsets = PackedFloat32Array([0,0.45,1])
    brilho.fill = GradientTexture2D.FILL_RADIAL
    brilho.fill_from = Vector2(0.5,0.5)
    brilho.fill_to = Vector2(1,0.5)
    mar.draw.connect(horizonte)
    predios.draw.connect(silhuetas)
    rua.draw.connect(calcada)

func iluminar(tempo: float, reduzido: bool) -> void:
    luz.set_shader_parameter("relogio",tempo)
    luz.set_shader_parameter("intensidade",0.0 if reduzido else 0.8)

func horizonte() -> void:
    mar.draw_texture_rect(BAIA,Rect2(-180,-130,1320,698),false,Color(0.92,0.87,1.0))

func silhuetas() -> void:
    # Torres no outro lado da água. A faixa de luz na orla tem reflexos curtos.
    for k in range(-1,5):
        var x := k*448
        var altura := 119 if k%2==0 else 98
        predios.draw_texture_rect_region(TORRES,Rect2(x,135-altura,448,altura),Rect2(0,0,896,236),Color("6b647ec9"))
        predios.draw_line(Vector2(x,135),Vector2(x+448,135),CARVAO,3)
        for i in 28:
            var u := x+i*16
            var cor := Color("d15385") if posmod(i+k,5)<3 else Color("5499ac")
            predios.draw_rect(Rect2(u,134,4,1),cor)
            for j in 13:
                predios.draw_rect(Rect2(u+posmod(i*11+j*7,13)-5,138+3*j,3+j%4,1),Color(cor,0.42-j*0.029))

func cabo(a: Vector2, b: Vector2, flecha: float) -> void:
    var pontos := PackedVector2Array()
    for i in 17:
        var u := i/16.0
        pontos.append((a.lerp(b,u)+Vector2.DOWN*4*u*(1.0-u)*flecha).round())
    rua.draw_polyline(pontos,CARVAO,1.2)

func calcada() -> void:
    # Vãos entre postes preservam a vista da baía e a leitura das plataformas.
    for i in range(-2,17):
        var x := i*168+46
        var y := 135
        var tom := MENTA if posmod(i,3)==0 else OURO
        rua.draw_texture_rect_region(FERRO,Rect2(x-3,y-115,7,115),Rect2(489,90,45,805),Color("8f869d"))
        rua.draw_rect(Rect2(x-12,y-111,25,3),CARVAO)
        rua.draw_rect(Rect2(x-8,y-110,8,1),ACO)
        for j in [-9,0,9]: rua.draw_rect(Rect2(x+j,y-115,2,5),ACO)
        cabo(Vector2(x-9,y-112),Vector2(x+159,y-112),14+posmod(i*17,9))
        cabo(Vector2(x+6,y-110),Vector2(x+174,y-110),24)
        rua.draw_polyline(PackedVector2Array([Vector2(x,y-65),Vector2(x+14,y-78),Vector2(x+26,y-78)]),CARVAO,3)
        rua.draw_rect(Rect2(x+15,y-78,19,4),CARVAO)
        rua.draw_rect(Rect2(x+18,y-74,13,2),tom)
        rua.draw_texture_rect(brilho,Rect2(x-14,y-109,78,78),false,Color(tom,0.55))
        rua.draw_rect(Rect2(x+19,y-74,11,1),Color("fff4cf"))
        # A grade não cruza o vão das chapas, mesmo nos extremos da paralaxe.
        # Os três postes do canal se apoiam em estacas isoladas.
        if i in [3,4,5]:
            rua.draw_texture_rect_region(FERRO,Rect2(x-6,y-12,13,33),Rect2(488,212,77,198),Color("47384d"))
            for j in 6:
                rua.draw_rect(Rect2(x-7+j%3,y+21+3*j,11-j,1),Color(tom,0.28-j*0.045))
            continue
        for k in 7:
            var u := x+24*k
            rua.draw_rect(Rect2(u,y-25,3,25),CARVAO)
            rua.draw_rect(Rect2(u,y-25,1,22),ACO)
        for alto in [24,17,6]:
            rua.draw_rect(Rect2(x,y-alto,168,2),CARVAO)
            rua.draw_rect(Rect2(x,y-alto,168,1),Color("574356"))
        rua.draw_rect(Rect2(x,y-1,168,5),CARVAO)
        # Pequenas moitas nas junções entre os postes e o guarda-corpo.
        var raiz := x+24*posmod(i*5,6)
        for j in 17:
            var u := raiz+posmod(j*17,29)-14
            var h := 4+posmod(i*3+j*13,11)
            var lado := -1 if u<raiz else 1
            for k in h:
                var cor := Color("1b504d") if (k+j)%5==0 else Color("102633")
                rua.draw_rect(Rect2(u+lado*floorf(k*k*0.04),y-1-k,3,2),cor)
            rua.draw_rect(Rect2(u+lado*floorf(h*h*0.04),y-1-h,2,1),Color("498373"))

func construir_muros() -> void:
    # Atlas de chapa remendada e tijolo. Todas as peças são decorativas, 16 × 16.
    var img := Image.create(64,32,false,Image.FORMAT_RGBA8)
    img.fill(Color("100e1f"))
    for linha in 2:
        for col in 4:
            var x := col*MODULO
            var y := linha*MODULO
            for j in 4:
                for i in 2:
                    var u := x+8*i
                    var v := y+j*4
                    var cor := Color(["292134","38223a","231c2e","342132"][posmod(col*3+j+i,4)])
                    img.fill_rect(Rect2i(u,v,7,3),cor)
                    img.fill_rect(Rect2i(u,v,5,1),cor.lightened(0.08))
            if linha==0:
                img.fill_rect(Rect2i(x,y,16,3),Color("101220"))
                img.fill_rect(Rect2i(x,y,15,1),Color("975063"))
                img.fill_rect(Rect2i(x+4,y+2,4,1),Color("593f57"))
    var atlas := TileSetAtlasSource.new()
    atlas.texture = ImageTexture.create_from_image(img)
    atlas.texture_region_size = Vector2i(MODULO,MODULO)
    muros.tile_set = TileSet.new()
    muros.tile_set.tile_size = atlas.texture_region_size
    muros.tile_set.add_source(atlas,0)
    for y in 2:
        for x in 4: atlas.create_tile(Vector2i(x,y))
    muros.position.y = 138
    for faixa in [[-5,5,2],[12,5,2],[24,4,3],[67,5,2],[78,6,3],[92,4,2],[112,6,2],[135,7,3]]:
        for i in faixa[1]:
            for j in faixa[2]:
                muros.set_cell(Vector2i(faixa[0]+i,j-faixa[2]),0,Vector2i(posmod(i+j,4),mini(1,j)))
