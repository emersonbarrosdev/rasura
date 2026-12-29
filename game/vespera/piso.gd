extends TileMapLayer
## Um atlas de lajes de 32 px compartilhado entre todas as tentativas.
static var atlas: TileSet
const PEDRA := ["132032","1c2c3b","283b47","304751","446062","69867d"]
const MUSGO := ["153331","245438","407336","77a448","b2cf69"]

func _ready() -> void:
    if not atlas: atlas = criar_atlas()
    tile_set = atlas
    for x in range(-13, 13):
        set_cell(Vector2i(x,0), 0, Vector2i(posmod(x*3,8),0))
        for y in range(1,6):
            set_cell(Vector2i(x,y), 0, Vector2i(posmod(x+2,4),y))

func criar_atlas() -> TileSet:
    var aleatorio := RandomNumberGenerator.new()
    aleatorio.seed = 214
    var img := Image.create(256,192,false,Image.FORMAT_RGBA8)
    img.fill(Color("060e1b"))
    for j in 8:
        var x := j*32
        for y in [0,14,32,48]:
            var h := 13 if y==0 else 17 if y==14 else 15
            var brilho := 3 if y==0 else 1 if y==14 else 0
            img.fill_rect(Rect2i(x,y,31,h),Color(PEDRA[brilho]))
            img.fill_rect(Rect2i(x+1,y,29,1),Color(PEDRA[brilho+2]))
            for k in 54:
                var p := Vector2i(x+aleatorio.randi_range(0,26),y+aleatorio.randi_range(1,h-1))
                var cor := Color(PEDRA[clampi(brilho+aleatorio.randi_range(-1,1),0,5)])
                img.fill_rect(Rect2i(p,Vector2i(aleatorio.randi_range(1,5),1)),cor)
            for i in 7:
                img.set_pixel(x+11+i/2,y+4+i,Color("101728"))
        img.fill_rect(Rect2i(x,1,31,1),Color("abdebb"))
        img.fill_rect(Rect2i(x+1,4,29,2),Color("132c35"))
        img.fill_rect(Rect2i(x+2,5,27,1),Color("5b9283"))
        if j%4==0:
            for i in range(-7,8):
                var m := 7-absi(i)
                img.fill_rect(Rect2i(x+15-m,19+i,2*m+1,1),Color("66402f"))
                if m>0: img.fill_rect(Rect2i(x+16-m,19+i,2*m-1,1),Color("e89542"))
                if m>2: img.fill_rect(Rect2i(x+18-m,19+i,2*m-5,1),Color("172037"))
                if m>4: img.fill_rect(Rect2i(x+20-m,19+i,2*m-9,1),Color("6bead3"))
        for k in (9 if j%3==0 else 3):
            var col := x+aleatorio.randi_range(0,10)+j%3*9
            var fim := aleatorio.randi_range(10,20+j*3)
            for y in range(7,fim):
                var tom := clampi(aleatorio.randi_range(2,5)-(y-5)/6,0,4)
                img.fill_rect(Rect2i(col,y,aleatorio.randi_range(1,3),1),Color(MUSGO[tom]))
    # Arcadas sob o tabuleiro. O vão deixa transparecer a água da cisterna.
    for y in range(32,192):
        for x in 128:
            var v := Vector2(x-64, minf(0.0,y-90))
            var r := v.length()
            var angulo := v.angle()
            var tom := img.get_pixel(x,y)
            if r < 45:
                tom = Color("00061288")
            elif r < 49:
                tom = Color("091220")
            elif r < 61:
                var nivel := 2 if r < 58 else 3
                if fposmod(angulo*6,PI*.5) < 0.16 or (y>=90 and y%17==0):
                    nivel = 0
                elif r < 51: nivel = 1
                elif aleatorio.randf() < 0.07: nivel += 1
                tom = Color(PEDRA[nivel])
            elif r < 63:
                tom = Color("080d19")
            if y <= 35: tom = Color("081320")
            img.set_pixel(x,y,tom.darkened(clampf((y-24)*0.0065,0.0,0.82)))
    for i in 21:
        var p := aleatorio.randi_range(3,124)
        var n := aleatorio.randi_range(41,85)
        for y in range(32,n):
            var x := p+roundi(sin(y*0.29+i))
            img.set_pixel(x,y,Color("132b2e"))
            if aleatorio.randf() < 0.3:
                img.fill_rect(Rect2i(x-1,y,3,2),Color(MUSGO[aleatorio.randi_range(0,2)]).darkened(0.35))
    var fonte := TileSetAtlasSource.new()
    fonte.texture = ImageTexture.create_from_image(img)
    fonte.texture_region_size = Vector2i(32,32)
    var resultado := TileSet.new()
    resultado.tile_size = Vector2i(32,32)
    resultado.add_source(fonte,0)
    for x in 8:
        for y in (6 if x<4 else 1): fonte.create_tile(Vector2i(x,y))
    return resultado
