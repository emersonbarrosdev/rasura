extends "res://game/upgrade_manager.gd"
## Varia o conteúdo de pontos validados, sem mexer nas plataformas ou nos gatilhos.
const PONTOS := [[584,606,634,662],[1830,1870,1904,1944],[1060,1085,1110,1130]]
const PERFIS := [Vector2(194,0.19),Vector2(158,0.52)]
var fase
var distrito
var painel
var maquina
var habilitado := true
var gerador := RandomNumberGenerator.new()
var perfis_base: Array[Vector2] = []
var posicoes_base: Array[Vector2] = []
var concluidos := {}
var premios: Array[String] = []
var pendentes: Array[int] = []
var setor := 0
var fichas_ganhas := 0
var chefe_pago := false
var pagos: Array[CommonEnemy] = []
var sequencia := 0
var golpe_anterior := -1
var tempo_combo := 0.0

func instalar(f, d) -> void:
    fase = f
    distrito = d
    configurar(d.h)
    gerador.randomize()
    for item in f.pecas+f.curas: posicoes_base.append(item.position)
    for inimigo in f.encontros:
        perfis_base.append(Vector2(inimigo.chase_speed,inimigo.block_chance))
        inimigo.defeated.connect(_nocautear.bind(inimigo))
    player.loot_collected.connect(_fita)
    progresso.progress_changed.connect(_atualizar_posto)
    player.skate.emergency_used.connect(_reparo)
    player.alcance_maximo.connect(_eletricidade)
    player.contato_confirmado.connect(_soco)
    player.impacto_recebido.connect(_zerar_combo)
    upgrade_applied.connect(_escolheu)
    maquina = preload("res://game/fase_01/maquina.gd").new()
    maquina.name = "Fliperama"
    maquina.position = Vector2(109,132)
    f.add_child(maquina)
    painel = d.j.game_hud.upgrade_ui
    painel.instalar(self,d.j)
    if not progresso.leitura_ok: painel.avisar("ERRO AO LER PERFIL")
    iniciar()

func iniciar(retorno := false) -> void:
    var ativa: bool = habilitado and distrito.campanha
    nova_tentativa(ativa)
    player.nova_tentativa()
    for item in fase.get_tree().get_nodes_in_group("loot_skatista"): item.show()
    _zerar_combo()
    concluidos.clear()
    pendentes.clear()
    premios.clear()
    setor = 0
    fichas_ganhas = 0
    chefe_pago = false
    pagos.clear()
    maquina.visible = ativa
    for i in fase.encontros.size():
        var b = fase.encontros[i]
        var perfil: Vector2 = PERFIS[gerador.randi_range(0,1)] if ativa else perfis_base[i]
        b.chase_speed = perfil.x
        b.block_chance = perfil.y
    var itens: Array = fase.pecas+fase.curas
    for i in itens.size():
        var item = itens[i]
        item.reiniciar()
        item.position = posicoes_base[i]
        if ativa: item.position.x = PONTOS[i][gerador.randi_range(0,PONTOS[i].size()-1)]
    if not ativa: return
    premios.assign(["carta",_sortear(),"carta","carta"])
    if retorno:
        # Uma morte mantém o avanço físico. Nada de pagar de novo por salas limpas.
        if fase.encontro>0: concluidos[1] = true
        if distrito.marco.x>=1040: concluidos[2] = true
        if fase.encontro==3: concluidos[3] = true
        if fase.bancada.is_activated:
            # Uma nova tentativa no marco recebe uma oferta de preparação.
            completar(4)
            salvar_posto()

func _sortear() -> String:
    return ["vida","reparo","carta"][gerador.randi_range(0,2)]

func _nocautear(ponto: Vector2, inimigo: CommonEnemy) -> void:
    if not habilitado or not distrito.campanha or inimigo!=fase.oponente: return
    if inimigo in pagos: return
    pagos.append(inimigo)
    var valor := gerador.randi_range(1,2)
    if progresso.add_tokens(valor):
        fichas_ganhas += valor
        maquina.ficha(ponto,player,distrito.j.ar.reduzido)
        painel.avisar("+1 FICHA" if valor==1 else "+2 FICHAS")
    else: painel.avisar("ERRO AO SALVAR")

func _fita(_id: String) -> void:
    if not habilitado or not distrito.campanha: return
    fichas_ganhas += 3
    painel.avisar("FITA   +3 FICHAS")

func derrotar_chefe() -> void:
    if not habilitado or not distrito.campanha or chefe_pago: return
    if not progresso.add_tokens(10):
        painel.avisar("ERRO AO SALVAR")
        return
    chefe_pago = true
    fichas_ganhas += 10
    painel.avisar("+10 FICHAS")
    # Encerrar o checkpoint da luta vencida impede resgatar a mesma vitória ao reabrir.
    if not fase.arquivo.is_empty() and FileAccess.file_exists(fase.arquivo):
        if DirAccess.remove_absolute(ProjectSettings.globalize_path(fase.arquivo))!=OK:
            push_warning("Não foi possível encerrar a retomada da cisterna.")

func fim_da_tentativa(ganhou: bool) -> void:
    if encerrada or not habilitado or not distrito.campanha: return
    encerrada = true
    vitoria = ganhou
    distrito.j.mudar("fim")
    if not ganhou and fase.bancada.is_activated:
        # Ao sair do aplicativo na loja, retomar sem cartas da tentativa encerrada.
        salvar_posto()
    abrir_loja()

func sair_da_loja(recomecar: bool) -> void:
    if not visiting: return
    fechar()
    if not encerrada: return
    if recomecar or vitoria:
        distrito.recomecar()
    else:
        distrito.j.mudar("jogo")
        fase.voltar()

func _reparo() -> void:
    painel.avisar("SOS   /   %d RESTANTE(S)"%player.skate.emergency_repairs)
    if fase.bancada.is_activated: salvar_posto()

func completar(n: int) -> void:
    if not habilitado or not distrito.campanha or concluidos.has(n): return
    concluidos[n] = true
    pendentes.append(n)

func marcar_bancada() -> void:
    if not habilitado or not distrito.campanha: return
    # Uma carta no fim do Flamingo já vale como a escolha de preparação.
    if concluidos.has(3) and premios[2]=="carta":
        concluidos[4] = true
    else: completar(4)

func perto() -> bool:
    return habilitado and distrito.campanha and not distrito.cisterna and distrito.j.modo=="jogo" \
        and not fase.oponente and not distrito.roda.aberto and player.fim<=0 \
        and player.is_on_floor() and player.golpe<=0 and fase.sentido==0 \
        and player.position.distance_to(maquina.position)<57.0

func avancar() -> bool:
    if not habilitado: return false
    maquina.acender(perto(),distrito.j.hud.toque)
    if fase.encontro==1 and player.position.x>=1040 and player.is_on_floor():
        completar(2)
    if pendentes.is_empty() or fase.oponente or not player.is_on_floor() or player.golpe>0 \
            or player.ferida>0 or player.impulso>0 or fase.pendente or distrito.roda.aberto:
        return false
    setor = pendentes.pop_front()
    var premio := premios[setor-1]
    if premio=="vida" and player.heal(2):
        painel.avisar("CURA")
    elif premio=="reparo" and player.skate.repair(35):
        painel.avisar("REPARO")
    else:
        # Não sortear uma cura sem efeito. Evitar duas pausas entre a última luta e a porta.
        premios[setor-1] = "carta"
        if setor==3: pendentes.erase(4)
        offer_random_upgrades(3)
        if fase.bancada.is_activated: salvar_posto()
    return owns_pause

func _escolheu(id: String) -> void:
    for card in POOL:
        if card.id==id: painel.avisar(card.title.to_upper())
    if fase.bancada.is_activated: salvar_posto()

# A oficina também guarda a oferta aberta, para impedir um novo sorteio ao recarregar.
func escrever(cfg: ConfigFile) -> void:
    if not habilitado: return
    cfg.set_value("run","cartas",[] if encerrada else active_upgrades)
    cfg.set_value("run","reparos",progresso.meta_upgrades.emergency_repair if encerrada else player.skate.emergency_repairs)
    cfg.set_value("run","fichas",0 if encerrada else fichas_ganhas)
    cfg.set_value("run","oferta",choices.map(func(c): return c.id))
    cfg.set_value("run","aguarda",encerrada or not pendentes.is_empty() or not choices.is_empty())
    if encerrada:
        cfg.set_value("fase_01","vida",base.hp+progresso.meta_upgrades.bonus_hp)
        cfg.set_value("fase_01","meia",false)
    else: cfg.set_value("fase_01","vida",player.max_hp)

func _atualizar_posto() -> void:
    # Sair do jogo logo após comprar na derrota deve manter as novas cargas de SOS.
    if encerrada and not vitoria and fase.bancada.is_activated: salvar_posto()

func salvar_posto() -> void:
    if fase.arquivo.is_empty() or not habilitado: return
    var cfg := ConfigFile.new()
    if cfg.load(fase.arquivo)!=OK: return
    escrever(cfg)
    if cfg.save(fase.arquivo)!=OK: painel.avisar("ERRO AO SALVAR")

func retomar_posto(cfg: ConfigFile) -> void:
    if not habilitado: return
    iniciar()
    concluidos = {1:true,2:true,3:true,4:true}
    var ids = cfg.get_value("run","cartas",[])
    if ids is Array: restaurar(ids)
    # A oficina da versão anterior guardava apenas um booleano.
    var maximo: int = progresso.meta_upgrades.emergency_repair
    var anterior := maximo if cfg.get_value("run","sos",true)==true else 0
    player.skate.emergency_repairs = clampi(int(cfg.get_value("run","reparos",anterior)),0,maximo)
    fichas_ganhas = maxi(0,int(cfg.get_value("run","fichas",0)))
    if cfg.get_value("run","aguarda",true)!=true: return
    pendentes.append(4)
    var oferta = cfg.get_value("run","oferta",[])
    if oferta is Array:
        for id in oferta:
            for c in POOL:
                if c.id==id and not id in active_upgrades and not c in choices: choices.append(c)
        if choices.size()!=3: choices.clear()

func _zerar_combo() -> void:
    tempo_combo = 0
    sequencia = 0
    golpe_anterior = -1

func contar(dt: float) -> void:
    if sequencia==0: return
    tempo_combo -= dt
    if tempo_combo<=0: _zerar_combo()

func _soco() -> void:
    if not "glove_wave" in active_upgrades: return
    if player.attack!=&"punch":
        _zerar_combo()
        return
    if golpe_anterior==player.ataque_id: return
    if player.ataque_id!=golpe_anterior+1: sequencia = 0
    golpe_anterior = player.ataque_id
    tempo_combo = 1.0
    sequencia += 1
    if sequencia==3:
        sequencia = 0
        _onda(player.impacto,46,15,Color("ff5379"))

func _eletricidade(ponto: Vector2) -> void:
    if "yoyo_arc" in active_upgrades: _onda(ponto,38,12,Color("52ffe4"))

func _alcanca(r: Rect2, p: Vector2, raio: float) -> bool:
    if not r.has_area(): return false
    var q := p.clamp(r.position,r.end)
    if p.distance_squared_to(q)>raio*raio: return false
    var raio_piso := PhysicsRayQueryParameters2D.create(p,q,1)
    return player.get_world_2d().direct_space_state.intersect_ray(raio_piso).is_empty()

func _onda(p: Vector2, raio: float, dano: int, cor: Color) -> void:
    maquina.onda(p,raio,cor,distrito.j.ar.reduzido or distrito.j.ar.sem_faiscas)
    var b = fase.oponente
    if b and b.vida>0 and _alcanca(b.caixa_corpo(),p,raio): b.take_damage(dano,p)
    var arena = distrito.cisterna
    if not arena: return
    for cria in arena.get_node("Bando").get_children():
        if not cria.abatida and _alcanca(cria.caixa(),p,raio):
            arena.derrotas_bando += 1
            cria.cair(arena.menor)
    if _alcanca(arena.chefe.caixa(),p,raio): arena.atingir(dano,p)
