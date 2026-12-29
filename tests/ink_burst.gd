extends "res://tests/combat_lab.gd"
const Burst := preload("res://scenes/fx/ink_burst.tscn")
const OUT := "res://build/qa/parecer/"
var frames: Array[Image] = []

func shot(at: Vector2) -> void:
    if not photos: return
    await RenderingServer.frame_post_draw
    var image := root.get_texture().get_image()
    var pos := lab.get_canvas_transform()*at
    var point := Vector2i(pos*Vector2(image.get_size())/root.get_visible_rect().size)
    frames.append(image.get_region(Rect2i(point-Vector2i(145,121),Vector2i(290,160))))

func run() -> void:
    await setup(90)
    var target := lab.get_node("Contact")
    var manager := lab.get_node("InkDeaths")
    target.take_hit(10,1,true)
    await wait(2)
    expect(manager.get_child_count()==1,"Um só respingo no golpe sem baixa")
    var small = manager.get_child(0)
    expect(not small.ground.is_finite() and small.core_particles.amount==4 and small.splat_particles.amount==10 and
        is_equal_approx(small.hitstop_sec,0.045),"Tinta de contato sem poça, com retenção visual de 45 ms")
    await wait(133)
    expect(not is_instance_valid(small) and manager.get_child_count()==0,"Respingo liberado sem deixar poça")
    var feet: Vector2 = target.global_position
    target.take_hit(60,1,false)
    target.take_hit(60,1,false)
    expect(manager.get_child_count()==1 and target.impact_pose>0,"Só a primeira derrota produz retenção e tinta")
    var fx = manager.get_child(0)
    await wait(5)
    await shot(feet)
    expect(fx.core_particles.amount==7 and fx.splat_particles.amount==24 and target.impact_pose==0,"Núcleo e gotas, fim da pausa visual")
    expect(fx.field.transparent_bg and fx.ink.material is ShaderMaterial and fx.ink.texture_filter==1,"Superfície transparente com recorte de alfa")
    expect(fx.core_particles.texture_filter==1 and fx.splat_particles.texture_filter==1,"Ambos os emissores usam Nearest")
    expect(fx.ground.is_finite() and fx.ground.distance_to(feet)<1.0,"Poça no piso do alvo")
    var anchor: Vector2 = fx.ground
    await wait(9)
    await shot(feet)
    await wait(30)
    await shot(feet)
    await wait(12)
    expect(fx.ground==anchor and fx.field.render_target_update_mode==SubViewport.UPDATE_DISABLED,"Marca imóvel e SubViewport desligado após o jato")
    await wait(112)
    expect(not is_instance_valid(fx),"A marca desaparece")
    for label in ["Dodge","Retreat"]:
        var x := 358 if label=="Dodge" else 1310
        await setup(x-95)
        var body: CharacterBody2D = lab.get_node(label)
        var point := body.global_position
        body.take_hit(60,-1,false)
        var mark = lab.get_node("InkDeaths").get_child(0)
        expect(mark.pigment==Color("b87a2c" if label=="Dodge" else "8f2d38"),"Pigmento "+label)
        await wait(5)
        await shot(point)
        await wait(9)
        await shot(point)
        await wait(30)
        await shot(point)
    await setup(855)
    Input.action_press(&"move_right")
    for i in 48:
        await wait(1)
        if p.state==State.SWIM: break
    await wait(5)
    await shot(Vector2(922,246))
    Input.action_release(&"move_right")
    expect(p.state==State.SWIM and p.get_node("WaterSplash").global_position.y==246,"Respingo no cruzamento da superfície")
    if frames.size()==10:
        DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
        var photo_grid := Image.create(878,488,false,frames[0].get_format())
        photo_grid.fill(Color("070811"))
        for i in 9:
            photo_grid.blit_rect(frames[i],Rect2i(0,0,290,160),Vector2i((i%3)*294,floori(i/3.0)*164))
        expect(photo_grid.save_png(OUT+"tintas.png")==OK and frames.back().save_png(OUT+"agua.png")==OK,"Capturas das três tintas e do respingo")
    await setup(90)
    Engine.time_scale = 0.75
    var a = Burst.instantiate()
    var b = Burst.instantiate()
    lab.add_child(a)
    lab.add_child(b)
    a.global_position = Vector2(990,216)  # Não há apoio dentro do alcance.
    b.global_position = Vector2(899,220)
    a.burst(Color("12151c"),Vector2.LEFT)
    b.burst(Color("8f2d38"),Vector2.RIGHT)
    await wait(3)
    expect(not a.ground.is_finite() and b._widths.y==0,"Sem poça flutuante ou marca além da borda")
    expect(a.core_particles.process_material.direction.x<0 and b.core_particles.process_material.direction.x>0,"Disparos simultâneos independentes")
    var age: float = a.age
    paused = true
    root.propagate_notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT)
    await wait(5)
    expect(a.age==age and is_equal_approx(Engine.time_scale,0.75),"Pausa e foco preservam relógio prévio")
    root.propagate_notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_IN)
    lab.free()
    paused = false
    expect(is_equal_approx(Engine.time_scale,0.75),"Descarte de cena sem deixar o relógio travado")
    Engine.time_scale = 1.0
    print("Fim impacto | testes=",count," falhas=",failed)
    quit(1 if failed else 0)
