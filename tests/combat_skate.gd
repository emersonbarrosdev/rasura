extends SceneTree
const Lab := preload("res://scenes/combat_skate.tscn")
const State := preload("res://scripts/combat/state_machine.gd").State
const Mode := preload("res://scripts/combat/loadout.gd").Mode
var lab: Node2D
var player
var dummy
var errors := 0
var count := 0
var changes := []
var hits := []
var photo := "--foto" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless"

func _initialize() -> void:
    run.call_deferred()

func wait(n: int) -> void:
    for i in n: await physics_frame

func tap(key: StringName, ticks := 2) -> void:
    Input.action_press(key)
    await wait(ticks)
    Input.action_release(key)

func check(ok: bool, label: String) -> void:
    count += 1
    if ok:
        print("OK ",label)
    else:
        errors+=1
        print("FALHA ",label," x=",player.position," estado=",changes," danos=",hits," dur=",player.gear.durability)

func capture(label: String) -> void:
    if not photo: return
    await RenderingServer.frame_post_draw
    var path := "res://build/qa/skate/"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path))
    root.get_texture().get_image().save_png(path+label+".png")

func fresh(x:=164.0,dir:=1) -> void:
    if lab: lab.free()
    hits.clear()
    changes.clear()
    lab = Lab.instantiate()
    player = lab.get_node("Player")
    dummy = lab.get_node("Dummy")
    player.position.x=x
    player.facing=dir
    player.action_changed.connect(func(action): changes.append(action))
    dummy.struck.connect(func(damage,ko): hits.append([damage,ko]))
    root.add_child(lab)
    await wait(4)

func run() -> void:
    await fresh()
    check(player is CharacterBody2D and dummy is CharacterBody2D and get_nodes_in_group("enemies").size()==1,"Um único alvo na sala")
    check(dummy.collision_layer==0 and dummy.get_node("Hurtbox").collision_layer==4,"Hurtbox separada do corpo físico")
    check(player.gear.durability[0]==30 and player.gear.special==100 and not player.equip(Mode.YOYO),"Dois lançamentos, modo skate exclusivo")
    var valid := true
    var n := 0
    var bank: SpriteFrames = player.visual.sprite.sprite_frames
    for clip in [&"skate_throw",&"skate_ride",&"skate_flip",&"special_combo",&"bail"]:
        for i in bank.get_frame_count(clip):
            var tex := bank.get_frame_texture(clip,i) as AtlasTexture
            valid = valid and tex.atlas.resource_path.contains("/sprites/player/") and tex.get_size()==Vector2(192,104)
            n+=1
    check(n==40 and valid and bank==load("res://art/sprites/player/player_sheets.tres"),"40 quadros de skate e combo das folhas compartilhadas")
    await capture("inicio")
    await tap(&"special")
    check(player.action_locked and player.gear.durability[0]==15 and player.gear.special==65,"Consome 15 de durabilidade e 35 de energia")
    await tap(&"equip_bat")
    await tap(&"special")
    check(player.gear.mode==Mode.SKATE and player.gear.durability[0]==15,"Ignora sobreposição de ferramenta e especial")
    await wait(9)
    await capture("lancamento")
    await wait(18)
    await capture("dash")
    await wait(15)
    await capture("giro")
    check(absf(dummy.position.x-player.position.x)>20,"Separação das silhuetas no giro")
    await wait(11)
    await capture("final")
    await wait(20)
    check(changes==[State.THROW,State.SPECIAL_DASH,State.COMBO,State.MOVE] and not player.action_locked,"Contato dispara aproximação, giro e liberação")
    check(hits==[[6,false],[9,false],[12,false],[25,true]] and dummy.down>0,"Dano em quatro instantes, sem duplicações")
    check(player.gear.durability[0]==15 and not lab.has_node("Loot"),"Nenhuma reparação automática")
    await tap(&"move_left",3)
    await wait(5)
    var x: float = player.position.x
    changes.clear()
    await tap(&"special")
    await wait(40)
    check(changes==[State.THROW,State.MOVE] and player.position.x==x,"Erro de direção não desloca")
    check(player.gear.durability[0]==0 and player.gear.special>=35 and not player.try_special(),"Quebra bloqueia com energia suficiente")
    await tap(&"ride")
    check(player.state==State.MOVE and not player.action_locked,"Não monta sem prancha")
    await capture("quebra")
    await tap(&"move_left",76)
    await wait(5)
    check(player.gear.durability[0]==40,"Chave restaura 40 por contato")
    check(player.try_special(),"Reparo libera especial")
    await fresh()
    dummy.get_node("Hurtbox").collision_layer=0
    await wait(2)
    await tap(&"special")
    await wait(48)
    check(changes==[State.THROW,State.MOVE] and hits.is_empty(),"Corpo sem hurtbox não ativa dash")
    await fresh()
    var key := InputEventKey.new()
    key.keycode = KEY_V
    key.pressed=true
    lab._unhandled_key_input(key)
    await tap(&"special")
    await wait(48)
    check(dummy.evading and changes==[State.THROW,State.MOVE] and hits.is_empty() and player.position.x==164,"Esquiva cancela sem aproximação")
    await capture("esquiva")
    await fresh(440,-1)
    await tap(&"special")
    await wait(80)
    check(changes.has(State.COMBO) and hits.size()==4,"Espelhamento do especial")
    await fresh(38)
    await tap(&"special")
    await wait(45)
    check(not changes.has(State.SPECIAL_DASH) and not player.action_locked,"Fora de alcance cancela")
    await fresh()
    await tap(&"ride")
    check(player.sprite.animation==&"skate_mount" and player.sprite.is_playing(),"Montagem antecede o apoio")
    await wait(16)
    check(player.visual.sprite.animation==&"skate_ride" and player.sprite.speed_scale==0.0,"Base parada sobre o skate")
    Input.action_press(&"move_right")
    await wait(16)
    await capture("remada")
    check(player.visual.sprite.animation==&"skate_ride" and player.sprite.speed_scale>0.0,"Impulso inicial com remada")
    await wait(25)
    Input.action_release(&"move_right")
    check(player.state==State.KNOCKDOWN and player.gear.hp==84,"Colisão com o alvo inicia tombo")
    await wait(7)
    await capture("tombo")
    check(not player.try_special(),"Tombo bloqueia o especial")
    await wait(33)
    check(not player.action_locked and player.is_on_floor(),"Controle volta após 0,6 s")
    await tap(&"move_left",96)
    check(player.gear.hp==100,"Coração cura o dano de impacto")
    await fresh(20)
    await tap(&"ride")
    Input.action_press(&"move_right")
    await wait(47)
    check(player.visual.sprite.animation==&"skate_ride" and player.sprite.frame>0,"Alterna remada e embalo")
    await tap(&"jump")
    await wait(7)
    check(player.visual.sprite.animation==&"skate_flip" and not player.is_on_floor(),"Salto montado")
    await capture("ollie")
    var foot_y: float = player.position.y
    await tap(&"kick")
    check(is_instance_valid(player.sliding_board) and absf(player.sliding_board.position.y-foot_y)<10,"Prancha sai dos pés no ar")
    Input.action_release(&"move_right")
    await wait(7)
    check(player.state==State.AIR_KICK and is_instance_valid(player.sliding_board) and player.sliding_board.position.x>player.position.x,"Chute aéreo separa prancha")
    check(player.sliding_board.position.y>foot_y and player.sliding_board.position.y<203,"Trajetória de queda sem teleporte ao piso")
    await capture("chute")
    await wait(70)
    check(player.is_on_floor() and not player.action_locked and player.capsule.global_scale==Vector2.ONE,"Pivô, estado e escala após pouso")
    await fresh(50)
    await tap(&"ride")
    await tap(&"jump",14)
    await tap(&"kick")
    await wait(21)
    check(is_instance_valid(player.sliding_board) and absf(player.sliding_board.position.y-203)<0.2,"Rodas encontram o chão depois do lançamento")
    var deck_x: float = player.sliding_board.position.x
    await wait(5)
    check(player.sliding_board.position.x>deck_x+20 and absf(player.sliding_board.position.y-203)<0.2,"Continua deslizando no piso")
    lab.free()
    print("Fim skate | testes=",count," falhas=",errors)
    quit(1 if errors else 0)
