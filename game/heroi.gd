extends "res://scripts/player_sheet_controller.gd"
## O cais agenda avancar() uma vez por passo. O corpo, os comandos, as poses
## e os projéteis pertencem à mesma cena usada no treino.

signal efeito(id: String)
signal morreu
signal reposicionado(ponto: Vector2)
const Ritmo87:=preload("res://game/ritmo_heroi.gd")
const Ajustes := preload("res://game/ajustes.gd")

const TROCA := 0.13
const ALCANCE_CORRENTE := 78.0
@export var urbano:=false
const ARSENAL:=preload("res://game/arsenal_87.gd")
var arsenal:ARSENAL
const SKATE_SYSTEM := preload("res://game/skateboard_system.gd")
var skate: SKATE_SYSTEM
var raros := preload("res://game/colecao_rara.gd").new()
signal item_raro(id: String)
signal health_changed(current_hp: int, max_hp: int)
signal loot_collected(loot_id: String)
signal equipment_changed(equipment_id: int)
const MAX_HP := 4
var max_hp := MAX_HP:
	set(value):
		max_hp = maxi(1,value)
		health_changed.emit(vida,max_hp)
signal contato_confirmado
const RODA := preload("res://game/weapon_wheel.gd")
const PREPARAR_IOIO := 0.083333
var mira_pendente := Vector2.ZERO
var mira_toque := Vector2.ZERO
var mira_travada := Vector2.RIGHT
var lancou_ioio := false

var flash := preload("res://game/vespera/hit_flash.gd").new()


var entrada_recente:=false
var dedos_em_uso:Dictionary={}
var piso_molhado:=false
var meia:=false:
	set(value):
		if meia == value: return
		meia = value
		health_changed.emit(vida,max_hp)
var pagina_87:=false
const Sombra87:=preload("res://game/sombra_87.gd")
var limite_queda:=226.0
var em_disparo:=false
var contato_sombra:=PackedVector2Array()
var passagem:=0.0
var faixa := 0.0
var deslocando_faixa := false
var rua := preload("res://game/rua.gd").new()

var corrente := false
var troca := 0.0
var solicitar_troca := false
var fila_ataque := 0.0
var fila_especial := 0.0
var sem_carga := 0.0
var alvo_preso := Vector2.ZERO
var vinculo := false
var freio := 0.0
var duracao_golpe := 0.30
var cfg := Ajustes.new()

var forma: CollisionShape2D
var agachado := false
var pouso := 0.0
var le_pulso := false
var fim := 0.0
var ferida := 0.0
var impacto := Vector2.ZERO
var animacao := ""
var ritmo := 0.0
var arranque := 0.0
var inspirar := 0.0
var dialogando := 0.0
var apoiar := 0.0
var vida := MAX_HP:
	set(value):
		if vida == value: return
		vida = value
		health_changed.emit(vida,max_hp)
var sentido := 1
var saltos := 0
var borda := 0.0
var fila := 0.0
var golpe := 0.0
var impulso := 0.0
var recarga := 0.0
var protecao := 0.0
var isolado := 0.0
var tempo := 0.0
var ataque_id := 0
var energia: int:
	get: return mini(3, floori(gear.special / gear.special_cost))
	set(valor): gear.special = 100.0 if valor >= 3 else maxf(0, valor * gear.special_cost)
var eco := false
var ancora := Vector2.ZERO
var engate := Vector2.ZERO
var balanco := 0.0
const DURACAO := 0.58
@onready var audio = get_node_or_null("/root/AudioManager")
var validar_piso: Callable
var piscar_espinho := false
var piscar_dano := false
signal impacto_recebido
var trocou_apoio := false
var last_safe_position := Vector2(64,160)
# Os percursos anteriores usam o mesmo ponto de retorno.
var seguro: Vector2:
	get: return last_safe_position
	set(ponto): last_safe_position = ponto

var cor_do_casaco: ShaderMaterial
var velocidade_skate: float
# Modificadores de campanha sobre os golpes do treino.
signal alcance_maximo(ponta: Vector2)
var taco_reforcado := false
var punhos_rapidos := false
var ioio_turbo := false
var ponto_maximo := false

func _ready() -> void:
	super()
	# A pausa, os impactos e o retorno da fase usam o relógio do distrito.
	set_physics_process(false)
	forma = capsule
	platform_on_leave = PLATFORM_ON_LEAVE_DO_NOTHING
	floor_snap_length = 5.0
	floor_constant_speed = true
	collision_mask = 1
	floor_probe.collision_mask = 1
	z_index = 5
	Ritmo87.aplicar(cfg)
	arsenal = ARSENAL.new()
	skate = $SkateboardSystem
	rua.skate = skate
	velocidade_skate = skate.speed_bonus
	add_child(arsenal)
	skate.skateboard_broken.connect(_quebrou_skate)
	equipment_changed.connect(_arma_da_fase)
	rua.equipar(self,rua.SKATE)

func _arma_da_fase(item: int) -> void:
	match item:
		rua.IOIO: gear.mode = Mode.YOYO
		rua.TACO: gear.mode = Mode.BAT
		_: gear.mode = Mode.SKATE

func equip(slot: Loadout.Mode) -> bool:
	if not can_start_action(): return false
	var item: int = [rua.SKATE,rua.IOIO,rua.TACO][slot]
	if not arsenal.disponivel(item): return false
	rua.equipar(self,item)
	return gear.mode == slot

func equipar_roda(indice: int, _nome: String) -> void:
	if indice >= 0 and indice < RODA.ARMAS.size() and can_start_action():
		rua.equipar(self,RODA.ARMAS[indice])

func _quebrou_skate() -> void:
	arsenal.anunciar("SKATE QUEBROU")
	gear.durability[Mode.SKATE] = 0

func try_special() -> bool:
	gear.durability[Mode.SKATE] = skate.current_durability
	if not super(): return false
	if gear.mode == Mode.SKATE:
		skate.spend(gear.costs[Mode.SKATE])
		gear.durability[Mode.SKATE] = skate.current_durability
	return true

func _apply_jacket() -> void:
	flash.limpar()
	super()
	cor_do_casaco = sprite.material
	# A campanha trabalha com segmentos. O bônus do treino equivale a um extra.
	max_hp += 1
	heal(1)

func collect_item(kind: StringName) -> bool:
	if kind == &"life":
		return heal(1)
	if kind == &"repair":
		return reparar_ferramentas(40)
	return super(kind)

func zona_dano() -> Rect2:
	return corpo().grow_individual(-2,-4,-2,-2)

func corpo() -> Rect2:
	var largura: float = capsule.shape.radius * 2
	var altura: float = capsule.shape.height
	return Rect2(global_position - Vector2(largura*0.5, altura),Vector2(largura,altura))

func posicionar_faixa(_valor: float, _piso := 0.0) -> void:
	faixa = 0
	deslocando_faixa = false

func observar_entrada(evento: InputEvent) -> void:
	idle_controller.observe(evento)
	if evento is InputEventScreenTouch:
		if evento.pressed: dedos_em_uso[evento.index] = true
		else: dedos_em_uso.erase(evento.index)

func congelar_visual(parado: bool, reduzido: bool) -> void:
	visual.process_mode = PROCESS_MODE_DISABLED if parado else PROCESS_MODE_INHERIT
	for emissor in [dust_particles, steps, bubbles, foam, fx_particles, trail]:
		emissor.visible = not reduzido
	for projetil in [cast, sliding_board]:
		if is_instance_valid(projetil):
			projetil.set_physics_process(not parado)

func limpar_visuais() -> void:
	idle_controller.reset_cycle()
	_cancel_projectiles()
	flash.limpar()
	dash_left = 0
	cooldown_left = 0
	dash_buffer_left = 0
	buffer_left = 0
	releasing_dash = false
	jumping = false
	coyote_left = 0
	pickup_left = 0
	_height(STAND_HEIGHT)
	visual.streaks.emitting = false
	for copia in trail.copies: copia.hide()
	_pose(&"idle")

func reiniciar(ponto: Vector2) -> void:
	piscar_dano = false
	piscar_espinho = false
	trocou_apoio = urbano
	limpar_visuais()
	posicionar_faixa(0.0)
	deslocando_faixa=false
	rua.interromper()
	fim = 0
	sem_carga = 0
	ferida = 0
	position = ponto
	reset_physics_interpolation()
	seguro = ponto
	reposicionado.emit(ponto)
	ritmo = 0
	em_disparo=false
	passagem=0.0
	arranque = 0
	inspirar = 0
	apoiar = 0
	dialogando = 0
	troca = 0
	freio = 0
	solicitar_troca = false
	fila_ataque = 0
	fila_especial = 0
	vinculo = false
	agachado = false
	pouso = 0
	velocity = Vector2.ZERO
	saltos = 0
	borda = 0
	fila = 0
	golpe = 0
	impulso = 0
	recarga = 0
	balanco = 0
	eco = false
	energia = 3
	last_safe = ponto
	last_support = ponto
	protecao = 0.8
	isolado=0

func aplicar_progressao() -> void:
	get_node("/root/SaveManager").apply_meta_bonuses_to_player(self)

func heal(amount: int) -> bool:
	if amount<=0 or vida<=0 or fim>0 or (vida>=max_hp and not meia): return false
	var metades := mini(max_hp*2,vida*2-int(meia)+amount*2)
	vida = ceili(metades*0.5)
	meia = metades%2!=0
	picked_up.emit(&"life")
	return true

func collect_exclusive_loot(loot_id: String) -> bool:
	if not urbano or fim>0 or vida<=0 or not raros.coletar(loot_id): return false
	arsenal.anunciar("FITA   /   RASTRO NEON")
	item_raro.emit(loot_id)
	loot_collected.emit(loot_id)
	picked_up.emit(&"fita")
	return true

func perder_metade() -> bool:
	if fim>0: return false
	if urbano: skate.take_wear(skate.impact_wear)
	if meia:
		if vida==1:
			ferir(true)
			return false
		vida-=1
	meia=not meia
	if urbano and audio: audio.play_sfx("player_hurt")
	else: efeito.emit("dano")
	return true

# Ponto único de entrada dos ataques com origem conhecida. A mesma proteção
# vale para golpe, projétil e ruptura, mesmo quando se sobrepõem.
func take_damage(damage: int, source_pos := Vector2.ZERO, desgaste := -1) -> bool:
	var antes:=vida
	ferir(false,damage,desgaste)
	if vida==antes: return false
	if fim<=0: velocity.x=127 if global_position.x>source_pos.x else -127
	return true

func mostrar_dano() -> void:
	if not urbano: return
	flash.piscar(sprite,Color(1.0,0.15,0.15,1.0),0.15)
	piscar_dano = true
	impacto_recebido.emit()

var credito_jaqueta := 0.0

func ferir(queda := false, dano := 1, desgaste := -1) -> void:
	if fim>0 or dano<=0: return
	if not queda and (protecao > 0 or impulso>0 or isolado>0): return
	if urbano and not queda: skate.take_wear(skate.impact_wear if desgaste<0 else desgaste)
	limpar_visuais()
	piscar_espinho = false
	# Acumule frações de proteção para não arredondar cada pancada de 1 a zero.
	if has_red_jacket and not queda:
		credito_jaqueta += dano*jacket_damage_reduction
		var defesa := floori(credito_jaqueta)
		credito_jaqueta -= defesa
		dano = maxi(0,dano-defesa)
	vida = maxi(0,vida-dano)
	if not queda or vida==0: mostrar_dano()
	if urbano:fila=0
	rua.interromper()
	fila_ataque = 0
	fila_especial = 0
	vinculo = false
	solicitar_troca = false
	if urbano and audio: audio.play_sfx("player_hurt")
	else: efeito.emit("dano")
	if vida == 0:
		fim = 0.78
		ferida = 0.38
		golpe = 0
		impulso = 0
		balanco = 0
		if queda: position = seguro
		velocity = Vector2.ZERO
		pose()
		return
	if queda:
		reiniciar(seguro)
		mostrar_dano()
	else:
		velocity = Vector2(-sentido*92,-98)
		golpe = 0
	ferida = 0.66
	protecao = 1.1
	pose()

func animar_morte(dt: float) -> void:
	fim = maxf(0,fim-dt)
	ferida = maxf(0,ferida-dt)
	if fim==0:
		meia=false
		vida = max_hp
		morreu.emit()
		return
	if not is_on_floor():
		velocity.y = minf(350,velocity.y+cfg.gravidade*dt)
		move_and_slide()
		if position.y>limite_queda-6: position = seguro
	pose()

# As cartas modificam os recursos do cais. O golpe conserva a janela
# da animação do treino e o impulso muda junto com o quadro de contato.
func _strike(clip: StringName, cost: int) -> void:
	super(clip,cost)
	if state == State.ATTACK:
		ataque_id += 1
		ponto_maximo = false

func _attack(delta: float) -> void:
	var taxa := 1.0
	if attack == &"yoyo_cast":
		taxa = 1.35 if ioio_turbo else 1.0
	elif attack == &"punch":
		taxa = 1.0 / 0.75 if punhos_rapidos else 1.0
	machine.elapsed += delta*(taxa-1.0)
	sprite.speed_scale = taxa
	if attack == &"yoyo_cast" and not ponto_maximo and machine.elapsed>=0.25:
		ponto_maximo = true
		alcance_maximo.emit(global_position+Vector2(facing*114,-23))
	super(delta)

func _hit(body: Node2D, amount: int, knock: bool) -> void:
	if attack == &"punch" and punhos_rapidos: amount += 4
	if attack == &"bat_swing" and taco_reforcado: amount = roundi(amount * 1.3)
	if attack == &"yoyo_cast" and ioio_turbo: amount += 5
	super(body,amount,knock)

func _ride(axis: float, delta: float) -> void:
	var treino := ride_speed
	ride_speed += skate.speed_bonus - velocidade_skate
	super(axis,delta)
	ride_speed = treino

func nova_tentativa() -> void:
	gear.durability = [100,100,100]
	gear.stamina = 100
	gear.special = 100
	credito_jaqueta = 0
	if has_red_jacket:
		flash.limpar()
		has_red_jacket = false
		jacket_overdrive_charges = 0
		if cor_do_casaco:
			var ligar := Callable(cor_do_casaco,"_sync").bind(sprite)
			if sprite.animation_changed.is_connected(ligar):
				sprite.animation_changed.disconnect(ligar)
		sprite.material = null
		cor_do_casaco = null

func _bail(_amount: int) -> void:
	if take_damage(1,global_position+Vector2(facing,0)) and fim <= 0:
		machine.change(State.KNOCKDOWN)
		_pose(&"sit_fall")

func pose() -> void:
	if fim > 0: _pose(&"death")
	elif state == State.MOVE and velocity.is_zero_approx() and not idle_controller.is_active(): _pose(&"idle")

func ler_combate() -> void:
	if arsenal.selecionando: return
	if Input.is_action_just_pressed("jump"): buffer_left = jump_buffer
	if Input.is_action_just_pressed("dash"): dash_buffer_left = 0.105

func registrar_impacto() -> void:
	contato_confirmado.emit()
	gear.special = minf(100,gear.special+14)

func _jump(in_air: bool) -> void:
	super(in_air)
	saltos = 2 if in_air else 1
	efeito.emit("duplo" if in_air else "pulo")

func avancar(dt: float) -> void:
	if arsenal.selecionando: return
	tempo += dt
	ferida = maxf(0,ferida-dt)
	protecao = maxf(0,protecao-dt)
	isolado = maxf(0,isolado-dt)
	troca = maxf(0,troca-dt)
	arsenal.restante = maxf(0,arsenal.restante-dt)
	gear.durability[Mode.SKATE] = skate.current_durability
	var chao := is_on_floor()
	if trocou_apoio: platform_floor_layers = 0
	_physics_process(dt)
	platform_floor_layers = 1
	trocou_apoio = false
	collision_mask = 1 if state == State.CLIMB or not is_instance_valid(ladder) else 1 | DECK
	sentido = facing
	borda = coyote_left
	agachado = state == State.CROUCH
	impulso = dash_left
	rua.montado = state == State.RIDE
	skate.is_equipped = rua.montado
	golpe = 0.1 if action_locked else 0.0
	eco = state in [State.COMBO, State.SPECIAL_DASH] or attack in [&"yoyo_cast",&"bat_swing"]
	if is_on_floor():
		saltos = 0
		if not chao: efeito.emit("pouso")
	# Só use a colisão que sustenta os pés neste passo físico.
	if validar_piso.is_valid() and is_on_floor() and not is_on_wall() and fim<=0:
		for i in get_slide_collision_count():
			var toque := get_slide_collision(i)
			if toque.get_normal().dot(Vector2.UP)>0.85 and validar_piso.call(global_position,toque.get_collider()):
				last_safe_position = global_position
				break
	if position.y > limite_queda: ferir(true)

func mira_arma() -> Vector2:
	var mira := Input.get_vector("aim_left","aim_right","aim_up","aim_down",0.0)
	if mira.length() >= 0.3: return mira
	if (corrente or arsenal.selecionando) and not mira_toque.is_zero_approx(): return mira_toque
	var direcional := Input.get_vector("esquerda","direita","alto_87","baixo_87",0.0)
	if Input.is_action_pressed("agachar"): direcional.y = 1
	return direcional.limit_length()

func ferramenta_gasta() -> bool:
	return gear.durability[Mode.BAT] < 100 or gear.durability[Mode.YOYO] < 100

func reparar_ferramentas(valor: int) -> bool:
	var gastas := ferramenta_gasta()
	var consertou := skate.repair(valor)
	if not gastas and not consertou: return false
	for item in [Mode.BAT,Mode.YOYO]:
		gear.repair(item,valor)
	gear.durability[Mode.SKATE] = skate.current_durability
	picked_up.emit(&"repair")
	return true
