extends SceneTree
## Exercita a rota que o executável abre, com o relógio de produção.
var j
var h
var d
var f
var erros := 0
var fotos := DisplayServer.get_name()!="headless" and OS.get_cmdline_user_args().has("--foto")

func _initialize() -> void:
    executar.call_deferred()

func ticks(n: int) -> void:
    for i in n: await physics_frame

func verificar(ok: bool, nome: String) -> void:
    print("OK | " if ok else "FALHA | ",nome," ",h.position)
    if not ok: erros+=1

func foto(nome: String) -> void:
    if not fotos: return
    await RenderingServer.frame_post_draw
    verificar(root.get_texture().get_image().save_png("res://build/qa/setor_"+nome+".png")==OK,nome)

func andar(x: float, limite := 210) -> void:
    Input.action_press("move_right")
    for n in limite:
        if h.position.x>=x: break
        await ticks(1)
    Input.action_release("move_right")
    await ticks(2)

func saltar(ate: float, correr := false) -> void:
    if correr: Input.action_press("run")
    Input.action_press("jump")
    Input.action_press("move_right")
    for n in 45:
        if h.position.x>=ate: Input.action_release("move_right")
        if n>4 and h.is_on_floor(): break
        await ticks(1)
    for comando in ["move_right","run","jump"]: Input.action_release(comando)
    await ticks(3)

func lutar(i: int) -> void:
    h.equip(h.Mode.YOYO if i==2 else h.Mode.BAT)
    for n in 320:
        var b = f.oponente
        if f.encontro>i: break
        if not b or b.vida>0:
            var dx: float = b.position.x-h.position.x if b else 500.0
            if dx>((105 if i==2 else 47) if h.gear.special>=25 else 31): Input.action_press("move_right")
            else:
                Input.action_release("move_right")
                if h.can_start_action() and h.ferida<=0.5 and n%2==0:
                    Input.action_press("special" if h.gear.special>=25 else "punch")
        else: Input.action_release("move_right")
        await ticks(1)
        Input.action_release("special")
        Input.action_release("punch")
    Input.action_release("special")
    Input.action_release("move_right")
    verificar(f.encontro==i+1,"Encontro %d concluído com o skatista"%(i+1))

func percurso() -> void:
    verificar(d.campanha and h.is_on_floor() and h.last_safe_position.x==64,"Entrada oficial sobre o cais")
    await foto("cais")
    for inimigo in f.encontros:
        inimigo.health_drop_chance = 1.0
        inimigo.decisoes.seed = 1987
    await lutar(0)
    verificar(not f.curativos.is_empty(),"Curativo do inimigo isolado")
    if f.encontro!=1: return
    h.skate.spend(40)
    await andar(692)
    verificar(h.skate.current_durability==85,"Peça no fim da reta")
    await foto("trilhos")
    await saltar(775)
    verificar(f.plataforma.ativa and h.is_on_floor() and absf(h.position.y-115)<1,"Salto do cais para a primeira chapa")
    await process_frame
    var inicial: float = h.position.x-f.plataforma.position.x
    var erro := 0.0
    for n in 90:
        await ticks(1)
        await process_frame
        erro=maxf(erro,absf(h.position.x-f.plataforma.position.x-inicial))
        if f.plataforma.position.x>=847: break
    verificar(erro<0.5 and h.last_safe_position.x<=692,"Transporte sem escorregar, erro %.3f"%erro)
    await foto("chapa")
    await saltar(950,true)
    verificar(h.is_on_floor() and absf(h.position.y-f.segunda.position.y)<0.5,"Transferência para a segunda chapa")
    await andar(958)
    await saltar(1066,true)
    verificar(h.is_on_floor() and h.position.x>1040,"Pouso na outra margem")
    if h.position.x<1040: return
    verificar(not f.fita.consumido,"Saltar por baixo preserva o desvio")
    await andar(1133)
    await foto("espinhos")
    await saltar(1226,true)
    await andar(1255)
    await saltar(1338)
    verificar(h.is_on_floor() and absf(h.position.y-88)<1,"Espinho e subida sobre o degrau")
    await lutar(1)
    if f.encontro!=2: return
    await andar(1722)
    await saltar(1812,true)
    await andar(1940)
    await foto("flamingo")
    await lutar(2)
    if f.encontro!=3: return
    verificar(not f.curativos.is_empty(),"Inimigos do terceiro setor também podem deixar cura")
    h.vida = 2
    h.skate.spend(70)
    await andar(2336)
    await saltar(2456,true)
    await andar(2604,68)
    verificar(not f.bancada.is_activated and not d.cisterna and h.position.x<=2588,"Saltar sobre a bancada mantém a porta fechada")
    await foto("porta")
    Input.action_press("move_left")
    for n in 92:
        if h.position.x<2355: break
        await ticks(1)
    Input.action_release("move_left")
    await andar(2392)
    verificar(f.bancada.is_activated and h.vida==4 and h.skate.current_durability==100 and d.marco==f.bancada.global_position,"Bancada repara, cura e fixa a retomada")
    await foto("oficina")
    await andar(2610)
    Input.action_press("move_right")
    await ticks(8)
    Input.action_release("move_right")
    await ticks(28)
    verificar(d.cisterna!=null and not d.treino_vespera and d.feedback.barra.visible,"Entrada da campanha na arena fechada")
    if not d.cisterna: return
    var audio = root.get_node("AudioManager")
    verificar(audio._active_music_player.stream==audio.boss_music,"Porta da cisterna troca o tema do cais pelo de Véspera")
    await foto("arena")
    var chefe=d.cisterna.chefe
    chefe.take_damage(30)
    verificar(d.feedback.barra.hp_bar.value==chefe.max_hp-30,"Barra ligada ao AgileBoss")
    h.protecao=0
    h.ferir(false,4)
    await ticks(62)
    verificar(paused and f.tentativa.visiting and not f.tentativa.vitoria,"Loja entre a morte e o retorno à oficina")
    f.tentativa.sair_da_loja(false)
    await ticks(10)
    verificar(audio._active_music_player.stream==audio.stage_music,"Retorno à bancada recupera a trilha da fase")
    verificar(not d.cisterna and h.is_on_floor() and absf(h.position.x-2385)<1 and not d.feedback.barra.visible,"Morte na arena retorna à bancada")
    await andar(2610)
    Input.action_press("move_right")
    await ticks(7)
    Input.action_release("move_right")
    await ticks(28)
    if d.cisterna:
        var saldo: int = f.tentativa.progresso.tokens
        d.cisterna.chefe.take_damage(999)
        d.cisterna.chefe.take_damage(999)
        await ticks(132)
        verificar(f.tentativa.progresso.tokens==saldo+10,"Apenas dez fichas por chefe")
        verificar(paused and f.tentativa.vitoria and f.tentativa.visiting,"Loja de vitória após o último quadro")
        await foto("vitoria")
    verificar(audio._active_music_player.stream==audio.victory_music,"Vitória seleciona a fanfarra")
    verificar(j.modo=="fim" and not d.feedback.barra.visible,"Vitória conclui a fase")
    var painel = f.tentativa.painel
    var antes: int = f.tentativa.progresso.tokens
    painel.cards[2].pressed.emit()
    verificar(f.tentativa.progresso.tokens==antes-4 and paused,"Comprar reparo na loja da vitória")
    painel.acoes[0].pressed.emit()
    await ticks(8)
    verificar(h.skate.emergency_repairs==1 and not paused,"Reinício aplica o reparo comprado na vitória")
    verificar(d.campanha and not d.cisterna and not f.bancada.ativa and f.encontro==0,"Nova partida limpa a arena")

func isolar(x: float, y: float, indice: int) -> void:
    d.recomecar()
    f.encontro = indice
    h.reiniciar(Vector2(x,y))
    await ticks(5)

func verificar_retorno() -> void:
    await isolar(664,132,1)
    h.energia=2
    Input.action_press("move_right")
    for n in 52:
        if f.sentido!=0: break
        await ticks(1)
    Input.action_release("move_right")
    var destino: Vector2 = h.last_safe_position
    verificar(f.sentido==1 and destino.x<=692 and destino.x>688 and h.velocity.is_zero_approx(),"Apoio recuado da borda e queda congelada")
    j.mudar("pausa")
    var tempo: float = f.abismo.tempo
    await ticks(17)
    verificar(f.abismo.tempo==tempo and h.vida==4,"Pausa suspende retorno")
    j.mudar("jogo")
    var atraso := 0
    while f.sentido==1 and atraso<30:
        atraso+=1
        await ticks(1)
    verificar(atraso in [14,15] and h.velocity.is_zero_approx() and h.position.distance_to(destino+Vector2.UP*8)<0.1,"0,25 s de espera e retorno 8 px acima do piso")
    await ticks(28)
    verificar(h.vida==3 and h.energia==2 and h.is_on_floor() and h.position.distance_to(destino)<0.15,"Queda custa um ponto e preserva a energia")
    Input.action_press("move_right")
    await ticks(12)
    verificar(not h.is_on_floor() and h.borda>0,"Tolerância de salto na borda do cais")
    Input.action_press("jump")
    await ticks(3)
    Input.action_release("jump")
    Input.action_release("move_right")
    verificar(h.velocity.y<0 and h.saltos==1,"Salto tardio mantém o segundo impulso")
    await isolar(687,132,1)
    h.vida=1
    var anterior: int=d.mortes
    Input.action_press("move_right")
    await ticks(29)
    Input.action_release("move_right")
    await ticks(91)
    verificar(d.mortes==anterior+1 and h.fim<=0 and f.tentativa.visiting,"Último ponto segue uma única morte")
    f.tentativa.sair_da_loja(true)

func verificar_perigos() -> void:
    await isolar(1128,118,1)
    h.protecao=0
    Input.action_press("ride")
    await ticks(1)
    Input.action_release("ride")
    Input.action_press("move_right")
    for n in 65:
        if h.vida<4: break
        await ticks(1)
    Input.action_release("move_right")
    verificar(h.vida==3 and h.skate.current_durability==85 and h.velocity.x<0 and h.velocity.y<0,"Espinho empurra e cobra 15 só do skate montado")
    verificar(not f.espinhos.inseguro(h.last_safe_position),"Sem respawn em espinhos")
    h.position=f.espinhos.position
    await ticks(6)
    verificar(h.vida==3 and h.skate.current_durability==85,"I-frames preservam vida e skate")
    await isolar(1817,118,2)
    h.protecao=0
    Input.action_press("move_left")
    for n in 40:
        if h.vida<4: break
        await ticks(1)
    Input.action_release("move_left")
    verificar(h.vida==3 and h.skate.current_durability==100 and h.velocity.x>0 and not f.pontas.inseguro(h.last_safe_position),"Segunda fileira a pé, sem desgaste")
    verificar(f.bancada.particles.one_shot and f.bancada.status_light.color==f.bancada.espera,"Bancada sinaliza o estado de espera")

func verificar_fisica() -> void:
    await isolar(693,132,1)
    for area in [f.espinhos,f.pontas,f.abismo,f.bancada,f.plataforma.get_node("PlayerDetector"),f.segunda.get_node("PlayerDetector")]:
        verificar(area.collision_mask==2 and area.collision_layer==0,"Sensor isolado "+str(area.name))
    verificar(h.collision_layer==2 and h.collision_mask==1 and f.plataforma.collision_layer==1 and f.segunda.collision_layer==1,"Contatos reais entre jogador e chapas")
    var p = f.plataforma
    var b := preload("res://game/fase_01/common_enemy.tscn").instantiate() as CharacterBody2D
    b.position=p.position+Vector2.UP*27
    d.add_child(b)
    var tiro = preload("res://game/vespera/boss_projectile.tscn").instantiate()
    d.add_child(tiro)
    tiro.disparar(p.position+Vector2.UP*16,Vector2.DOWN*360,Color.WHITE)
    await ticks(2)
    verificar(b.test_move(b.global_transform,Vector2.DOWN*36) and not p.ativa,"Apoio colide com o inimigo sem acionar transporte")
    tiro.avancar(0.08,true)
    verificar(tiro.is_queued_for_deletion(),"Tiro rápido interceptado pela chapa")
    b.queue_free()
    for x in [680,688,696]:
        await isolar(x,132,1)
        await saltar(772)
        verificar(h.is_on_floor() and absf(h.position.y-115.0)<0.3,"Salto sem corrida a partir de x=%d"%x)
    await isolar(930,98,1)
    Input.action_press("jump")
    await ticks(13)
    Input.action_release("jump")
    await ticks(2)
    Input.action_press("jump")
    await ticks(13)
    Input.action_release("jump")
    await ticks(25)
    verificar(h.is_on_floor() and f.fita.consumido and h.raros.tem(f.fita.loot_id),"Pouso alto concede a fita")
    await ticks(15)
    verificar(h.raros.ids.count(f.fita.loot_id)==1,"Fita única")

func verificar_save() -> void:
    await isolar(2325,118,3)
    f.arquivo="user://ensaio_setores_%s.cfg"%OS.get_process_id()
    await andar(2390)
    verificar(f.bancada.is_activated and f.bancada.status_light.color==f.bancada.acesa and FileAccess.file_exists(f.arquivo),"Checkpoint escrito, luz ativa")
    d.praticar_vespera()
    await ticks(6)
    d.praticar(false)
    await ticks(5)
    verificar(FileAccess.file_exists(f.arquivo),"Voltar do treino preserva o checkpoint da campanha")
    var leu: bool=f.retomar()
    await ticks(6)
    verificar(leu and f.encontro==3 and h.position.distance_to(f.bancada.position)<0.25 and not f.oponente,"Retomada não recria as patrulhas")
    d.recomecar()
    await ticks(5)
    verificar(not FileAccess.file_exists(f.arquivo),"Recomeço limpa só a retomada do teste")
    f.arquivo=""

func _escolher(oferta: Array[Dictionary]) -> void:
    verificar(oferta.size()==3 and paused,"Pausa para escolher uma entre três cartas")
    for item in oferta:
        if item.id not in ["max_hp_up","skate_armor","skate_ceramic"]:
            f.tentativa.select_upgrade(item.id,h)
            return
    f.tentativa.select_upgrade(oferta[0].id,h)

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
    # A travessia usa a mesma semente para comparar os pousos a cada revisão.
    f.tentativa.gerador.seed = 1987
    f.tentativa.rng.seed = 2119
    f.tentativa.iniciar()
    f.tentativa.upgrades_offered.connect(_escolher,CONNECT_DEFERRED)
    await ticks(8)
    await percurso()
    await verificar_retorno()
    await verificar_perigos()
    await verificar_fisica()
    await verificar_save()
    print("Fim dos setores | falhas=",erros)
    current_scene.queue_free()
    await process_frame
    await create_timer(0.15,true,false,true).timeout
    quit(int(erros>0))
