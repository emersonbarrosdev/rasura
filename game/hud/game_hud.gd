class_name GameHUD
extends CanvasLayer
## Camada fixa da janela. O mundo e a câmera ficam no SubViewport do Distrito.
const I := preload("res://game/simbolos_87.gd")
const R := preload("res://game/rua.gd")
const ICONS := [R.IOIO,R.TACO,R.SKATE]
const SHORT := ["IO-IÔ","TACO","SKATE"]
const TAPE := "fita_cisterna_01"
const LIFT := 5.0
const CYAN := Color("36e3e6")
const LOW := Color("ff6538")
const BROKEN := Color("88838d")
@export_group("Controles móveis")
@export var force_show_touch_controls := false:
    set(value):
        force_show_touch_controls = value
        if is_node_ready():
            if jogo: jogo.hud.toque = mobile()
            layout()
@export_group("Equipamento do skatista")
@export var weapon_icons: Array[Texture2D] = [preload("res://art/icons/yoyo.png"), preload("res://art/icons/bat.png"), preload("res://art/icons/skate.png")]

@onready var upgrade_ui := $UpgradeSelectionUI
@onready var top: VBoxContainer = $TopLeftStatus
@onready var health_bar: ProgressBar = $TopLeftStatus/HealthBar
@onready var skate_bar: ProgressBar = $TopLeftStatus/SkateBar
@onready var weapon_icon: TextureRect = $TopLeftStatus/WeaponAndLootRow/WeaponIcon
@onready var weapon_label: Label = $TopLeftStatus/WeaponAndLootRow/WeaponLabel
@onready var loot_counter: Label = $TopLeftStatus/WeaponAndLootRow/LootCounter
@onready var boss_bar: BossHealthBar = $BossHealthBar
@onready var weapon_wheel := $WeaponWheel
@onready var touch_controls: Control = $TouchControls
@onready var stick: RasuraJoystick = $TouchControls/VirtualStickArea
@onready var actions: Control = $TouchControls/ActionButtons
var exclusive_loot_count := 0
var jogo
var player
var _energy := -1
var _area := Rect2()
var _buttons := {}
var _icons := {}
var _splat: Control
var _splat_tween: Tween
var _gag_rng := RandomNumberGenerator.new()

func mobile() -> bool:
    return force_show_touch_controls or OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios") or OS.get_cmdline_user_args().has("--toque")

func _ready() -> void:
    I.preparar()
    for i in ICONS.size():
        if i >= weapon_icons.size(): weapon_icons.append(null)
        if not weapon_icons[i]:
            var icon := AtlasTexture.new()
            icon.atlas = I.atlas
            icon.region = I.celulas[I.ARMAS[ICONS[i]]]
            weapon_icons[i] = icon
    top.draw.connect(_plate)
    health_bar.draw.connect(_segments)
    boss_bar.hide()
    stick.direction_changed.connect(_aim)
    for button: TouchScreenButton in actions.get_children():
        var id := String(button.action)
        match id:
            "ride": id = "prancha"
            "punch": id = "punho"
            "kick": id = "tenis"
            "special": id = "estrela"
        _skin(button,id)
    _equipment(R.SKATE)
    update_skate_durability(100,100)
    layout()

func instalar(scene: Node) -> void:
    jogo = scene
    player = jogo.heroi
    weapon_wheel.conectar(jogo)
    player.idle_controller.screen_booger_splat.connect(spawn_screen_booger)
    player.health_changed.connect(update_player_health)
    player.loot_collected.connect(_on_loot_collected)
    player.equipment_changed.connect(_equipment)
    player.skate.durability_changed.connect(update_skate_durability)
    update_player_health(player.vida,player.max_hp)
    update_skate_durability(player.skate.current_durability,player.skate.max_durability)
    _equipment(player.rua.equipamento)
    sync_loot()
    layout()

# Um detalhe na lente, em pixels da interface, independente da câmera e do zoom.
func spawn_screen_booger() -> void:
    if is_instance_valid(_splat):
        _splat_tween.kill()
        _splat.queue_free()
    var area: Rect2 = jogo.janela.seguro if jogo else get_viewport().get_visible_rect()
    var gota := Control.new()
    gota.name = "ScreenBooger"
    gota.mouse_filter = Control.MOUSE_FILTER_IGNORE
    gota.size = Vector2(6,6)
    gota.position = (area.position+area.size*Vector2(
        _gag_rng.randf_range(0.35,0.65),_gag_rng.randf_range(0.30,0.55))).round()
    _splat = gota
    add_child(gota)
    # Bordas recortadas e brilho de um pixel. O miolo acompanha a gota ao escorrer.
    for parte in [[1,1,4,4,"567325"],[0,2,6,2,"749731"],[2,0,2,6,"a6d940"],
                  [1,1,3,3,"a6d940"],[2,1,1,1,"efffa6"],[-2,-1,1,1,"c8f265"],[7,2,1,1,"92b536"]]:
        var pixel := ColorRect.new()
        pixel.mouse_filter = Control.MOUSE_FILTER_IGNORE
        pixel.color = Color(parte[4])
        gota.add_child(pixel)
        pixel.anchor_top = parte[1]/6.0
        pixel.anchor_bottom = (parte[1]+parte[3])/6.0
        pixel.offset_left = parte[0]
        pixel.offset_right = parte[0]+parte[2]
        pixel.offset_top = 0
        pixel.offset_bottom = 0
    gota.modulate.a = 0.85
    _splat_tween = gota.create_tween().set_parallel(true)
    _splat_tween.tween_property(gota,"position:y",gota.position.y+8.0,3.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    _splat_tween.tween_property(gota,"size:y",10.0,3.5)
    _splat_tween.tween_property(gota,"modulate:a",0.0,1.0).set_delay(2.5)
    _splat_tween.chain().tween_callback(gota.queue_free)

func update_player_health(current_hp: int, max_hp: int) -> void:
    health_bar.max_value = max_hp
    health_bar.value = current_hp-(0.5 if player and player.meia and current_hp>0 else 0.0)

func update_skate_durability(current: int, maximum: int) -> void:
    skate_bar.max_value = maximum
    skate_bar.value = current
    skate_bar.modulate = BROKEN if current==0 else LOW if current*4<=maximum else CYAN
    # Mesmo vazia, a trilha cinza comunica a quebra.
    var back := StyleBoxFlat.new()
    back.bg_color = Color("bababa") if current==0 else Color("493d49")
    skate_bar.add_theme_stylebox_override("background",back)

func _equipment(id: int) -> void:
    # A roda pode enfileirar uma troca durante um golpe. Só a confirmação do
    # equipamento altera o HUD, inclusive na troca pelo atalho Q.
    var index := ICONS.find(id)
    if index < 0: return
    weapon_label.text = SHORT[index]
    weapon_icon.texture = weapon_icons[index]

func _on_loot_collected(loot_id: String) -> void:
    if loot_id == TAPE: sync_loot()

func sync_loot() -> void:
    exclusive_loot_count = int(player.raros.tem(TAPE))
    loot_counter.text = "FITAS %d/1" % exclusive_loot_count
    loot_counter.modulate = Color.WHITE if exclusive_loot_count==1 else Color("f7d6c9")

func layout() -> void:
    var area: Rect2 = jogo.janela.seguro if jogo else Rect2(0,0,384,216)
    var touch: bool = jogo.hud.toque if jogo else mobile()
    var free: bool = not jogo or jogo.modo=="jogo"
    if _area != area:
        _area = area
        top.position = area.position+Vector2(10,9)
        var factor := area.size/Vector2(360,216)
        stick.position = area.position+Vector2(40.5,187)*factor-stick.size*0.5
        # A última faixa de 12 px pertence à barra do chefe.
        actions.position = area.position+Vector2(172,136)*factor-Vector2(0,LIFT)
        actions.scale = factor
        weapon_wheel.tela.posicionar(area,touch)
    if is_instance_valid(_splat) and _splat.visible != free:
        _splat.visible = free
        if free: _splat_tween.play()
        else: _splat_tween.pause()
    top.visible = free
    if touch_controls.visible and not (touch and free): release_touch()
    touch_controls.visible = touch and free
    if touch and free:
        # Com o piso a 80% da tela, o Herói passa atrás do analógico na partida.
        # Só a opacidade muda. O centro e o raio de entrada continuam os mesmos.
        if jogo and player:
            var feet: Vector2 = jogo.janela.projetar(player.global_position)
            var distance := feet.distance_to(stick.get_global_rect().get_center())
            stick.modulate.a = lerpf(0.28,1.0,smoothstep(24.0,50.0,distance))
        for button: TouchScreenButton in actions.get_children():
            if button.action!=&"weapon_wheel": button.visible = not weapon_wheel.aberto
            else: button.modulate.a = 1.0 if weapon_wheel.aberto else 0.60
    if player and player.energia != _energy:
        _energy = player.energia
        top.queue_redraw()

# Os três atalhos contextuais compartilham a altura da fileira superior.
func button_coords(point: Vector2) -> Vector2:
    return jogo.hud.para_base(point+Vector2(0,LIFT))

func _aim(axis: Vector2) -> void:
    if player: player.mira_toque = axis

func release_touch() -> void:
    stick.reset_stick()
    for action in _buttons.values():
        Input.action_release(action)
    _buttons.clear()
    if jogo: jogo.heroi.dedos_em_uso.clear()

func handle_touch(event: InputEvent, ui) -> bool:
    if not ui.toque or not (event is InputEventScreenTouch or event is InputEventScreenDrag): return false
    layout()
    if not touch_controls.visible: return false
    var idx: int = event.index
    var down: bool = event is InputEventScreenTouch and event.pressed and not event.canceled
    if (not weapon_wheel.aberto or idx==stick.touch_index) and stick.handle_touch(event):
        if down: ui.dedos[idx] = "neutro"
        elif event is InputEventScreenTouch: ui.dedos.erase(idx)
        return true
    if _buttons.has(idx):
        if event is InputEventScreenTouch and not down:
            _buttons.erase(idx)
            ui.dedos.erase(idx)
        return true
    # TouchScreenButton publica a ação nativa. Este registro impede que a
    # antiga grade dispare a mesma ação uma segunda vez.
    if down and not weapon_wheel.aberto:
        for button: TouchScreenButton in actions.get_children():
            if button.action=="weapon_wheel": continue
            var local: Vector2 = button.get_global_transform_with_canvas().affine_inverse()*event.position
            if local.distance_to(Vector2(16,16)) <= button.shape.radius:
                _buttons[idx] = button.action
                ui.dedos[idx] = "neutro"
                return true
    return false

func _plate() -> void:
    var w := top.size.x
    top.draw_rect(Rect2(-5,-2,w+10,23),Color("0f0a14ed"))
    top.draw_rect(Rect2(-3,-4,w+6,27),Color("140c16fa"))
    top.draw_rect(Rect2(-3,-4,w+6,1),Color("79384c"))
    top.draw_rect(Rect2(-3,-4,17,1),I.ROSA)
    top.draw_rect(Rect2(-5,-1,1,13),I.ROSA)
    for i in 3:
        top.draw_rect(Rect2(w-25+i*9,5,7,2),I.LUME if i<_energy else I.VINHO)
    if _energy==3: top.draw_rect(Rect2(w-25,5,25,1),I.OSSO)

func _segments() -> void:
    for n in range(1,int(health_bar.max_value)):
        var x := roundf(n*health_bar.size.x/health_bar.max_value)
        health_bar.draw_rect(Rect2(x-1,0,1,4),I.CARVAO)

# Texturas de 32 px com moldura escalonada e transparência fora da placa.
# As armas usam os mesmos desenhos de 14 px do álbum e da roda.
func _skin(button: TouchScreenButton, id: String) -> void:
    for held in [false,true]:
        var key := id+str(held)
        if not _icons.has(key): _icons[key] = _button_texture(id,held)
        if held: button.texture_pressed = _icons[key]
        else: button.texture_normal = _icons[key]

func _button_texture(id: String, held: bool) -> Texture2D:
    var img := Image.create(32,32,false,Image.FORMAT_RGBA8)
    var large := id=="jump" or I.ARMAS.values().has(id)
    var radius := 14 if large else 12
    var accent := I.ROSA if large else I.LUME if id=="weapon_wheel" else I.ACO
    for x in 32:
        for y in 32:
            var p := Vector2(x-15.5,y-15.5)
            var edge := maxf(maxf(absf(p.x),absf(p.y)),absf(p.x)+absf(p.y)-radius+5)
            if edge>radius: continue
            var c := I.VINHO if held else Color("140e19ce")
            if edge>radius-1: c = I.OSSO if held else accent
            if id=="jump":
                if absf(p.x)<7.0 and absf(p.y+5-absf(p.x))<2.0: c = I.OSSO
                if absf(p.x)<5.0 and p.y>5 and p.y<7: c = accent
            elif id=="dash":
                if absf(p.y)<6 and (absf(p.x+absf(p.y)-6)<1.7 or absf(p.x+absf(p.y)+1)<1.7): c = I.OSSO
            elif id=="cycle":
                var q := p if p.y<0 else -p
                if (absf(q.y+3)<1.1 and absf(q.x)<7) or (q.x>1 and absf(q.x-q.y-10)<1.3 and q.y> -7):
                    c = I.OSSO
            elif id=="weapon_wheel":
                if absf(p.length()-6.5)<1.6 and fposmod(p.angle()+PI*0.5,TAU/3)>0.42:
                    c = I.ROSA if p.y<0 else I.OSSO
                if p.length()<2.0: c = I.LUME
            elif x>=9 and x<23 and y>=9 and y<23 and I.GRADE.has(id):
                var color: Color = I.PALETA[I.GRADE[id][y-9][x-9]]
                if color.a>0: c = color
            img.set_pixel(x,y,c)
    return ImageTexture.create_from_image(img)
