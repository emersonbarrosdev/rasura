extends "res://tests/combat_lab.gd"
## Ensaio com a cena real e os mesmos comandos do teclado.
const EXPECTED := {
    "idle":8, "walk":24, "run":18, "jump":2, "apex":1, "fall":4, "land":1,
    "land_step":1, "turn":2, "dash":3, "punch":5, "kick":10, "air_kick":12,
    "skate_mount":7, "skate_dismount":7, "skate_throw":4, "skate_ride":24, "skate_brake":5, "skate_flip":3, "bail":3, "special_bat":6,
    "special_yoyo":6, "special_combo":6, "climb":16, "climb_top":8, "climb_exit":2, "swim":12, "death":6,
    "drown":6, "pickup_item":6, "powerup_burst":6, "crouch":1, "crawl":2,
    "idle_kickflip":38, "idle_shove_it":38, "ride_kickflip":24, "ride_shove_it":24,
    "idle_look_around":12, "idle_nose_pick":12, "ride_look_around":12, "ride_nose_pick":12
}
const CYCLES := ["idle","walk","run","skate_ride","climb","swim","crouch","crawl"]
const PREVIEW := "res://build/qa/folhas/"
var pictures: Array[Image] = []

func snap(clip: StringName, shift := 0) -> void:
    expect(p.sprite.animation==clip, "Pose %s (atual %s)"%[clip,p.sprite.animation])
    if not photos:
        return
    await RenderingServer.frame_post_draw
    var image := root.get_texture().get_image()
    var point: Vector2 = p.get_global_transform_with_canvas().origin
    var center := Vector2i(point * Vector2(image.get_size()) / root.get_visible_rect().size)
    var crop := image.get_region(Rect2i(center+Vector2i(-160+shift,-111),Vector2i(320,150)))
    pictures.append(crop)

func check_bank() -> void:
    var bank: SpriteFrames = p.sprite.sprite_frames
    var valid := true
    var soles := true
    var masks := {}
    for clip in EXPECTED:
        if not bank.has_animation(clip) or bank.get_frame_count(clip)!=EXPECTED[clip]:
            valid = false
            print("Revisar ",clip)
            continue
        valid = valid and bank.get_animation_speed(clip)>0 and bank.get_animation_loop(clip)==(clip in CYCLES)
        for i in bank.get_frame_count(clip):
            var tex := bank.get_frame_texture(clip,i) as AtlasTexture
            if not tex or tex.region.size != Vector2(192,104):
                valid = false
                continue
            if not masks.has(tex.atlas):
                masks[tex.atlas] = tex.atlas.get_image()
            var img: Image = masks[tex.atlas]
            var area := img.get_region(Rect2i(tex.region))
            valid = valid and not area.is_empty() and area.get_used_rect().has_area() and area.get_pixel(0,0).a==0
            if clip in ["idle","walk","run","turn","land","land_step","climb_exit","punch","kick","special_bat","special_yoyo","special_combo","crouch","crawl"]:
                var hit := false
                for x in range(48,144):
                    hit = hit or area.get_pixel(x,99).a>0.4
                if clip=="run" and i in [8,17]:
                    # Dois voos curtos por ciclo. Nenhuma sola toca a linha 99.
                    soles = soles and not hit and area.get_used_rect().end.y >= 95
                    continue
                if not hit:
                    print("Sola fora da linha em ",clip," ",i)
                soles = soles and hit
    expect(valid and masks.size()==3 and bank.get_animation_names().size()==EXPECTED.size(),"41 clipes, três atlas, recortes RGBA, quadros e ciclos")
    expect(soles and p.sprite.offset == Vector2(0,-48) and p.sprite.scale==Vector2(0.5,0.5),"Apoio em y=100, centro x=96 e offset fixo")
    expect(p.sprite.texture_filter==CanvasItem.TEXTURE_FILTER_NEAREST and p.capsule.global_scale==Vector2.ONE,"Nearest e colisão desacoplada")
    for node in [p.dust_particles,p.fx_particles]:
        expect(node.top_level and node.one_shot and node.process_material is ParticleProcessMaterial and node.material is CanvasItemMaterial and node.material.blend_mode == CanvasItemMaterial.BLEND_MODE_ADD, str(node.name)+" em espaço global, aditivo")

# A simples contagem de células aceita uma metade do passo duplicada.
# Inspecione o conteúdo e o centro da sola plana, já em unidades de mundo.
func check_contacts() -> void:
    var bank: SpriteFrames = p.sprite.sprite_frames
    for clip in [&"walk",&"run",&"fall",&"skate_ride",&"skate_brake",&"swim",&"climb",&"climb_top",&"climb_exit"]:
        var seen_pixels := {}
        var frames: Array[Image] = []
        var first := bank.get_frame_texture(clip,0) as AtlasTexture
        var atlas := first.atlas.get_image()
        for i in bank.get_frame_count(clip):
            var tex := bank.get_frame_texture(clip,i) as AtlasTexture
            var cell := atlas.get_region(Rect2i(tex.region))
            frames.append(cell)
            seen_pixels[hash(cell.get_data())] = true
        expect(seen_pixels.size()==frames.size(),"%s sem repetir desenhos"%clip)
        if clip in [&"climb",&"climb_top"]:
            var aligned := true
            for i in frames.size():
                # O pé de apoio muda de lado após oito amostras de 1,5 px.
                var right: bool = clip==&"climb" and i<8
                var x0 := 101 if right else 76
                var y := 99 - 3*(8-i%8)
                var sole := false
                for x in range(x0,x0+15):
                    var rubber := frames[i].get_pixel(x,y-1)
                    var outline := frames[i].get_pixel(x,y)
                    sole = sole or (rubber.g>0.76 and rubber.r>0.8 and outline.a>0.6)
                aligned = aligned and sole
            expect(aligned,"%s pé alternado sobre a travessa"%clip)
        if clip not in [&"walk",&"run"]:
            continue
        var drift := 0.0
        var stride := 53.6 if clip==&"walk" else 61.2
        var half_count := frames.size() >> 1
        var total := 0.0
        for i in half_count:
            var weight := bank.get_frame_duration(clip,i)
            total += weight
            expect(is_equal_approx(weight,1.0) and is_equal_approx(weight,bank.get_frame_duration(clip,i+half_count)),
                "%s duração simétrica no par %d"%[clip,i])
        expect(is_equal_approx(total,half_count) and is_equal_approx(bank.get_animation_speed(clip)*(134.0/155.0 if clip==&"walk" else 204.0/220.0),60.0),
            "%s cadência da Fase 01 a 60 Hz, soma normalizada"%clip)
        for half in [0,frames.size()/2]:
            var positions: Array[float] = []
            var travel := 0.0
            for i in range(2,9 if clip==&"walk" else 5):
                var xs: Array[int] = []
                for x in range(48,144):
                    if frames[half+i].get_pixel(x,99).a>0.45:
                        xs.append(x)
                if xs.is_empty():
                    drift = INF
                    break
                positions.append((xs.front()+xs.back())*0.25 + travel)
                travel += stride * bank.get_frame_duration(clip,half+i)/frames.size()
            if not positions.is_empty():
                drift = maxf(drift,positions.max()-positions.min())
        expect(drift<0.6,"%s deriva da sola plana até %.3f px"%[clip,drift])

func check_controls() -> void:
    for side in [-1,1]:
        await setup(155,side)
        var action := &"move_left" if side<0 else &"move_right"
        for force in [0.25,0.5,1.0]:
            Input.action_press(action,force)
            await wait(7)
            expect(p.sprite.animation==&"walk" and p.sprite.flip_h==(side<0) and
                absf(p.sprite.speed_scale-force*p.walk_speed/155.0)<0.001,"Cadência %s a %.2f"%[action,force])
            Input.action_release(action)
            await wait(6)
        await setup(659,-side)
        await tap(&"up",24)
        var held: Vector2 = p.position
        var pose: int = p.sprite.frame
        await wait(20)
        expect(held==p.position and p.sprite.frame==pose and not p.sprite.flip_h,"Pausa de costas sem inverter o skate")
        await tap(&"up",7)
        await tap(&"down",7)
        expect(held.distance_to(p.position)<0.1 and p.sprite.frame==pose,"Volta à mesma pegada")
        await tap(action,1)
        expect(p.state==State.MOVE and p.sprite.flip_h==(side<0),"Saída lateral vira na hora")
    await setup(659)
    await tap(&"up",64)
    expect(p.is_on_floor() and p.sprite.animation==&"climb_exit","Transferência ao patamar sem queda")
    await tap(&"jump",4)
    var y: float = p.position.y
    await tap(&"down",1)
    expect(p.state==State.MOVE and p.position.y<y,"Escada não puxa o salto de volta ao topo")
    await setup(659)
    await tap(&"up",70)
    await tap(&"move_right",11)
    await tap(&"move_left",13)
    await wait(6)
    # Sair no primeiro contato, inclusive vindo de um patamar subpixel.
    Input.action_press(&"down")
    for i in 78:
        await wait(1)
        if p.position.y >= 239.91:
            break
    Input.action_release(&"down")
    await wait(5)
    expect(p.state==State.MOVE and p.is_on_floor() and p.sprite.animation==&"idle",
        "Soltar no último degrau não mantém a pose de costas")
    await setup(612)
    Input.action_press(&"jump")
    Input.action_press(&"move_right")
    Input.action_press(&"up")
    var grip := false
    var clean := true
    for i in 30:
        await wait(1)
        if p.state==State.CLIMB:
            grip = true
            clean = clean and p.sprite.animation==&"climb"
    for key in [&"jump",&"move_right",&"up"]:
        Input.action_release(key)
    expect(grip and clean,"Agarrar a escada durante o salto não toca marcha no ar")

func run() -> void:
    await setup(104)
    check_bank()
    check_contacts()
    await check_controls()
    await setup(104)
    await tap(&"move_right",10)
    expect(p.sprite.animation==&"walk","Andar")
    expect(absf(p.steps.global_position.y - p.global_position.y + 1.0)<0.1 and p.steps.global_position.x<p.global_position.x, "Poeira da passada fica no contato")
    Input.action_press(&"run")
    await tap(&"move_left",12)
    Input.action_release(&"run")
    expect(p.sprite.flip_h and p.sprite.animation==&"run","Virada e corrida")
    await wait(10)
    var support: Vector2 = p.global_position
    await tap(&"jump",7)
    expect(p.sprite.animation==&"jump" and p.dust_particles.global_position.distance_to(support)<0.2,"Subida e poeira no apoio salvo")
    var air := []
    for i in 42:
        if p.sprite.animation not in air:
            air.append(p.sprite.animation)
        await wait(1)
    expect(air==[&"jump",&"apex",&"fall",&"land",&"idle"],"Ápice, queda e pouso sem voltar à marcha "+str(air))

    await setup(155)
    await tap(&"dash",7)
    await snap(&"dash")
    expect(p.trail.next>=3 and p.capsule.global_scale==Vector2.ONE,"Dash com ecos sem deformar colisão")
    await setup(190)
    await tap(&"equip_bat")
    await tap(&"special",17)
    await snap(&"special_bat")
    expect(p.fx_particles.modulate==Color("ff963f") and p.fx_particles.global_position.distance_to(p.global_position+Vector2(30,-28))<0.1,"Fagulha do taco na janela de impacto")
    # O golpe devolve quatro pontos de energia ao acertar.
    var charge: float = p.gear.special
    expect(p.locked and not p.try_special() and not p.equip(Mode.YOYO) and p.gear.special==charge and p.gear.durability[Mode.BAT]==90,"Taco impede sobreposição e gasto adicional")
    await wait(17)
    expect(not p.locked and blows==[[40,true]],"Taco solta o canal após um impacto")
    await setup(128)
    await tap(&"equip_yoyo")
    await tap(&"special",17)
    await snap(&"special_yoyo",70)
    expect(p.effects.spool and p.fx_particles.modulate==Color("00f0ff") and p.fx_particles.global_position.distance_to(p.global_position+Vector2(114,-23))<0.1,"Carretel independente e faísca no alcance máximo")
    expect(p.locked and absf(p.effects.point.x)>107 and not p.try_special(),"Io-iô alcança o alvo e mantém a exclusividade")
    await wait(17)
    expect(p.effects.point==Vector2.ZERO and not p.locked and blows==[[24,false]],"Retorno limpa o fio sem repetir dano")
    await setup(100)
    await tap(&"special",15)
    expect(p.sprite.animation==&"skate_throw" and is_instance_valid(p.cast) and p.cast.get_node("Sprite2D").texture==p.BOARD_IMAGE,"O recorte avulso é apenas do projétil")
    for i in 40:
        if p.state==State.COMBO:
            break
        await wait(1)
    await wait(16)
    await snap(&"special_combo")
    await setup(659)
    expect(p.on_ladder and not p.in_water,"Sinal de entrada na escada")
    await tap(&"up",27)
    await snap(&"climb")
    await tap(&"move_left",22)
    expect(not p.on_ladder and p.state==State.MOVE,"Saída da escada limpa a referência")
    await setup(855)
    p.oxygen_seconds=0.7
    p.oxygen=0.7
    await tap(&"move_right",87)  # Espere o fim do mergulho de entrada.
    await snap(&"swim")
    expect(is_equal_approx(p.foam.global_position.y,246.0),"Espuma da braçada sobre a linha de água")
    expect(p.in_water and p.state==State.SWIM and absf(p.get_node("WaterSplash").global_position.y-246)<0.1,"Entrada na água e respingo na superfície")
    expect(absf(p.global_position.y-p.water.global_position.y-12.0)<1.0,"Na superfície, rosto acima da água")
    var safe: Vector2 = p.last_safe
    await tap(&"down",77)
    await snap(&"drown")
    expect(p.bubbles.global_position.y > 246.0,"Bolhas emitidas abaixo da superfície")
    expect(p.locked and not p.try_special(),"Afogamento impede ataque")
    await wait(57)
    expect(not p.in_water and not p.locked and spawns==[safe],"Afogamento devolve controle no piso seguro")

    await setup(659)
    await tap(&"up",70)
    await tap(&"move_right",40)
    await wait(7)
    await snap(&"powerup_burst")
    expect(p.has_red_jacket and p.sprite.material is ShaderMaterial and p.gear.max_hp==130,"Jaqueta da passarela ativa máscara e bônus")
    await wait(33)
    expect(not p.locked and p.sprite.animation==&"idle","Fim da aura devolve a pose de repouso")
    p.gear.hp=90
    expect(p.collect_item(&"life"),"Cura válida")
    await wait(12)
    await snap(&"pickup_item")
    await tap(&"jump")
    expect(p.velocity.y<0 and not p.locked,"Pulo cancela pose de coleta")
    await setup(155)
    p.take_damage(999)
    await wait(25)
    expect(p.locked and p.sprite.animation==&"death" and not p.collect_item(&"life"),"Morte por dano bloqueia coleta")
    await wait(28)
    expect(spawns.size()==1 and p.gear.hp==100 and not p.locked,"Retorno após a sequência de morte")
    if pictures.size()==9:
        DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PREVIEW))
        var contact := Image.create(968,458,false,pictures[0].get_format())
        contact.fill(Color("080811"))
        for i in pictures.size():
            contact.blit_rect(pictures[i],Rect2i(0,0,320,150),Vector2i((i%3)*324,floori(i/3.0)*154))
        expect(contact.save_png(PREVIEW+"treino.png")==OK,"Montagem das capturas reais")
    lab.free()
    print("Fim folhas | testes=",count," falhas=",failed)
    quit(1 if failed else 0)
