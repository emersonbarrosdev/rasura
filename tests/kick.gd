extends "res://tests/single_screen.gd"
## A Fase 01 real, nos dois sentidos. Não há relógio alternativo para o desenho.
const ROOM := "res://scenes/stage_01.tscn"
var contacts := 0
var impact_frame := -1
var impact_sec := 0.0

func on_contact(_point: Vector2, _direction: int, _lethal: bool) -> void:
    contacts += 1
    impact_frame = hero.sprite.frame
    impact_sec = hero.machine.elapsed

func support() -> void:
    var bank: SpriteFrames = hero.sprite.sprite_frames
    var previous := Vector2i(-1,-1)
    var stable := true
    var airborne := true
    var drawings := {}
    for clip in [&"kick", &"air_kick"]:
        var sheet := (bank.get_frame_texture(clip,0) as AtlasTexture).atlas.get_image()
        for i in bank.get_frame_count(clip):
            var rect := Rect2i((bank.get_frame_texture(clip,i) as AtlasTexture).region)
            var foot := Vector2i(192,0)
            for x in range(55,96):
                if sheet.get_pixel(rect.position.x+x,rect.position.y+99).a >= 0.45:
                    foot.x = mini(foot.x, x)
                    foot.y = maxi(foot.y, x)
            if clip == &"kick":
                stable = stable and foot.x < foot.y and (i == 0 or foot == previous)
                previous = foot
            else:
                var bottom := sheet.get_region(rect).get_used_rect().end.y
                airborne = airborne and bottom < 100
            drawings[hash(sheet.get_region(rect).get_data())] = true
    check(stable, "Mesmo calcanhar e ponta de apoio nas dez poses em pé")
    check(airborne and drawings.size() == 22, "Doze poses aéreas sem pé no piso e 22 desenhos distintos")

func attempt(side: int, distance: float, mobile: bool) -> void:
    var start: Vector2 = hero.position
    hero.facing = side
    # Dois socos fora de alcance isolam a janela da sola no terceiro toque.
    hero.gear.adrenaline = 100
    hero.gear.stamina = 100
    foe.position = start + Vector2(110,0)
    await tap("punch")
    await ticks(5)
    await tap("punch")
    await ticks(21)
    foe.position = start + Vector2(distance * side,0)
    foe.velocity = Vector2.ZERO
    var hp: int = foe.hp
    contacts = 0
    impact_frame = -1
    ui.touch = mobile
    await ticks(3)
    if mobile:
        touch(0,ui.buttons[&"punch"][0],true)
    else:
        key(KEY_J,true)
        Input.flush_buffered_events()
    await ticks(2)
    check(hero.sprite.animation == &"kick" and hero.sprite.flip_h == (side < 0) and contacts == 0,
        "Preparação orientada sem dano antecipado, lado %d" % side)
    if mobile:
        touch(0,ui.buttons[&"punch"][0],false)
    else:
        key(KEY_J,false)
        Input.flush_buffered_events()
    var drawn := {}
    var still := true
    for i in 28:
        if hero.sprite.animation == &"kick":
            drawn[hero.sprite.frame] = true
        still = still and hero.position.distance_to(start) < 0.12 and hero.capsule.global_scale == Vector2.ONE
        await ticks(1)
    print("Chute lado %d distância %.0f, contato no quadro %d (base zero), %.3f s" % [side,distance,impact_frame,impact_sec])
    if distance > 40:
        check(contacts == 0 and foe.hp == hp, "Errar não cria acerto no arco de luz")
    else:
        check(contacts == 1 and foe.hp == hp-18 and impact_frame in [3,4,5] and impact_sec >= 0.13 and impact_sec < 0.20,
            "Um impacto na extensão com 18 de dano")
    check(still and drawn.size() == 10 and hero.sprite.animation == &"idle" and not hero.action_locked,
        "Apoio estável, recolhida e guarda sem travar")
    await ticks(8)

func run() -> void:
    change_scene_to_file(ROOM)
    await scene_changed
    room = root.get_node("Stage01")
    hero = room.hero
    foe = room.enemy
    ui = room.get_node("Overlay/Controls")
    foe.set_physics_process(false)
    foe.impact.connect(on_contact)
    await ticks(12)
    support()
    await attempt(1,56,false)
    await attempt(1,31,false)
    await attempt(-1,31,true)
    ui.touch = false
    foe.position = Vector2(387,216)
    await tap("jump",4)
    await tap("punch")
    check(hero.sprite.animation == &"air_kick" and not is_instance_valid(hero.sliding_board),
        "Chute em salto livre usa poses aéreas sem criar prancha")
    await ticks(40)
    hero.facing = 1
    await tap("ride",15)
    await tap("punch")
    check(hero.sprite.animation == &"air_kick" and is_instance_valid(hero.sliding_board),
        "Chute no skate mantém o shape em movimento")
    await ticks(46)
    check(hero.is_on_floor() and not hero.action_locked and hero.capsule.global_scale == Vector2.ONE,
        "Pouso livre para a próxima ação")
    room.queue_free()
    await ticks(6)
    print("Fim chute | verificacoes=",checks," | falhas=",failures)
    quit(int(failures>0))
