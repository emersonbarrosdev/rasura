extends SceneTree
## Entradas no passo real de física. A posição inicial é definida antes de cada ensaio.
const Room := preload("res://scenes/levels/combat_lab.tscn")
const State := preload("res://scripts/combat/state_machine.gd").State
const Mode := preload("res://scripts/combat/loadout.gd").Mode
var failed := 0
var count := 0
var lab: Node2D
var p
var seen := []
var blows := []
var spawns := []
var photos := "--foto" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless"

func _initialize() -> void:
    run.call_deferred()

func wait(n: int) -> void:
    for i in n:
        await physics_frame

func tap(action: StringName, n := 2) -> void:
    Input.action_press(action)
    await wait(n)
    Input.action_release(action)

func expect(ok: bool, label: String) -> void:
    count += 1
    if not ok:
        failed += 1
        print("FALHA ",label," @ ",p.position," estados=",seen," atual=",p.state," v=",p.velocity)
    else:
        print("OK ",label)

func photo(label: String) -> void:
    if photos:
        await RenderingServer.frame_post_draw
        var path := "res://build/qa/combate/"
        DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path))
        root.get_texture().get_image().save_png(path+label+".png")

func setup(x: float, face := 1) -> void:
    if lab:
        lab.free()
    seen.clear()
    blows.clear()
    spawns.clear()
    lab = Room.instantiate()
    p = lab.get_node("Player")
    p.position.x = x
    p.facing = face
    p.action_changed.connect(func(next): seen.append(next))
    p.respawned.connect(func(point): spawns.append(point))
    root.add_child(lab)
    for dummy in get_nodes_in_group("enemies"):
        dummy.struck.connect(func(damage,ko): blows.append([damage,ko]))
    await wait(5)

func run() -> void:
    await setup(90)
    expect(ProjectSettings.get_setting("application/run/main_scene")=="res://scenes/stage_01.tscn","Campanha como entrada")
    var bank: SpriteFrames = p.visual.sprite.sprite_frames
    expect(bank == load("res://art/sprites/player/player_sheets.tres") and bank.get_animation_names().size()==41 and bank.has_animation(&"skate_mount") and bank.has_animation(&"skate_dismount"),"Banco das três folhas no jogador do treino")
    var base := load("res://scenes/playground.tscn").instantiate() as Node2D
    var untouched: AnimatedSprite2D = base.get_node("Player/Visual/Silhouette")
    expect(untouched.sprite_frames==bank,"Playground e treino compartilham o mesmo skatista")
    base.free()
    var usable := true
    for action in p.Actions.BINDINGS:
        usable = usable and InputMap.has_action(action) and not InputMap.action_get_events(action).is_empty()
    expect(usable,"Atalhos do treino registrados")
    var clean: bool = p.visual.sprite.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST
    for name in bank.get_animation_names():
        for f in bank.get_frame_count(name):
            var tex: Texture2D = bank.get_frame_texture(name,f)
            clean = clean and tex != null and tex.get_size()==Vector2(192,104)
    expect(clean,"Células de todos os clipes, texturas e Nearest")
    await photo("sala")
    await tap(&"special")
    expect(p.state==State.THROW and p.action_locked,"Arremesso trava o canal")
    await tap(&"equip_yoyo")
    await tap(&"special")
    expect(p.gear.mode==Mode.SKATE and p.gear.durability==[88,100,100] and not p.try_special(),"Sem troca nem gasto duplo durante lançamento")
    await wait(9)
    await photo("arremesso")
    await wait(15)
    await photo("aproximacao")
    await wait(18)
    expect(p.action_locked and not p.try_special() and not p.equip(Mode.BAT),"Combo rejeita outra ferramenta")
    await photo("combo")
    await wait(26)
    expect(seen==[State.THROW,State.SPECIAL_DASH,State.COMBO,State.MOVE],"Contato, aproximação e combo")
    expect(blows==[[6,false],[9,false],[12,false],[25,true]],"Três impactos e queda no último golpe " + str(blows))
    expect(not p.action_locked and lab.get_node("Contact").down > 0,"Recupera controle após derrubar")
    await photo("queda")
    var dropped := []
    for child in lab.get_children():
        if child.scene_file_path=="res://scenes/combat/loot.tscn" and child.refresh<=0.0:
            dropped.append(child.kind)
    expect(dropped.has("special") and dropped.has("repair"),"Alvo solta os dois itens de teste")
    expect(p.gear.durability[0]==88,"Sucata só repara ao recolher")
    await tap(&"move_right",32)
    expect(p.gear.durability[0]==100 and p.gear.special==100,"Coleta de sucata e especial no chão")
    await setup(240)
    await tap(&"special")
    await wait(70)
    expect(seen.has(State.SPECIAL_DASH) and blows.size()==3 and blows.back()[1],"Esquiva confirma alvo móvel")
    await setup(240)
    lab.get_node("Dodge").retreat_speed=480
    await tap(&"special")
    await wait(45)
    expect(seen==[State.THROW,State.MOVE] and p.position.x==240,"Esquiva inalcançável evita dash")
    await setup(1440,-1)
    await tap(&"special")
    await wait(70)
    expect(seen.has(State.COMBO) and blows.size()==3 and p.position.x>1250,"Recuo e combo para a esquerda")
    await setup(90,-1)
    await tap(&"special")
    await wait(56)
    expect(seen==[State.THROW,State.MOVE] and is_equal_approx(p.position.x,90),"Parede cancela sem dash")
    await setup(90)
    p.throw_range=48
    await tap(&"special")
    await wait(50)
    expect(seen==[State.THROW,State.MOVE] and blows.is_empty(),"Alcance insuficiente")
    await setup(90)
    p.contact_window=0.04
    await tap(&"special")
    await wait(40)
    expect(seen==[State.THROW,State.MOVE] and p.position.x==90,"Janela expira sem avançar")
    await setup(90)
    p.approach_time=0.04
    await tap(&"special")
    await wait(40)
    expect(seen==[State.THROW,State.MOVE] and p.position.x==90,"Alvo fora do alcance de aproximação")
    await setup(90)
    await tap(&"special")
    await wait(24)
    lab.get_node("Contact").queue_free()
    await wait(45)
    expect(not p.action_locked and not seen.has(State.COMBO),"Alvo removido solta o canal de ação")
    await setup(90)
    await tap(&"special")
    await wait(10)
    p.take_damage(10)
    await wait(55)
    expect(not seen.has(State.SPECIAL_DASH) and blows.is_empty() and not p.action_locked,"Dano cancela o projétil")
    await setup(190)
    await tap(&"punch")
    await wait(16)
    await tap(&"kick")
    await wait(20)
    expect(blows==[[12,false],[18,false]],"Um contato por soco e chute")
    await tap(&"equip_bat")
    await tap(&"special")
    await wait(31)
    expect(blows.back()==[40,true] and p.gear.durability[Mode.BAT]==90,"Taco derruba e desgasta")
    await setup(128)
    await tap(&"equip_yoyo")
    await tap(&"special")
    await wait(11)
    await photo("ioio")
    await wait(22)
    expect(blows==[[24,false]] and p.gear.durability==[100,92,100],"Io-iô só acerta uma vez na ida e volta")
    p.gear.durability[Mode.YOYO]=1
    await tap(&"special")
    await wait(36)
    expect(p.gear.durability[Mode.YOYO]==0 and not p.try_special(),"Quebra bloqueia o especial")
    expect(p.collect_item(&"repair") and p.gear.durability[Mode.YOYO]==40,"Reparo recupera ferramenta quebrada")
    p.gear.special=0
    expect(not p.try_special() and p.gear.durability[Mode.YOYO]==40,"Sem energia não consome durabilidade")
    p.gear.durability[Mode.SKATE]=0
    await tap(&"equip_skate")
    await tap(&"ride")
    expect(p.state==State.MOVE and not p.try_special(),"Skate quebrado bloqueia montaria e arremesso")
    p.gear.stamina=20
    expect(p.collect_item(&"stamina") and p.gear.stamina==65,"Raio restaura 45 de estamina")
    p.apply_repair(Mode.SKATE,200)
    expect(p.gear.durability==[100,40,100],"Reparo individual limitado ao máximo")
    await setup(92)
    await tap(&"ride")
    await tap(&"move_right",40)
    expect(seen.has(State.KNOCKDOWN) and p.gear.hp==84,"Colisão montado com alvo causa queda")
    await photo("tombo")
    await wait(45)
    expect(not p.action_locked and p.collect_item(&"life") and p.gear.hp==100,"Recupera controle e recebe cura")
    await setup(412)
    await tap(&"ride")
    await tap(&"move_right",27)
    expect(seen.has(State.KNOCKDOWN),"Queda de skate ao bater no duto")
    await setup(90)
    await tap(&"ride")
    await tap(&"kick")
    await wait(15)
    expect(p.state==State.AIR_KICK and not p.is_on_floor() and is_instance_valid(p.sliding_board) and p.sliding_board.position.x>p.position.x+25,"Prancha desliza à frente do chute no ar")
    await photo("chute")
    await wait(38)
    expect(blows==[[10,false]] and not p.action_locked,"Prancha atinge o alvo e libera o canal")
    await setup(164)
    await tap(&"ride")
    await tap(&"kick")
    await wait(36)
    expect(blows==[[10,false],[24,true]] and not p.action_locked,"Chute em arco baixo derruba após contato da prancha " + str(blows))
    await setup(450)
    Input.action_press(&"down")
    await wait(3)
    expect(p.state==State.CROUCH and p.capsule.shape.height==29 and p.capsule.scale==Vector2.ONE,"Agachar troca altura sem escala")
    Input.action_press(&"move_right")
    await wait(45)
    Input.action_release(&"down")
    await wait(6)
    expect(p.state==State.CROUCH and p.position.x>490,"Cabeça sob teto impede levantar")
    await photo("duto")
    await wait(62)
    Input.action_release(&"move_right")
    expect(p.state==State.MOVE and p.capsule.shape.height==40 and p.position.x>574,"Volta à altura normal fora do duto")
    await setup(659)
    expect(p.ladder!=null and p.state==State.MOVE,"Escada não captura automaticamente")
    await tap(&"up",30)
    expect(p.state==State.CLIMB and p.position.y<205,"Sobe escada")
    await photo("escada")
    await tap(&"up",42)
    await wait(4)
    expect(p.state==State.MOVE and p.is_on_floor() and absf(p.position.y-144)<1,"Desembarca no patamar")
    await tap(&"down",74)
    await wait(4)
    expect(p.is_on_floor() and absf(p.position.y-240)<1,"Desce escada")
    await tap(&"up",70)
    await tap(&"move_right",40)
    expect(p.has_red_jacket and p.gear.hp==130 and p.gear.max_hp==130 and not p.collect_item(&"red_jacket"),"Jaqueta única aumenta HP máximo")
    await photo("jaqueta")
    p.take_damage(16)
    expect(p.gear.hp==118,"Jaqueta reduz dano em 25%")
    await setup(855)
    await tap(&"move_right",65)
    expect(p.state==State.SWIM and not p.is_on_floor(),"Entra e flutua")
    await tap(&"down",40)
    expect(p.oxygen < p.oxygen_seconds and p.position.y>283,"Mergulho consome oxigênio")
    await photo("agua")
    await wait(78)
    expect(p.oxygen>=p.oxygen_seconds-.1,"Respira na superfície")
    await tap(&"move_right",95)
    Input.action_press(&"move_right")
    await tap(&"jump")
    await wait(39)
    Input.action_release(&"move_right")
    expect(p.is_on_floor() and p.position.x>1128 and p.state==State.MOVE,"Salta para a margem oposta")
    await setup(855)
    p.oxygen_seconds=0.7
    p.oxygen=0.7
    await tap(&"move_right",54)
    var safe: Vector2 = p.last_safe
    await tap(&"down",77)
    expect(p.state==State.DROWN and not p.try_special(),"Afogamento bloqueia ações")
    await wait(57)
    expect(spawns==[safe] and p.state==State.MOVE and p.position.distance_to(safe)<1 and safe.x<884,"Retorna ao último apoio seguro")
    expect(p.gear.durability==[100,100,100] and p.oxygen==p.oxygen_seconds,"Respawn renova oxigênio")
    await setup(90)
    await tap(&"move_right",28)
    await tap(&"jump")
    await wait(4)
    await tap(&"jump")
    await wait(3)
    expect(p.air_jumps_left==0 and p.velocity.y<0,"Duplo do Player base no treino")
    await tap(&"dash")
    await wait(3)
    expect(p.dash_left>0.0 and p.capsule.global_scale==Vector2.ONE,"Dash da base em voo sem deformar colisão")
    lab.free()
    print("Fim combate | testes=",count," falhas=",failed)
    quit(1 if failed else 0)
