extends "res://tests/combat_lab.gd"
const OUT := "res://build/qa/revisao-animacao/"
var captured := {}
var faces := {}
var report := FileAccess.open(OUT+"montagem.txt",FileAccess.WRITE)
var trace := FileAccess.open(OUT+"movimento.txt",FileAccess.WRITE)
var frame_count := 0
var signs := {}
var kicks: Array[Image] = []
var motion: Array[Image] = []
var at: Dictionary = {}
var tag := ""

func save_strip(path: String, cells: Array, cols: int, w: int, h: int) -> void:
    var img := Image.create((w+3)*cols-3,(h+3)*ceili(cells.size()/float(cols))-3,false,Image.FORMAT_RGB8)
    img.fill(Color("070816"))
    for i in cells.size():
        if cells[i]:
            img.blit_rect(cells[i],Rect2i(0,0,w,h),Vector2i((i%cols)*(w+3),(i/cols)*(h+3)))
    img.save_png(OUT+path+".png")

func take_movement(label: String, x: int, points: Array, facing := 1) -> void:
    tag=""
    await setup(x,facing)
    at.clear()
    tag=label
    frame_count=0
    for point in points:
        at[point]=true

func capture() -> void:
    frame_count+=1
    var sprite: AnimatedSprite2D = p.sprite
    var clip := String(sprite.animation)
    var id := clip+"."+str(sprite.frame+1)
    var side := -1 if sprite.flip_h else 1
    if clip in ["climb","climb_top"]:
        # A vista traseira deve ser a mesma para as duas entradas.
        side = p.facing
    if not signs.has(clip):
        signs[clip]=[]
    if side not in signs[clip]:
        signs[clip].append(side)
    var ordered := at.has(frame_count)
    var sizes := Vector2i(172,112)
    var offset := Vector2i(-86,-91)
    if clip in ["special_yoyo", "skate_throw"]:
        sizes=Vector2i(294,112)
        offset=Vector2i(-70 if side>0 else -224,-91)
    var line := "%s Q%d %s   x%.2f  y%.2f  v%.1f,%.1f  espelho=%d  golpes=%s" % [tag,frame_count,id,p.position.x,p.position.y,p.velocity.x,p.velocity.y,int(sprite.flip_h),str(blows)]
    trace.store_line(line)
    var kick_photo := tag in ["chute_ar", "chute_ar_esq"] and frame_count in [1,4,6,8,10,12,14,16,19,23,25,30]
    if faces.has(id+"_"+str(side)) and not ordered and not kick_photo:
        return
    var img := root.get_texture().get_image()
    img.convert(Image.FORMAT_RGB8)
    var center := Vector2i(p.get_global_transform_with_canvas().origin*Vector2(img.get_size())/root.get_visible_rect().size)
    if kick_photo:
        kicks.append(img.get_region(Rect2i(center+Vector2i(-150,-100),Vector2i(300,184))))
        if is_instance_valid(p.sliding_board):
            var b: Sprite2D = p.sliding_board.get_node("Sprite2D")
            report.store_line("prancha %s Q%d %.2f %.2f %s " % [tag,frame_count,b.global_position.x,b.global_position.y,str(b.texture.resource_path)])
    faces[id+"_"+str(side)]=img.get_region(Rect2i(center+offset,sizes))
    if not captured.has(id):
        captured[id]=img.get_region(Rect2i(center+offset,sizes))
        report.store_line(line)
    if ordered:
        var clip_center := center
        if tag in ["corrida","andar","virada","freio"]:
            clip_center.x=roundi(p.get_global_transform_with_canvas().origin.x*img.get_width()/root.get_visible_rect().size.x+(112-p.position.x)*1.65)
        if tag in ["salto","duplo","skate","tombo"]:
            clip_center.y+=roundi((180-p.position.y)*1.65)
        if tag=="escada":
            clip_center.y+=roundi((192-p.position.y)*1.65)
        motion.append(img.get_region(Rect2i(clip_center+Vector2i(-90,-184),Vector2i(180,302))))
        report.store_line("movimento %d %s" % [motion.size(),line])

func frames(count_frames: int) -> void:
    for i in count_frames:
        await physics_frame
        await RenderingServer.frame_post_draw
        capture()

func key(action: StringName,n: int) -> void:
    Input.action_press(action)
    await frames(n)
    Input.action_release(action)

func run() -> void:
    await take_movement("repouso",90,[])
    await frames(63)
    await take_movement("andar",72,[4,7,9,12,15,18,21,24])
    await key(&"move_right",35)
    await take_movement("corrida",72,[3,6,8,10,12,16,18,21])
    Input.action_press(&"run")
    await key(&"move_right",32)
    Input.action_release(&"run")
    await take_movement("virada",82,[9,13,14,16,18,20,23,26])
    await key(&"move_right",13)
    await key(&"move_left",13)
    await take_movement("freio",82,[11,12,13,14,15,16,17,19])
    await key(&"move_right",12)
    await frames(12)
    await take_movement("salto",80,[1,6,10,14,19,25,30,35])
    Input.action_press(&"move_right")
    await key(&"jump",36)
    await frames(8)
    Input.action_release(&"move_right")
    await take_movement("duplo",104,[2,9,12,19,29,38,46,51])
    await key(&"jump",10)
    await frames(1)
    await key(&"jump",42)
    await frames(5)
    await take_movement("skate",88,[1,4,11,15,22,25,31,36])
    await key(&"ride",2)
    await key(&"jump",36)
    await key(&"move_right",19)
    await take_movement("tombo",60,[16,21,28,36,42,48,56,66])
    await key(&"ride",2)
    Input.action_press(&"move_right")
    await frames(10)
    await key(&"jump",60)
    Input.action_release(&"move_right")
    await frames(18)
    await take_movement("escada",659,[1,9,16,24,32,42,51,64])
    await key(&"up",70)
    await key(&"down",70)
    await take_movement("duto",450,[3,13,26,36,47,66,82,105])
    Input.action_press(&"down")
    await key(&"move_right",100)
    Input.action_release(&"down")
    await frames(8)
    await take_movement("dash",90,[1,3,5,8,11,15,19,25])
    await key(&"dash",3)
    await key(&"move_left",25)
    await take_movement("chute_ar",164,[4,7,12,15,20,24,28,31])
    await key(&"ride",3)
    await key(&"kick",42)
    save_strip("movimento",motion,8,180,302)
    for side in [1,-1]:
        # Observe a transição completa e as quatro esperas nas duas orientações.
        await take_movement("manobras",90,[],side)
        p.idle_controller.initial_wait_time = 0.1
        p.idle_controller.between_tricks_delay = 0.1
        await frames(520)
        await key(&"ride",2)
        await frames(425)
        await key(&"ride",2)
        await frames(16)
        await take_movement("remada",595 if side>0 else 886,[],side)
        await key(&"ride",2)
        await key(&"move_right" if side>0 else &"move_left",65)
        await take_movement("recolher",615 if side>0 else 806,[],side)
        await key(&"ride",2)
        await frames(16)
        await key(&"move_right" if side>0 else &"move_left",10)
        await frames(30)
    await take_movement("luta",190,[])
    await key(&"punch",17)
    await key(&"kick",25)
    await take_movement("taco",178,[])
    await key(&"equip_bat",2)
    await key(&"special",33)
    await take_movement("ioio",184,[])
    await key(&"equip_yoyo",2)
    await key(&"special",33)
    await take_movement("arremesso",100,[])
    await key(&"special",74)
    await take_movement("piscina",855,[])
    p.oxygen_seconds=0.8
    p.oxygen=0.8
    await key(&"move_right",87)
    await key(&"down",126)
    await take_movement("morte",120,[])
    p.take_damage(999)
    await frames(55)
    p.gear.hp=80
    p.collect_item(&"life")
    await frames(45)
    p.collect_item(&"red_jacket")
    await frames(42)
    await take_movement("esquerda",258,[],-1)
    await key(&"move_left",28)
    Input.action_press(&"run")
    await key(&"move_left",26)
    Input.action_release(&"run")
    await key(&"jump",35)
    await key(&"dash",12)
    await frames(20)
    await take_movement("virar_dir",340,[],-1)
    await frames(62)
    await key(&"move_left",28)
    await key(&"move_right",12)
    await take_movement("pouso_esq",337,[],-1)
    Input.action_press(&"move_left")
    await key(&"jump",42)
    Input.action_release(&"move_left")
    await take_movement("luta_esq",238,[],-1)
    await key(&"punch",17)
    await key(&"kick",25)
    await take_movement("taco_esq",250,[],-1)
    await key(&"equip_bat",2)
    await key(&"special",33)
    await take_movement("ioio_esq",245,[],-1)
    await key(&"equip_yoyo",2)
    await key(&"special",33)
    await take_movement("arremesso_esq",328,[],-1)
    await key(&"special",74)
    await take_movement("piscina_esq",1165,[],-1)
    p.oxygen_seconds=0.8
    p.oxygen=0.8
    await key(&"move_left",87)
    await key(&"down",126)
    await take_movement("morte_esq",320,[],-1)
    p.take_damage(999)
    await frames(55)
    p.gear.hp=80
    p.collect_item(&"life")
    await frames(45)
    p.collect_item(&"red_jacket")
    await frames(42)
    await take_movement("chute_ar_esq",264,[],-1)
    await key(&"ride",3)
    await key(&"kick",42)
    await take_movement("skate_esq",318,[],-1)
    await key(&"ride",2)
    await key(&"jump",36)
    await key(&"move_left",76)
    await take_movement("escada_esq",659,[],-1)
    await key(&"up",70)
    await key(&"down",70)
    await take_movement("duto_esq",578,[],-1)
    Input.action_press(&"down")
    await key(&"move_left",100)
    Input.action_release(&"down")
    await frames(8)
    var bank: SpriteFrames = p.sprite.sprite_frames
    var pictures := []
    var wide := []
    var missing := []
    for clip in ["idle","walk","run","turn","jump","apex","fall","land","land_step","dash","punch","kick","special_bat","special_combo","skate_mount","skate_ride","skate_dismount","skate_brake","skate_flip","air_kick","bail","climb","climb_top","climb_exit","swim","crouch","crawl","drown","death","pickup_item","powerup_burst","skate_throw","special_yoyo"]:
        var area: Array = wide if clip in ["skate_throw","special_yoyo"] else pictures
        var columns := 3 if clip in ["skate_throw","special_yoyo"] else 6
        report.store_line(clip + " " + str(bank.get_frame_count(clip))+" lados="+str(signs.get(clip)))
        for f in range(1,bank.get_frame_count(clip)+1):
            var id: String = clip+"."+str(f)

            if not captured.has(id):
                missing.append(id)
            area.append(captured.get(id))
        if clip in ["idle","walk","run","land_step","dash","punch","kick","special_bat","special_combo","skate_brake","skate_flip","air_kick","bail","climb","climb_top","climb_exit","swim","crawl","drown","death","pickup_item","powerup_burst","skate_throw","special_yoyo"]:
            while area.size()%columns!=0:
                area.append(null)
    save_strip("clipes",pictures,6,172,112)
    save_strip("projetil",wide,3,294,112)
    print("clipes=",signs.size()," poses=",captured.size(), " ausentes=",missing," amostras=",motion.size())
    report.store_line("clipes=%s poses=%s ausentes=%s" % [signs.size(),captured.size(),str(missing)])
    var both := []
    var left := []
    var second := []
    var first := []
    var skipped := []
    for clip in bank.get_animation_names():
        var count_frames := bank.get_frame_count(clip)
        for i in range(1,count_frames+1):
            var prefix: String = clip+"."+str(i)+"_"
            for facing in [1,-1]:
                var keyname: String = prefix+str(facing)
                if not faces.has(keyname):
                    skipped.append(keyname)
                if clip in ["skate_throw","special_yoyo"]:
                    if facing>0:
                        first.append(faces.get(keyname))
                    else:
                        second.append(faces.get(keyname))
                elif facing>0:
                    both.append(faces.get(keyname))
                else:
                    left.append(faces.get(keyname))
        while both.size()%6:
            both.append(null)
            left.append(null)
        while first.size()%3:
            first.append(null)
            second.append(null)
    save_strip("chute_prancha",kicks,4,300,184)
    save_strip("direita",both,6,172,112)
    save_strip("esquerda",left,6,172,112)
    save_strip("projetil_direita",first,3,294,112)
    save_strip("projetil_esquerda",second,3,294,112)
    print("exposicoes=",faces.size()," ausentes=",skipped)
    report.store_line("exposicoes=%d ausentes=%s" % [faces.size(),str(skipped)])
    trace.close()
    report.close()
    lab.free()
    quit(int(not skipped.is_empty() or not missing.is_empty()))
