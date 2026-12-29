extends SceneTree
## Compara o deslocamento projetado de pontos fixos nos três planos em produção.
var j
var d
var h
var f
var cam: DynamicCamera
var falhas := 0
var fotos := DisplayServer.get_name()!="headless" and OS.get_cmdline_user_args().has("--foto")

func _initialize() -> void:
    executar.call_deferred()

func check(ok: bool, msg: String) -> void:
    print("OK | " if ok else "FALHA | ",msg)
    if not ok: falhas+=1

func ticks(n: int) -> void:
    for i in n: await physics_frame

func foto(nome: String) -> void:
    if not fotos: return
    await RenderingServer.frame_post_draw
    check(root.get_texture().get_image().save_png("res://build/qa/camera_"+nome+".png")==OK,nome)

func ponto(n: Node2D) -> Vector2:
    return n.get_global_transform_with_canvas().origin

func margem(y: float) -> float:
    var area: Rect2 = j.janela.area
    return (area.end.y-j.janela.projetar(Vector2(0,y)).y)/area.size.y

func conferir_piso(nome: String, y: float) -> void:
    var faixa := margem(y)
    # Só a coordenada projetada conta, inclusive com recorte e zoom fracionário.
    check(faixa>=0.1499 and faixa<=0.2001 and cam.offset.y<0 and not cam.drag_vertical_enabled,
        "%s • %.2f%% abaixo do piso, offset %.2f"%[nome,faixa*100,cam.offset.y])

func perfis() -> void:
    for pos in [Vector2(694,132),Vector2(1090,118),Vector2(2090,118)]:
        h.reiniciar(pos)
        d.repor(pos)
        await ticks(5)
        conferir_piso("Percurso x=%d"%pos.x,pos.y)
        if pos.x==694: await foto("abismo")
    # Um alvo abaixo do piso, como numa queda, não pode arrastar o cais.
    var antes := cam.get_screen_center_position().y
    cam.position_smoothing_enabled=false
    cam.global_position.y+=180.0
    cam.force_update_scroll()
    var baixo := cam.get_screen_center_position().y
    check(cam.limit_enabled and baixo>=antes-0.01 and baixo<=antes+1.0,
        "Limite inferior efetivo • desvio %.2f px"%(baixo-antes))
    d.repor(h.position)

func percurso() -> void:
    conferir_piso("Partida",132.0)
    var fundo = f.get_node("Paisagem")
    check(cam.drag_horizontal_enabled and cam.position_smoothing_enabled and cam.position_smoothing_speed==7.0,"Arrasto horizontal com suavização nativa")
    var camadas := [fundo.mar,fundo.predios,fundo.rua]
    var fatores := [Vector2(0.15,0.05),Vector2(0.45,0.25),Vector2(0.75,0.85)]
    var apoios := true
    for piso in f.get_node("Pisos").get_children():
        apoios = apoios and piso is TileMapLayer and piso.get_used_rect().size.y==1 and piso.collision_enabled
    check(apoios and not fundo.muros.collision_enabled and fundo.muros.get_used_rect().size.y==3,"Piso físico de uma fileira e muretas decorativas de até três")
    var antes := [ponto(fundo.mar),ponto(fundo.predios),ponto(fundo.rua)]
    var inicio := ponto(f)
    var prev := cam.get_screen_center_position()
    var maior := 0.0
    var recuo := 0.0
    var baixo := 1.0
    var alto := 0.0
    f.encontro=3
    Input.action_press("move_right")
    for i in 179:
        await ticks(1)
        var centro := cam.get_screen_center_position()
        maior = maxf(maior,centro.x-prev.x)
        recuo = maxf(recuo,prev.x-centro.x)
        prev=centro
        if i>=45 and i<69:
            var tex: Texture2D = h.sprite.sprite_frames.get_frame_texture(h.sprite.animation,h.sprite.frame)
            var pixels := tex.get_image().get_used_rect().size.y
            var proporcao: float = pixels*absf(h.sprite.global_scale.y)*cam.zoom.y/j.janela.area.size.y
            baixo=minf(baixo,proporcao)
            alto=maxf(alto,proporcao)
        if i==118:
            conferir_piso("Corrida",132.0)
            await foto("corrida")
    Input.action_release("move_right")
    check(baixo>=0.145 and alto<=0.155 and is_equal_approx(h.sprite.scale.y,0.5) and is_equal_approx(cam.zoom.y,0.76),"Altura do corpo na passada %.2f a %.2f por cento"%[baixo*100,alto*100])
    check(maior<4.0 and recuo<0.05,"Avanço contínuo na marcha. Maior passo %.2f, recuo %.2f"%[maior,recuo])
    check(prev.x-h.position.x>38 and prev.x-h.position.x<96,"Olhar à frente de %.1f px"%(prev.x-h.position.x))
    await ticks(68)
    var base := ponto(f)-inicio
    for i in 3:
        var camada: Parallax2D = camadas[i]
        var movido: Vector2 = ponto(camada)-antes[i]
        var fator := movido.x/base.x
        check(camada.scroll_scale==fatores[i] and absf(fator-fatores[i].x)<0.01,"%s desloca %.3f do chão"%[camada.name,fator])
    var apos := [ponto(fundo.mar),ponto(fundo.predios),ponto(fundo.rua)]
    var piso_antes := ponto(f)
    var centro_y := cam.get_screen_center_position().y
    Input.action_press("jump")
    await ticks(16)
    Input.action_release("jump")
    check(absf(cam.get_screen_center_position().y-centro_y)<0.5,"Salto simples mantém a linha do horizonte")
    await ticks(40)
    h.reiniciar(Vector2(918,37))
    await ticks(5)
    Input.action_press("jump")
    await ticks(15)
    Input.action_release("jump")
    await ticks(3)
    Input.action_press("jump")
    await ticks(12)
    Input.action_release("jump")
    var topo: float = j.janela.projetar(h.position-Vector2(0,46)).y
    check(topo>=0.0,"Boné no quadro no salto duplo da prateleira. Topo %.1f"%topo)
    var dy := ponto(f).y-piso_antes.y
    for i in 3:
        var y: float = ponto(camadas[i]).y-apos[i].y
        check(absf(dy)>10.0 and absf(y-dy*fatores[i].y)<0.1,"Paralaxe vertical de "+str(camadas[i].name))
    await foto("alto")
    await ticks(42)

func arena() -> void:
    d.recomecar()
    f.encontro=3
    f.bancada.marcar(true)
    h.reiniciar(Vector2(2622,118))
    Input.action_press("move_right")
    for i in 45:
        if d.cisterna: break
        await ticks(1)
    Input.action_release("move_right")
    check(d.cisterna!=null and cam._locked_to_arena,"Gatilho da porta aciona o modo de arena")
    if not d.cisterna: return
    var inicial := cam.zoom.x
    var ultimo := inicial
    var monotono := true
    var erro := 0.0
    var desvio := 0.0
    var margem_inicial := margem(d.cisterna.global_position.y)
    for i in 32:
        await ticks(1)
        monotono = monotono and cam.zoom.x<=ultimo+0.0001 and ultimo-cam.zoom.x<0.016
        ultimo=cam.zoom.x
        erro=maxf(erro,absf(cam.get_screen_center_position().x-d.cisterna.global_position.x))
        desvio=maxf(desvio,absf(margem(d.cisterna.global_position.y)-margem_inicial))
    check(monotono and ultimo<inicial-0.10 and j.janela.metade()>=330.9,"Abertura gradual de %.3f para %.3f antes do primeiro golpe"%[inicial,ultimo])
    check(erro<0.01 and not f.get_node("Paisagem").visible,"Centro da arena travado sem fachada urbana")
    conferir_piso("Véspera",d.cisterna.global_position.y)
    check(desvio<0.001,"Piso fixo durante a abertura • variação %.3f%%"%(desvio*100))
    await foto("arena")
    j.hud.toque=true
    j.janela.configurar(Rect2(16,6,352,204),Vector2(3,3))
    await ticks(3)
    check(j.janela.metade()>=330.9 and absf(cam.get_screen_center_position().x-d.cisterna.global_position.x)<0.01,"Arena completa com recorte de tela móvel")
    conferir_piso("Arena com recorte",d.cisterna.global_position.y)
    await foto("arena_toque")
    d.recomecar()
    await ticks(4)
    check(cam.zoom==cam.normal_zoom and not cam._locked_to_arena and cam.drag_horizontal_enabled and cam.position_smoothing_enabled and f.get_node("Paisagem").visible,"Retorno imediato ao cais restaura a câmera e o fundo")
    conferir_piso("Retorno com recorte",132.0)
    var stick: Control = j.game_hud.stick
    check(stick.modulate.a<0.4,"Analógico revela os pés na partida")
    await foto("cais_toque")
    Input.action_press("move_right")
    await ticks(26)
    Input.action_release("move_right")
    check(stick.modulate.a>0.95,"Analógico volta à opacidade normal após a saída")

func executar() -> void:
    if not OS.get_cmdline_user_args().has("--ensaio"):
        quit(1)
        return
    change_scene_to_file("res://scenes/levels/sete_pontes.tscn")
    await scene_changed
    j=current_scene
    h=j.heroi
    d=j.distrito
    f=d.fase
    cam=j.camera
    await ticks(6)
    await percurso()
    await perfis()
    await arena()
    print("Fim da câmera | falhas=",falhas)
    current_scene.queue_free()
    await process_frame
    await create_timer(0.15,true,false,true).timeout
    quit(int(falhas>0))
