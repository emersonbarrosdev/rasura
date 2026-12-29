extends TileMapLayer
## Cada faixa começa exatamente na cota do piso. O último tile pode ser parcial.
const LADO := 16
static var atlas: TileSet

func montar(de: int, ate: int, y: int) -> void:
    position = Vector2(de, y)
    z_index = -2
    # Todos os tiles de uma faixa no mesmo quadrante evitam juntas na colisão.
    physics_quadrant_size = 32
    if not atlas: atlas = construir()
    tile_set = atlas
    for x in range(0, ate-de, LADO):
        var largura := mini(LADO, ate-de-x)
        set_cell(Vector2i(x / LADO, 0), 0, Vector2i(largura-1, (x / LADO) % 3))

func construir() -> TileSet:
    var tiles := TileSet.new()
    tiles.tile_size = Vector2i(LADO, LADO)
    tiles.add_physics_layer()
    var fonte := TileSetAtlasSource.new()
    fonte.texture_region_size = tiles.tile_size
    # Chapa vazada sobre o ferro da cidade. Preserva os faróis e a linha de contato.
    var img := Image.create(256, 48, false, Image.FORMAT_RGBA8)
    for i in LADO:
        for j in 3:
            var x := i * LADO
            var y := j * LADO
            img.fill_rect(Rect2i(x, y+3, i+1, 6), Color("1e132895"))
            img.fill_rect(Rect2i(x, y+4, i+1, 1), Color("9f546897"))
            for k in range(2, i, 5):
                img.set_pixel(x+k, y+6, Color("d37869") if j == 0 else Color("74405c"))
                img.set_pixel(x+k-1, y+7, Color("32192e"))
            if i >= 8:
                img.fill_rect(Rect2i(x+3, y+4, 4, 1), Color("ff997b") if j == 1 else Color("d95263"))
    fonte.texture = ImageTexture.create_from_image(img)
    tiles.add_source(fonte, 0)
    for i in LADO:
        for j in 3:
            var id := Vector2i(i,j)
            fonte.create_tile(id)
            var tile := fonte.get_tile_data(id, 0)
            tile.add_collision_polygon(0)
            var direita := i+1-8
            tile.set_collision_polygon_points(0, 0, PackedVector2Array([
                Vector2(-8,-8), Vector2(direita,-8), Vector2(direita,8), Vector2(-8,8)]))
    return tiles
