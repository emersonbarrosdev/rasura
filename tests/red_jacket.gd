extends "res://tests/combat_skate.gd"

var waves := 0

func room(x := 164.0) -> void:
    await fresh(x)
    waves = 0
    player.overdrive_triggered.connect(func(_center): waves+=1)

func keypress(code: Key) -> void:
    var event := InputEventKey.new()
    event.keycode = code
    event.pressed = true
    lab._unhandled_key_input(event)

func check_pixels() -> void:
    # Capture duas vezes a mesma pose, com a câmera parada e sem partículas.
    var sprite: AnimatedSprite2D = player.visual.sprite
    sprite.pause()
    await RenderingServer.frame_post_draw
    var base := root.get_texture().get_image()
    player.equip_red_jacket()
    await RenderingServer.frame_post_draw
    var red := root.get_texture().get_image()
    var unchanged := true
    var changed := 0
    var pure_red := 0
    for y in range(base.get_height()/3,base.get_height()):
        for x in base.get_width():
            var before := base.get_pixel(x,y).to_html(false)
            var after := red.get_pixel(x,y).to_html(false)
            if before != after:
                changed+=1
                if after=="ff2244":
                    pure_red+=1
                if before not in ["0e384f","0c596c","087e8a","0aa8a5","23d6c5","88fff0"]:
                    unchanged=false
    check(changed>60 and pure_red>0,"O shader troca tecido pelo vermelho retro, pixels alterados "+str(changed))
    check(unchanged,"Sem alterações em cabelo, boné, pele, camiseta, deck e tênis")
    await capture("jaqueta")

func run() -> void:
    if photo:
        await room()
        await check_pixels()
    await room()
    check(not player.has_red_jacket and player.jacket_overdrive_charges==0,"Inicia sem bônus")
    check(player.apply_incoming_damage(20)==20,"Dano normal")
    keypress(KEY_B)
    check(player.has_red_jacket and player.gear.hp==110 and player.gear.max_hp==130,"+30 máximos e atuais, conserva dano anterior")
    check(not player.equip_red_jacket() and player.gear.max_hp==130,"Bônus único")
    check(player.apply_incoming_damage(16)==12 and player.gear.hp==98,"Mitigação de 25%")
    check(player.apply_incoming_damage(-10)==0 and player.gear.hp==98,"Dano negativo ignorado")
    var sprite: AnimatedSprite2D = player.visual.sprite
    var valid := sprite.texture_filter==CanvasItem.TEXTURE_FILTER_NEAREST
    for clip in sprite.sprite_frames.get_animation_names():
        sprite.play(clip)
        var source := sprite.sprite_frames.get_frame_texture(clip,0) as AtlasTexture
        var mask: Texture2D = sprite.material.get_shader_parameter(&"jacket_mask")
        valid = valid and mask.resource_path.get_file()==source.atlas.resource_path.get_file() and mask.get_size()==source.atlas.get_size()
    check(valid and player.capsule.global_scale==Vector2.ONE,"Máscara correta por atlas e escala da cápsula preservada")
    await room()
    keypress(KEY_G)
    await tap(&"special")
    await wait(45)
    check(dummy.guarding and hits.is_empty() and not changes.has(State.SPECIAL_DASH),"Guarda impede combo sem carga")
    await room()
    keypress(KEY_B)
    keypress(KEY_G)
    await tap(&"special")
    await wait(27)
    await capture("sobrecarga")
    await wait(4)
    check(not dummy.guarding and dummy.position.x>306 and waves==1,"Arremesso quebra guarda e empurra")
    check(player.jacket_overdrive_charges==0 and not player.collect_item(&"red_jacket"),"Coleta repetida não recarrega")
    await wait(16)
    await capture("giro_vermelho")
    await wait(40)
    check(waves==1 and hits.size()==4 and dummy.down>0 and not player.action_locked,"A onda não interrompe o combo nem repete")
    check(player.apply_incoming_damage(16)==12,"Proteção passiva mesmo sem carga")
    await room(30)
    keypress(KEY_B)
    await tap(&"special")
    await wait(41)
    check(waves==0 and player.jacket_overdrive_charges==1,"Erro de alcance preserva carga")
    await room()
    keypress(KEY_B)
    keypress(KEY_V)
    await tap(&"special")
    await wait(41)
    check(waves==0 and player.jacket_overdrive_charges==1,"Esquiva preserva carga")
    await room(282)
    keypress(KEY_B)
    keypress(KEY_G)
    var near := dummy.duplicate() as CharacterBody2D
    near.position.x = 338
    near.guarding=true
    lab.add_child(near)
    var far := dummy.duplicate() as CharacterBody2D
    far.position.x = 408
    far.guarding=true
    lab.add_child(far)
    await wait(2)
    await tap(&"punch")
    await wait(11)
    check(waves==1 and not dummy.guarding and not near.guarding and near.position.x>340,"Soco afeta a guarda de dois alvos próximos")
    check(far.guarding and far.position.x==408,"Alvo fora do raio preservado")
    await room()
    keypress(KEY_B)
    await wait(20)
    await tap(&"ride")
    await tap(&"move_right",52)
    check(player.state==State.RIDE and player.gear.hp==130 and waves==1,"Atravessa o alvo montado sem queda")
    await tap(&"move_right",54)
    check(changes.has(State.KNOCKDOWN) and player.gear.hp==118,"A jaqueta não anula a colisão com a parede")
    await room(210)
    keypress(KEY_B)
    await tap(&"ride")
    await tap(&"kick")
    await wait(28)
    check(waves==1 and hits.size()>0,"Prancha lançada pelo chute dispara a onda")
    lab.free()
    print("Fim jaqueta | testes=",count," falhas=",errors)
    quit(1 if errors else 0)
