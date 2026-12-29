extends SceneTree
## Recorta os três atlas desenhados por rasura.mjs e as folhas avulsas.
## Os cartões e arquivos de docs/ nunca são enumerados nem lidos.
const SOURCE := "res://art/sprites/player/player_sheets.tres"
const OUTPUT := "res://assets/rasura/"
const EXTRA := "res://tools/folhas/"
const CELL := Vector2i(192,104)
const FEET := Vector2i(96,100)
const FACE := Vector2i(56,56)
const COLUMNS := 8
const ACTIONS := ["idle","walk","run","jump","fall","land","crouch_walk","combo_1","combo_2",
    "kick","skate_mount","skate_ride","skate_dismount","bat","yoyo","powerup","swim","hurt","death"]
const ALIASES := {"combo_1":"punch","bat":"special_bat","yoyo":"special_yoyo","powerup":"powerup_burst"}
const PORTRAITS := ["portrait_idle","portrait_talk"]
const COUNTS := {"crouch_walk":24, "combo_2":5, "hurt":3, "portrait_idle":1, "portrait_talk":4}
const FPS := {"crouch_walk":60.0, "combo_2":20.0, "hurt":10.0, "portrait_idle":1.0, "portrait_talk":9.0}
const WEIGHTS := {"combo_1":[1.15,0.8,1.4,0.65,1.0], "combo_2":[1.0,0.85,1.45,0.8,0.9]}
var source: SpriteFrames
var images := {}

func _initialize() -> void:
    source = load(SOURCE)
    if not source:
        quit(1)
        return
    var pack := "--pack" in OS.get_cmdline_user_args()
    if pack:
        var ok := _pack(ACTIONS, "player_frames") and _pack(PORTRAITS, "portrait_frames")
        quit(0 if ok else 1)
        return
    for folder in ["sheets","portraits","masks"]:
        if DirAccess.make_dir_recursive_absolute(OUTPUT+folder) != OK:
            push_error("Falha ao criar " + folder)
            quit(1)
            return
    for action in ACTIONS + PORTRAITS:
        if not _slice(action):
            push_error("Recorte incompleto em " + action)
            quit(1)
            return
    print("19 ações e 2 retratos recortados. Importe e execute --pack.")
    quit()

func _file(action: String) -> String:
    return OUTPUT + ("portraits/" if action in PORTRAITS else "sheets/") + action + ".png"

func _count(action: String) -> int:
    if COUNTS.has(action):
        return COUNTS[action]
    return source.get_frame_count(ALIASES.get(action, action))

func _region(i: int, size: Vector2i) -> Rect2i:
    return Rect2i(Vector2i(i % COLUMNS, i / COLUMNS) * size, size)

func _image(path: String) -> Image:
    if not images.has(path):
        var img := Image.new()
        if img.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) != OK:
            push_error("PNG inválido em "+path)
            return null
        if img and not img.is_empty():
            img.convert(Image.FORMAT_RGBA8)
        images[path] = img
    return images[path]

# Fundo sólido por conexão à borda. Preserva a mesma cor dentro do contorno.
static func clear_background(img: Image, tolerance := 0.035) -> void:
    if img.get_format() != Image.FORMAT_RGBA8:
        img.convert(Image.FORMAT_RGBA8)
    var key := img.get_pixel(0,0)
    if key.a < 0.98:
        return
    if not _same(img.get_pixel(img.get_width()-1,0),key,tolerance):
        return
    for x in img.get_width():
        for y in [0,img.get_height()-1]:
            _clear_edge(img,Vector2i(x,y),key,tolerance)
    for y in img.get_height():
        for x in [0,img.get_width()-1]:
            _clear_edge(img,Vector2i(x,y),key,tolerance)

static func _same(c: Color, key: Color, tol: float) -> bool:
    return c.a > 0 and maxf(absf(c.r-key.r),maxf(absf(c.g-key.g),absf(c.b-key.b))) <= tol

static func _clear_edge(img: Image, start: Vector2i, key: Color, tolerance: float) -> void:
    if not _same(img.get_pixelv(start),key,tolerance):
        return
    img.set_pixelv(start,Color.TRANSPARENT)
    var bounds := Rect2i(Vector2i.ZERO,img.get_size())
    var todo: Array[Vector2i] = [start]
    while not todo.is_empty():
        var at: Vector2i = todo.pop_back()
        for dir in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
            var p: Vector2i = at + dir
            if bounds.has_point(p) and _same(img.get_pixelv(p),key,tolerance):
                img.set_pixelv(p,Color.TRANSPARENT)
                todo.push_back(p)

static func _water(pixel: Color) -> bool:
    return pixel.a > 0.0 and pixel.b > 0.45 and pixel.b-pixel.r > 0.18 and pixel.g > pixel.r+0.08

# Só uma faixa extensa de borda a borda pode ser água. Em material achatado,
# prefira o recorte do torso a tentar recuperar a parte submersa do desenho.
static func clear_swim_band(img: Image) -> void:
    var w := img.get_width()
    for y in img.get_height():
        if not _water(img.get_pixel(0,y)) or not _water(img.get_pixel(w-1,y)):
            continue
        var n := 0
        for x in w:
            if _water(img.get_pixel(x,y)):
                n += 1
        if n * 2 >= w:
            img.fill_rect(Rect2i(0,y,w,img.get_height()-y),Color.TRANSPARENT)
            return

func _source_frame(action: String, i: int) -> Dictionary:
    if action in PORTRAITS:
        var faces := _image(EXTRA+"portrait.png")
        if not faces or faces.get_size() != Vector2i(224,56):
            return {}
        return {"image":faces.get_region(_region(i,FACE))}
    if action in ["crouch_walk","combo_2","hurt"]:
        var cells := _image(EXTRA+action+".png")
        var tones := _image(EXTRA+action+"_mask.png")
        var expected := Vector2i(mini(COLUMNS,_count(action))*CELL.x, ceili(float(_count(action))/COLUMNS)*CELL.y)
        if not cells or not tones or cells.get_size() != expected or tones.get_size() != expected:
            return {}
        return {"image":cells.get_region(_region(i,CELL)),
            "mask":tones.get_region(_region(i,CELL)), "feet_anchor":FEET}
    var clip: String = ALIASES.get(action,action)
    var texture := source.get_frame_texture(clip,i) as AtlasTexture
    var path := texture.atlas.resource_path
    var region := Rect2i(texture.region)
    var pixels := _image(path).get_region(region)
    var mask := _image("res://art/masks/"+path.get_file()).get_region(region)
    # Os atlas originais já anotam o pivô. Calcular pela caixa de alfa em
    # saltos, golpes ou skate anularia o voo e centralizaria a arma.
    return {"image":pixels, "mask":mask, "feet_anchor":FEET}

func _slice(action: String) -> bool:
    var num := _count(action)
    var portrait := action in PORTRAITS
    var size := FACE if portrait else CELL
    var atlas := Image.create(size.x*mini(num,COLUMNS),size.y*ceili(float(num)/COLUMNS),false,Image.FORMAT_RGBA8)
    var mask := Image.create(atlas.get_width(),atlas.get_height(),false,Image.FORMAT_RGBA8)
    for i in num:
        var frame := _source_frame(action,i)
        if frame.is_empty():
            return false
        var img: Image = frame.image
        clear_background(img)
        if action == "swim":
            clear_swim_band(img)
        var dest := _region(i,size)
        if portrait:
            atlas.blit_rect(img, Rect2i(Vector2i.ZERO,size),dest.position)
            continue
        var shift: Vector2i = FEET - frame.feet_anchor
        var rect := img.get_used_rect()
        if not rect.has_area() or not Rect2i(Vector2i.ZERO,CELL).encloses(Rect2i(rect.position+shift,rect.size)):
            push_error("Célula cortada em %s[%d]" % [action,i])
            return false
        atlas.blit_rect(img,rect,dest.position+rect.position+shift)
        mask.blit_rect(frame.mask,rect,dest.position+rect.position+shift)
    if not portrait and mask.save_png(OUTPUT+"masks/"+action+".png") != OK:
        return false
    return atlas.save_png(_file(action)) == OK

# Fase 2, depois de --import. As texturas externas seguem exportáveis no PCK.
func _pack(actions: Array, filename: String) -> bool:
    var portrait := filename == "portrait_frames"
    var bank := SpriteFrames.new() if portrait else source.duplicate() as SpriteFrames
    if portrait:
        bank.remove_animation(&"default")
    else:
        bank.set_meta(&"feet_anchor",FEET)
    var size := FACE if portrait else CELL
    for action: String in actions:
        var sheet := load(_file(action)) as Texture2D
        var num := _count(action)
        if not sheet or sheet.get_size() != Vector2(size.x*mini(num,COLUMNS),size.y*ceili(float(num)/COLUMNS)):
            push_error("Importação ausente ou desatualizada em "+action)
            return false
        var original: String = ALIASES.get(action,action)
        var fps: float = FPS[action] if FPS.has(action) else source.get_animation_speed(original)
        var repeat := action in ["crouch_walk","portrait_talk"] if COUNTS.has(action) else source.get_animation_loop(original)
        if bank.has_animation(action):
            bank.remove_animation(action)
        bank.add_animation(action)
        bank.set_animation_loop(action,repeat)
        bank.set_animation_speed(action,fps)
        var tones: Texture2D
        if not portrait:
            tones = load(OUTPUT+"masks/"+action+".png")
            if not tones or tones.get_size()!=sheet.get_size():
                return false
        for i in num:
            var cell := AtlasTexture.new()
            cell.atlas = sheet
            cell.region = _region(i,size)
            cell.filter_clip = true
            if not portrait:
                cell.set_meta(&"jacket_mask",tones)
            var weight := 1.0
            if WEIGHTS.has(action):
                weight = WEIGHTS[action][i]
            elif not COUNTS.has(action):
                weight = source.get_frame_duration(original,i)
            bank.add_frame(action,cell,weight)
        print("%s %d x %.6f FPS" % [action,num,fps])
    if not portrait:
        # Mesma guarda e perfil no início da marcha baixa e sob um teto.
        bank.remove_animation(&"crouch")
        bank.add_animation(&"crouch")
        bank.add_frame(&"crouch",bank.get_frame_texture(&"crouch_walk",0))
        # Os sinais já usados pelos efeitos aceitam os nomes antigos.
        for action in ALIASES:
            var original: StringName = ALIASES[action]
            bank.clear(original)
            for i in bank.get_frame_count(action):
                bank.add_frame(original,bank.get_frame_texture(action,i),bank.get_frame_duration(action,i))
    return ResourceSaver.save(bank,OUTPUT+filename+".tres") == OK
