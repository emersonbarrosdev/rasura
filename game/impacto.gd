extends Node2D
## Uma sequência por efeito. O pivô da faísca acompanha o contato de cada desenho.
const IMPACTO := preload("res://assets/impactos/ruptura.png")
const FOGO := preload("res://assets/impactos/fusao.png")
const CENTROS := [Vector2(248,260),Vector2(138,259),Vector2(165,256),Vector2(180,265),Vector2(209,254),Vector2(219,256)]
var calor := false
var via:=false
var instante := 0.0
var duracao := 0.24
var raio := 50.0
var lado := 1


func iniciar(p: Vector2, fogo: bool, forte: bool, sentido: int) -> void:
	position = p
	lado = sentido
	calor = fogo
	duracao = (0.43 if fogo else 0.33) if forte else 0.21
	raio = (110 if fogo else 98) if forte else (45 if fogo else 51)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 2
	queue_redraw()


func avancar(dt: float) -> void:
	instante += dt
	if instante>=duracao:
		hide()
		queue_free()
	else: queue_redraw()


func _draw() -> void:
	var t := instante/duracao
	var i := 0 if t<0.09 else 1 if t<0.24 else 2 if t<0.40 else 3 if t<0.58 else 4 if t<0.78 else 5
	# Estilhaços em escada. A luz nasce no primeiro quadro de contato.
	var claro:=Color("fff3c2") if calor else Color("e7ffdf")
	var meio:=Color("ff7334") if calor else Color("8cff68")
	if via:
		meio=Color("ff413e")
		claro=Color("fff6d8")
	for k in 9:
		var angulo:=k*TAU/9+0.11
		var v:=Vector2.from_angle(angulo)*Vector2(lado,0.74)
		var dist:=raio*(0.07+t*(0.43+0.08*(k%3)))
		for n in (4 if i<3 else 2):
			var p:Vector2=(v*(dist-n*2)).round()
			draw_rect(Rect2(p,Vector2.ONE*(2 if i<4 else 1)),claro if n==0 else meio)
	if via and i<=2:
		for k in 5:
			var direcao:=Vector2.from_angle(k*TAU/5-0.1)*Vector2(lado,.74)
			var fim:=direcao*(12+k%2*7+i*2)
			draw_line(fim*.25,fim,meio,3)
			draw_line(fim*.17,fim*.82,claro,1.5)
	if i<=1:
		for k in 3:
			draw_rect(Rect2(-9+k*3,-1-k*2,18-k*6,2+k*4),claro)
	var centro: Vector2 = Vector2(256,256) if calor else CENTROS[i]
	var tamanho := raio*(0.67+0.19*t)
	draw_set_transform(Vector2.ZERO,0,Vector2(lado,1)*tamanho/512.0)
	draw_texture_rect_region(FOGO if calor else IMPACTO,Rect2(-centro,Vector2(512,512)),Rect2((i%3)*512,floori(i/3.0)*512,512,512),Color(1,1,1,1-smoothstep(0.65,1,t)))
