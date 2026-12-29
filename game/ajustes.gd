extends Resource

# Enquadramento em avaliação. A interface mantém os 384 × 216 lógicos.
const LARGURA := 672.0
const METADE := LARGURA/2
const ALTURA := LARGURA*9/16
const CENTRO_Y := 111.0
const ADIANTE := 36.0
const SUBIDA := 32.0
const TOPO := CENTRO_Y-ALTURA/2-SUBIDA
const ALTURA_FUNDO := ALTURA+SUBIDA
const ZOOM := Vector2.ONE*(384.0/LARGURA)

@export var buffer_golpe := 0.16
# Distância entre dois contatos do mesmo calcanhar, em unidades de mundo.
const PASSO := 60.0
const CORRIDA := 86.0
@export var andar := 100.0
@export var correr := 172.0
@export var aceleracao := 1450.0
@export var gravidade := 950.0
@export var salto := 290.0
@export var segundo := 245.0
@export var tolerancia := 0.12
@export var antecipacao := 0.14
@export var esquiva := 270.0
@export var aviso := 0.45
@export var recuperacao := 0.55


static func enquadrar(p: Vector2, inicio: float, fim: float) -> Vector2:
	# O piso permanece estável nos pulos comuns. Abrir espaço sobre as plataformas altas.
	var elevar := clampf((90.0-p.y)*0.8,0,SUBIDA)
	return Vector2(clampf(p.x+ADIANTE,inicio+METADE,fim-METADE),CENTRO_Y-elevar)


# Margens nativas do Camera2D. A posição do nó é o alvo e o centro efetivo
# é a origem de HUD, chuva e paralaxe. A lupa e o chefe têm enquadramento próprio.
const FOLGA_X := 52.0
const FOLGA_Y := 62.0

static func fixar(camera: Camera2D, centro: Vector2) -> void:
	camera.drag_horizontal_enabled = false
	camera.drag_vertical_enabled = false
	camera.position = centro
	camera.force_update_scroll()
	camera.reset_smoothing()

static func seguir(camera: Camera2D, p: Vector2, inicio: float, fim: float) -> void:
	camera.drag_left_margin = FOLGA_X/METADE
	camera.drag_right_margin = FOLGA_X/METADE
	camera.drag_top_margin = FOLGA_Y/(ALTURA/2.0)
	camera.drag_bottom_margin = 0.0
	camera.drag_horizontal_enabled = true
	camera.drag_vertical_enabled = true
	camera.position = Vector2(
		clampf(p.x+ADIANTE,inicio+METADE-FOLGA_X,fim-METADE+FOLGA_X),
		CENTRO_Y+clampf(p.y-160,-SUBIDA-FOLGA_Y,0.0))
	camera.force_update_scroll()

static func acompanhar(camera: Camera2D, alvo: Vector2, dt: float) -> void:
	var centro := camera.get_screen_center_position()
	fixar(camera,centro.lerp(alvo,1.0-exp(-dt*12)))
