extends "res://tests/stage_01.gd"

var effects := []

func _observe(effect: Node2D) -> void:
    effects.append(effect.pigment.to_html(false))
    verificar(effect.is_inside_tree() and effect.ground_mask == 1, "Tinta instalada")
    verificar(effect.get_viewport()==h.get_viewport(),"Tinta no mesmo espaço da câmera")
    var name_fx := ["nanquim","ocre","carmim"][effects.size()-1] as String
    await ticks(5)
    verificar(effect.ground.is_finite() and absf(effect.ground.y-effect.global_position.y-18.0)<2.0,"Marca no piso real")
    await foto(name_fx)
    await ticks(7)
    await foto(name_fx+"_queda")

func executar() -> void:
    if not OS.get_cmdline_user_args().has("--ensaio"):
        quit(1)
        return
    change_scene_to_file("res://scenes/levels/sete_pontes.tscn")
    await scene_changed
    j=current_scene
    d=j.distrito
    h=j.heroi
    f=d.fase
    f.tentativa.gerador.seed = 1987
    f.tentativa.rng.seed = 2119
    f.tentativa.iniciar()
    f.tentativa.upgrades_offered.connect(_escolher,CONNECT_DEFERRED)
    j.get_node("InkDeaths").ink_started.connect(_observe)
    await ticks(8)
    await percurso()
    verificar(effects==["12151c","b87a2c","8f2d38"],"Uma tinta por derrota %s"%[effects])
    verificar(Engine.time_scale==1.0,"Tempo preservado")
    print("Fim tinta | falhas=",erros)
    quit(int(erros>0))
