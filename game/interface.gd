extends Node2D
var jogo
var toque := OS.has_feature("mobile") or OS.get_cmdline_user_args().has("--toque")
var dedos := {}
var dedo_mira := -1
var inicio_mira := Vector2.ZERO

func soltar() -> void:
	if jogo.game_hud: jogo.game_hud.release_touch()
	limpar_mira()
	for acao in dedos.values():
		if acao!="neutro": Input.action_release(acao)
	dedos.clear()
	Input.action_release("correr")


func limpar_mira() -> void:
	dedo_mira = -1
	if jogo and jogo.linha_87: jogo.heroi.mira_toque = Vector2.ZERO

func _input(e: InputEvent) -> void:
	if jogo.linha_87:
		if jogo.game_hud and jogo.game_hud.upgrade_ui.abrir_perto(e): return
		jogo.heroi.observar_entrada(e)
		if jogo.game_hud and jogo.game_hud.handle_touch(e,self): return
		if not jogo.distrito or jogo.distrito.roda.entrada(self,e) or jogo.distrito.pulso.entrada(self,e): return
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_M: jogo.alternar_som()
			KEY_H: jogo.ar.reduzido = not jogo.ar.reduzido
			KEY_F11:
				var cheia := DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if cheia else DisplayServer.WINDOW_MODE_FULLSCREEN)
	if e.is_action_pressed("pausar"):
		jogo.pausar()

func para_base(p: Vector2) -> Vector2:
	if jogo.linha_87 and toque:
		var mundo:Rect2=jogo.janela.area
		return (p-mundo.position)*Vector2(360,216)/mundo.size+Vector2(24,0)
	var r: Rect2=jogo.janela.seguro
	return (p-r.position)*Vector2(384,216)/r.size

func levantar(id: int) -> void:
	if id == dedo_mira: limpar_mira()
	if not dedos.has(id): return
	var acao: String = dedos[id]
	dedos.erase(id)
	if acao!="neutro" and not dedos.values().has(acao): Input.action_release(acao)
	if not dedos.values().has("esquerda") and not dedos.values().has("direita"): Input.action_release("correr")


func _draw() -> void:
	if jogo.distrito: jogo.distrito.pulso.pintar(self)
