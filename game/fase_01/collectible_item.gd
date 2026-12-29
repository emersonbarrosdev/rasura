class_name CollectibleItem
extends Area2D
## No percurso, a fase fornece o delta para respeitar pausa, roda e impacto.
enum ItemType { SKATE_REPAIR, HEALTH_PICKUP, EXCLUSIVE_LOOT }
signal recolhida(jogador: CharacterBody2D, pontos: int)
@export var item_type := ItemType.SKATE_REPAIR
@export_range(1,100) var amount := 25
@export var loot_id := "fita_demo_01"
@export_range(0.0,10.0) var bob_height := 4.0
@export_range(0.0,90.0) var intervalo := 0.0
@export var manual := false
@onready var sprite: Sprite2D = $Sprite2D
var espera := 0.0
var flutuar: Tween
var queda: Tween
var consumido := false
var pulso := 0.0
static var texturas := {}

func _ready() -> void:
    set_physics_process(not manual)
    if item_type==ItemType.SKATE_REPAIR: add_to_group(&"reparos")
    var chave := Vector2i(item_type,int(pequena()))
    if not texturas.has(chave): texturas[chave] = _icone()
    sprite.texture = texturas[chave]
    flutuar = create_tween().set_loops().set_trans(Tween.TRANS_SINE)
    flutuar.pause()
    flutuar.tween_property(sprite,"position:y",-bob_height,0.7).from(bob_height)
    flutuar.tween_property(sprite,"position:y",bob_height,0.7)
    esconder()

func _physics_process(delta: float) -> void:
    var h := get_tree().get_first_node_in_group(&"player") as CharacterBody2D
    if h: atualizar(h,delta)

func esconder() -> void:
    sprite.hide()
    $Efeitos/Luz.hide()

func reiniciar() -> void:
    consumido = false
    espera = 0
    esconder()

func cair(origem: Vector2) -> void:
    # A queda acompanha o sensor do curativo. A oscilação posterior move só o desenho.
    var solo := global_position
    global_position = origem
    queda = create_tween()
    queda.pause()
    queda.tween_property(self,"global_position",origem+Vector2.UP*11,0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    queda.tween_property(self,"global_position",solo,0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

func pequena() -> bool:
    return item_type==ItemType.HEALTH_PICKUP and amount==1

func disponivel(h: CharacterBody2D) -> bool:
    match item_type:
        ItemType.SKATE_REPAIR:
            var skate := h.get_node_or_null("SkateboardSystem")
            return skate!=null and (skate.current_durability<skate.max_durability or h.ferramenta_gasta())
        ItemType.HEALTH_PICKUP:
            return h.has_method("heal") and (pequena() or h.vida<h.max_hp or h.meia)
        ItemType.EXCLUSIVE_LOOT:
            return h.has_method("collect_exclusive_loot") and not h.raros.tem(loot_id)
    return false

func atualizar(h: CharacterBody2D, dt: float) -> void:
    espera = maxf(0, espera-dt)
    if consumido or espera>0: return
    if queda and not queda.custom_step(dt): queda=null
    var distancia := global_position.distance_to(h.global_position)
    var rara := item_type == ItemType.EXCLUSIVE_LOOT
    if distancia>(60 if rara else 530) or not h.is_in_group(&"player") or not disponivel(h):
        if sprite.visible: esconder()
        return
    sprite.show()
    $Efeitos/Luz.show()
    flutuar.custom_step(dt)
    if rara:
        pulso -= dt
        if pulso<=0:
            pulso = 0.68
            $Efeitos.emitir()
    if queda or distancia>56 or h.fim>0 or not overlaps_body(h): return
    # O servidor pode ainda notificar a posição anterior após um teleporte.
    if not $CollisionShape2D.shape.get_rect().intersects(Rect2(to_local(h.corpo().position),h.corpo().size)): return
    var aceito := false
    match item_type:
        ItemType.SKATE_REPAIR:
            var skate := h.get_node("SkateboardSystem")
            var antes: int = skate.current_durability
            aceito = h.reparar_ferramentas(amount)
            if aceito:
                var recuperado: int = skate.current_durability-antes
                h.arsenal.anunciar("SKATE   /   +%d%%"%roundi(100.0*recuperado/skate.max_durability) if recuperado>0 else "FERRAMENTAS REPARADAS")
        ItemType.HEALTH_PICKUP:
            aceito = h.heal(amount)
            if aceito: h.arsenal.anunciar("CURATIVO   /   +1" if pequena() else "ENERGÉTICO")
        ItemType.EXCLUSIVE_LOOT:
            aceito = h.collect_exclusive_loot(loot_id)
    if not aceito: return
    consumido = intervalo<=0 or rara
    espera = intervalo
    esconder()
    $Efeitos.emitir()
    var audio = get_node_or_null("/root/AudioManager")
    if audio: audio.play_sfx("pickup")
    else: h.efeito.emit("sinal")
    recolhida.emit(h,amount)
    if consumido and not manual:
        set_physics_process(false)
        get_tree().create_timer(0.42).timeout.connect(queue_free)

func _icone() -> Texture2D:
    # Porca com chave vazada, lata com faixa diagonal e fita de duas bobinas.
    var desenhos := [
        [".....xxxxxx.....","...xxwwwwwwxx...","..xwaaaaaaaawx..",".xwaassswwsaawx.",
        ".xaassswwsswsax.","xwasssswwwwwsawx","xwassswwwwwwsawx","xwasswwwsssssawx",
        "xwasswwssssssawx","xwaswwsssssssawx","xwawwwsssssssawx",".xawwwsssssaaax.",
        ".xaawaaaaarrrrx.","..xarrrrrrrrax..","...xxaaaaaaxx...",".....xxxxxx....."],
        ["....xxxxxxxx....","...xwwwwwwwwx...","....xsswwssx....","...xrgmmmmgrx...",
        "...xmgmmmwggx...","...xmgmmwwggx...","...xmgmwwgggx...","...xmgwwwwwgx...",
        "...xmgggwwggx...","...xmggwwgggx...","...xmgwwggggx...","...xmgwggggrx...",
        "...xggggggrrx...","....xssssssx....","...xwmmmmmmwx...","....xxxxxxxx...."],
        ["................","................",".xxxxxxxxxxxxxx.","xwwwwwwwwwwwwwwx",
        "xwaaaaaaaaaaaarx","xwrrrrrrrrrrrrrx","xrsxxxxxxxxxxsrx","xrxwwxssssxwwxrx",
        "xrxwwxssssxwwxrx","xrsxxxxxxxxxxsrx","xrrrrrrrrrrrrrrx","xrrsaaaaaaaaasrx",
        "xssaxassssaxassx",".xxxxxxxxxxxxxx.","................","................"]]
    if pequena():
        # Estojo de curativo com fecho e cruz, menor que a lata da rota principal.
        desenhos[item_type] = [
            "................","................","................","......xxxx......",
            ".....xwsswx.....","...xxxxxxxxxx...","..xwmmmmmmmmgx..","..xmgggwwggggx..",
            "..xmgggwwggggx..","..xmgwwwwwwggx..","..xsgwwwwwwggx..","..xsgggwwgggsx..",
            "..xssggwwggssx..","...xxxxxxxxxx...","................","................"]
    var cores := {"x":Color("130e20"),"w":Color("fff4db"),"s":Color("57213c"),"a":Color("ff9945"),
        "r":Color("fa315f"),"m":Color("76ffda"),"g":Color("168b79")}
    var img := Image.create(16,16,false,Image.FORMAT_RGBA8)
    for y in 16:
        for x in 16: img.set_pixel(x,y,cores.get(desenhos[item_type][y][x],Color.TRANSPARENT))
    return ImageTexture.create_from_image(img)
