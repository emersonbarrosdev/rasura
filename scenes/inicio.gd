extends Node2D
## A campanha sempre entra com o skatista compartilhado do treino.
const linha_87 := true
@export var iniciar_cisterna := false
var distrito
const Vista := preload("res://game/ajustes.gd")
const Estacao := preload("res://game/estacao.gd")
const Heroi := preload("res://game/heroi.gd")
const Interface := preload("res://game/interface.gd")
const Atmosfera := preload("res://game/atmosfera.gd")
var ar := Atmosfera.new()
var mudo := OS.get_cmdline_user_args().has("--mudo")
var voz := ""
var balao_tempo := 0.0
const WAV := preload("res://game/som_wav.gd")
var chuva_som := AudioStreamPlayer.new()
var mapa := Estacao.new()
var heroi: Heroi
var camera: Camera2D
var janela := preload("res://game/janela.gd").new()
var hud := Interface.new()
var game_hud: GameHUD
var inimigos: Array[Node2D] = []
var modo := "jogo"
var sons := {}
const SOM_SKATE:={"junta":-22,"derrapar":-12,"remada":-9,"pop":-8,"trucks":-6}
var congelar := 0
var grava := DisplayServer.get_name()!="headless" and not OS.get_cmdline_user_args().has("--ensaio")


func _enter_tree() -> void:
	get_node("/root/SaveManager").load_data()

func _ready() -> void:
	get_window().title = "Rasura · Fase 01 · Sete Pontes"
	controles()
	var setores := $Setores
	game_hud = $GameHUD
	heroi = preload("res://game/jogador_87.tscn").instantiate() as Heroi
	hud.toque = game_hud.mobile()
	for id in ["pulo","duplo","barra","impacto","sinal","dano","abriu","chuva","passo","madeira"]:
		sons[id] = WAV.carregar(id,id=="chuva")
	if linha_87:
		for id in SOM_SKATE:sons[id]=WAV.carregar(id)
	add_child(chuva_som)
	if DisplayServer.get_name()!="headless" and sons.chuva:
		chuva_som.stream = sons.chuva
		chuva_som.volume_db = -28
		chuva_som.play()
	janela.jogo=self
	add_child(janela)
	janela.add_child(mapa)
	AudioServer.set_bus_mute(0,mudo)
	ar.jogo = self
	janela.add_child(ar)
	janela.add_child(heroi)
	heroi.efeito.connect(tocar)
	heroi.morreu.connect(morte)
	heroi.reposicionado.connect(repor_vista)
	camera = preload("res://game/dynamic_camera.gd").new()
	camera.name = "DynamicCamera"
	camera.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	janela.add_child(camera)
	var tela := CanvasLayer.new()
	add_child(tela)
	hud.jogo = self
	tela.add_child(hud)
	distrito = preload("res://game/linha.gd").new()
	remove_child(setores)
	distrito.fase = setores
	distrito.j = self
	janela.add_child(distrito)
	Input.joy_connection_changed.connect(_controle)

func controles() -> void:
	# O jogador instala os golpes e equipamentos. Aqui ficam os atalhos da fase.
	var teclas := {"chat":[KEY_T],"esquerda":[KEY_A,KEY_LEFT],"direita":[KEY_D,KEY_RIGHT],
		"usar":[KEY_E,KEY_ENTER],"pausar":[KEY_ESCAPE,KEY_P],"alto_87":[KEY_W,KEY_UP],
		"baixo_87":[KEY_S,KEY_DOWN],"agachar":[KEY_S,KEY_DOWN],"correr":[KEY_SHIFT]}
	var pad := {"chat":JOY_BUTTON_BACK,"pausar":JOY_BUTTON_START,"alto_87":JOY_BUTTON_DPAD_UP,
		"baixo_87":JOY_BUTTON_DPAD_DOWN,"esquerda":JOY_BUTTON_DPAD_LEFT,"direita":JOY_BUTTON_DPAD_RIGHT}
	for acao in teclas:
		if InputMap.has_action(acao): continue
		InputMap.add_action(acao)
		for tecla in teclas[acao]:
			var ev := InputEventKey.new()
			ev.keycode = tecla
			InputMap.action_add_event(acao,ev)
		if pad.has(acao):
			var botao := InputEventJoypadButton.new()
			botao.button_index = pad[acao]
			InputMap.action_add_event(acao,botao)
		if acao=="usar":
			# Y é o chute do treino. O gatilho esquerdo abre a bancada.
			var gatilho := InputEventJoypadMotion.new()
			gatilho.axis = JOY_AXIS_TRIGGER_LEFT
			gatilho.axis_value = 1.0
			InputMap.action_add_event(acao,gatilho)

func alternar_som() -> void:
	mudo=not mudo
	AudioServer.set_bus_mute(0,mudo)

func tocar(id: String, com_som := true) -> void:
	var audio = get_node_or_null("/root/AudioManager")
	if linha_87 and (id=="rastro" or id in SOM_SKATE):
		ar.prancha(id,heroi)
		if id=="rastro" or (id=="pop" and audio):return
	if id=="agua":
		ar.respingo(heroi.position+Vector2(heroi.sentido*6,heroi.faixa))
		return
	if id=="detonar":
		ar.emitir(heroi.impacto,"detonar")
		congelar = 4
		id = "abriu"
	if id in ["pulo","pouso","duplo","impacto"]:
		var p := heroi.position
		if id=="impacto":
			heroi.pose()
			p = heroi.impacto
			congelar = 4 if heroi.eco else 2
		ar.emitir(p,id)
	if id=="pouso": id = "passo"
	if id=="carga":
		ar.carregar(heroi)
		id = "duplo"
	if not com_som: return
	if linha_87 and id=="impacto" and audio:
		audio.play_sfx("hit_flesh")
		return
	if DisplayServer.get_name()=="headless": return
	var amostra := sons.get(id) as AudioStream
	if not amostra: return
	var volume := -11.0 if id=="passo" else -7.0
	var pitch := 1.0
	if id in SOM_SKATE:
		volume=SOM_SKATE[id]
		if id=="trucks":volume-=8.0*(1.0-1.0)
		if id=="junta":pitch=.72+minf(.46,absf(heroi.velocity.x)*.0016)
	if id=="passo": pitch = 0.85 if int(heroi.ritmo*2)%2==0 else 1.02
	if audio:
		audio.play_sample(amostra,volume,pitch,id)
		return
	var player := AudioStreamPlayer.new()
	player.stream = amostra
	player.volume_db = volume
	player.pitch_scale = pitch
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()


func repor_vista(ponto: Vector2) -> void:
	distrito.repor(ponto)

func mudar(novo: String) -> void:
	if linha_87 and distrito:distrito.roda.fechar()
	hud.soltar()
	modo = novo
	janela.atualizar()
	queue_redraw()
	heroi.pose()
	heroi.fila = 0
	hud.queue_redraw()


func _controle(_id: int, ligado: bool) -> void:
	if not ligado and modo=="jogo": mudar("pausa")


func _notification(what: int) -> void:
	if not is_node_ready(): return
	if not grava and OS.get_cmdline_user_args().has("--demo") and OS.get_cmdline_user_args().has("--ensaio"): return
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_WM_GO_BACK_REQUEST]:
		hud.soltar()
		if linha_87:
			heroi.dedos_em_uso.clear()
			Input.action_release("weapon_wheel")
			Input.action_release("attack")
			Input.action_release("alto_87")
			Input.action_release("baixo_87")
		for acao in ["esquerda","direita","correr","agachar","usar","move_left","move_right","run","up","down","jump","punch","kick","ride","cycle","dash","special"]:
			if InputMap.has_action(acao):Input.action_release(acao)
		if modo=="jogo": mudar("pausa")


func pausar() -> void:
	if modo == "jogo": mudar("pausa")
	elif modo == "pausa": mudar("jogo")

func _physics_process(dt: float) -> void:
	distrito.avancar(dt)

func morte() -> void:
	distrito.voltar()

func _draw() -> void:
	janela.apresentar(self)
