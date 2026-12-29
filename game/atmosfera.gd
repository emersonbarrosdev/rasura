extends Node2D
## Clima reutilizável. Mesmas coordenadas lógicas no PC e no toque.
const Vista := preload("res://game/ajustes.gd")
# Orçamentos por apresentação, sem tocar nos tempos da física.
var reduzido := OS.get_cmdline_user_args().has("--reduzido")
var movel := OS.has_feature("mobile") or OS.get_cmdline_user_args().has("--toque")
const G_EFEITO := 260.0
var anel := 0.0
var coleta := Vector2.ZERO
var cor_coleta := Color("87ffcd")
var rajada := 0.0
func coletar(p: Vector2,id: String) -> void:
	coleta=p
	anel=0.48
	cor_coleta=Color("fff5ad") if id=="relogio" else Color("82ffcf")
	for i in (3 if reduzido else 9):
		var v:=Vector2.from_angle(i*2.4)*38.0
		particulas.append({"p":p,"v":v+Vector2(0,-24),"t":0.34,"cor":cor_coleta})

const POEIRA := int(Vista.LARGURA*Vista.ALTURA_FUNDO/7900.0)
enum Clima { MANHA, CHUVA, NOITE }
@export var clima := Clima.MANHA
var jogo
var particulas: Array[Dictionary] = []
var ondas: Array[Dictionary] = []
var tempo := 0.0
var chuva := 1.0
var luz := 0.0
const Impacto := preload("res://game/impacto.gd")
var vento := RandomNumberGenerator.new()


func _ready() -> void:
	vento.seed = 1994
	z_index = 10


var sem_faiscas:=OS.get_cmdline_user_args().has("--sem-faiscas")

func carregar(h: CharacterBody2D) -> void:
	if sem_faiscas:return
	# Do pulso para dentro, antes do primeiro contato. O acerto abre o leque inverso.
	var foco := h.position+Vector2(8*h.sentido,-24+h.faixa)
	for k in range(0,12,3 if reduzido else 1):
		var raio := Vector2.from_angle(TAU*k/12+0.31)*Vector2(27,17)
		var cor := Color("ff9756") if h.corrente else Color("9dffb7")
		particulas.append({"p":foco+raio,"v":-raio*8.0,"t":0.125,"cor":cor,"carga":true})

func respingo(p:Vector2) -> void:
	if reduzido or sem_faiscas:return
	if jogo.linha_87:ondas.append({"p":p.round(),"tempo":0.0,"raio":9.0})
	for i in 5:
		var v:=Vector2(vento.randf_range(-39,39),vento.randf_range(-37,-13))
		particulas.append({"p":p,"v":v,"t":.14,"cor":Color("aae9ffbd")})

func prancha(id:String,h) -> void:
	if reduzido or sem_faiscas or id=="junta":return
	var forca:float=1.0 if id=="trucks" else .52
	if not h.piso_molhado:return
	var contato:Vector2=h.position+Vector2(0,h.faixa)
	var lados:=[-1,1] if id=="trucks" else [-1]
	var quantidade:=2 if id=="rastro" else 6
	for lado in lados:
		var dir:int=h.sentido*lado
		var base:=contato+Vector2(dir*9,-1)
		if id!="rastro":
			ondas.append({"p":base,"tempo":0.0,"raio":lerpf(9,19,forca)})
		if id in ["trucks","derrapar"]:continue # As gotas saem de Pegadas.
		for i in quantidade:
			var corso:=vento.randf_range(25,105)*dir
			var altura:float=vento.randf_range(14,65)*forca
			if id=="rastro":
				altura*=.48
				corso-=h.sentido*40
			var cor:=Color("b3deed") if i%3==0 else Color("74aec8")
			particulas.append({"p":base,"v":Vector2(corso,-altura),"t":.09 if id=="rastro" else .13+forca*.085,"cor":cor,"pista":true})

func emitir(p: Vector2, id: String) -> void:
	if jogo.linha_87:p.y+=jogo.heroi.faixa
	if jogo.linha_87 and not reduzido and not sem_faiscas and id in ["pulo","pouso"]:
		ondas.append({"p":p.round(),"tempo":0.0,"raio":19.0 if id=="pouso" else 14.0})
	if jogo.linha_87 and id=="pouso":return
	var golpe := id in ["impacto","detonar","luva"]
	if golpe and sem_faiscas:return
	var fogo: bool = golpe and (jogo.heroi.corrente or id in ["detonar","luva"])
	var cor := (Color("ff6c32") if fogo else Color("c1ff98")) if golpe else Color("abbcc8")
	for i in (4 if reduzido else 12 if golpe else 10 if id=="pouso" else 7):
		var v := Vector2(vento.randf_range(-68,68),vento.randf_range(-62,-10))
		if golpe: v *= 1.7
		elif id=="pouso":
			v.x *= 1.55
			v.y *= 0.6
		particulas.append({"p":p,"v":v,"t":vento.randf_range(0.14,0.34),"cor":cor})
	if golpe:
		var especial: bool = id=="detonar" or (id=="impacto" and jogo.heroi.eco and not fogo)
		var fx := Impacto.new()
		fx.via=jogo.linha_87
		add_child(fx)
		fx.iniciar(p,fogo,especial,jogo.heroi.sentido)
		luz = 0.055 if especial else 0.0


func avancar(dt: float) -> void:
	tempo += dt
	for fx in get_children(): fx.avancar(dt)
	var x: float = jogo.heroi.position.x
	if OS.get_cmdline_user_args().has("--noite"): clima = Clima.NOITE
	elif OS.get_cmdline_user_args().has("--chuva") or x>445: clima = Clima.CHUVA
	else: clima = Clima.MANHA
	chuva = move_toward(chuva,0.0 if clima==Clima.NOITE else 1.0,dt)
	anel=maxf(0,anel-dt)
	rajada+=dt*(48.0+12.0*sin(tempo*1.15)+5.0*sin(tempo*3.21))
	luz = maxf(0,luz-dt)
	for i in range(ondas.size()-1,-1,-1):
		ondas[i].tempo+=dt
		if ondas[i].tempo>=.26:ondas.remove_at(i)
	for i in range(particulas.size()-1,-1,-1):
		var item := particulas[i]
		item.p += item.v*dt
		if not item.has("carga"): item.v.y += dt*G_EFEITO
		item.t -= dt
		if item.t<=0: particulas.remove_at(i)
	queue_redraw()


func _draw() -> void:
	var inicio: float = jogo.camera.get_screen_center_position().x-Vista.METADE
	if clima==Clima.NOITE:
		draw_rect(Rect2(inicio,Vista.TOPO,Vista.LARGURA,Vista.ALTURA_FUNDO),Color("08144d75"))
	if chuva>0 and not jogo.linha_87:
		var quantidade:=92 if reduzido else 360 if movel else 620
		for i in quantidade:
			var frente:=i%5==0
			var x:=inicio+fposmod(i*113.83-rajada*(1.55 if frente else 0.88)-inicio*0.32,Vista.LARGURA+16)
			var y:=fposmod(i*83.2+tempo*((262 if frente else 163)+i%43),Vista.ALTURA_FUNDO+24)+Vista.TOPO
			if (x>852 and x<1730) or (x>1756 and x<1948): continue
			if absf(x-jogo.heroi.position.x)<23 and absf(y-jogo.heroi.position.y+24)<34: continue
			var p:=Vector2(x,y).floor()
			var cauda:=Vector2(-4,15+i%6) if frente else Vector2(-2,6+i%5)
			draw_line(p,p+cauda,Color(0.87,0.97,1,chuva*(0.43 if frente else 0.19)),1.05 if frente else 0.73)
		for t in jogo.mapa.TRECHOS:
			var base: int=t[0]*16
			if base>inicio+Vista.LARGURA or base+t[2]*16<inicio: continue
			for k in range(0,t[2],3 if reduzido else 1):
				var x: int=base+k*16
				if (x>850 and x<1730) or (x>1756 and x<1948): continue
				var piso: float=t[1]*16
				var fase:=fposmod(tempo*2.6+k*0.37,1)
				var brilho:=0.14+0.11*sin(tempo*2.0+k*8)
				draw_rect(Rect2(x+1,piso+1,12,1.5),Color(.65,.92,1,brilho))
				if k%3==0: draw_rect(Rect2(x+5,piso+4,9,1),Color(.94,.78,.51,brilho))
				if fase<0.65 and not reduzido:
					var centro:=Vector2(x+4+int(tempo*2.6+k*0.37)%7,piso-1)
					draw_rect(Rect2(centro-Vector2(6*fase,0),Vector2(12*fase,1)),Color(.75,.92,1,.69-fase))
					for lado in [-1,1]:
						var respingo:=centro+Vector2(lado*6*fase,-11*fase*(.65-fase))
						draw_rect(Rect2(respingo.floor(),Vector2(1,1)),Color("c3e8f7"))
	if anel>0:
		var t:=1-anel/0.48
		var p:=coleta.lerp(jogo.heroi.position+Vector2(0,-25),smoothstep(0.0,0.75,t))
		draw_arc(p,7+15*t,0.22,TAU-0.22,14,Color(cor_coleta,1-t),1.4)
		if not reduzido:
			for k in 4:
				var v:=Vector2.from_angle(k*PI/2+t*0.6)
				draw_line(p+v*(3+t*16),p+v*(11+t*15),Color(cor_coleta,1-t),1.7)
	# Duas meias-ondas em degraus. As gotas se separam da superfície antes de cair.
	for onda in ondas:
		var t:float=onda.tempo/.26
		var raio:float=onda.raio
		var x:=roundf(raio*(1-pow(1-t,2)))
		var tinta:=Color(.66,.95,.94,.82*(1-t))
		for lado in [-1,1]:
			var base:Vector2=onda.p+Vector2(x*lado,0)
			for i in 3:
				var px:=base+Vector2((i*2-3)*lado,-1 if i==1 else 0)
				draw_rect(Rect2(px,Vector2(2,1)),tinta)
			if t<.76:
				var gota:=base+Vector2(roundf(6*t*lado),roundf(-raio*.32*sin(PI*t/.76)))
				draw_rect(Rect2(gota,Vector2(1,2)),tinta)
	for d in particulas:
		if d.has("pista"):
			draw_rect(Rect2(d.p.round(),Vector2(1,2)),Color(d.cor,minf(.76,d.t*9)))
		elif jogo.linha_87:
			draw_rect(Rect2(d.p.round(),Vector2(2,2) if d.t>.15 else Vector2.ONE),d.cor)
		else:draw_line(d.p,d.p-d.v*0.031,d.cor,1.3)
