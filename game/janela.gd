extends SubViewport
## O painel e o jogo são irmãos na tela. A câmera só conhece a parte jogável.
const Vista := preload("res://game/ajustes.gd")
const BASE := Rect2(0,0,384,216)
const LATERAL := 92
const ABA := 24
var jogo
var area := BASE
var seguro := BASE
var avancou := 0.0
var margem := 0
var anterior := Vector2i.ZERO
var abrir := false

func _ready() -> void:
 disable_3d=false
 handle_input_locally=false
 gui_disable_input=true
 canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
 render_target_update_mode=SubViewport.UPDATE_ALWAYS
 size_2d_override_stretch=true
 get_parent().get_viewport().size_changed.connect(atualizar)
 atualizar()

func atualizar() -> void:
 var raiz: Viewport=get_parent().get_viewport()
 var fator := raiz.get_final_transform().get_scale().abs()
 seguro=BASE
 if OS.has_feature("mobile"):
  var recorte:=Rect2(DisplayServer.get_display_safe_area())
  var trecho:=BASE.intersection(raiz.get_screen_transform().affine_inverse()*recorte)
  if trecho.size.x>=310 and trecho.size.y>=180:
   seguro=Rect2(trecho.position.ceil(),trecho.end.floor()-trecho.position.ceil())
 configurar(seguro,fator)

func configurar(util: Rect2, fator: Vector2) -> void:
 seguro=util
 margem=0
 area=Rect2(util.position+Vector2(margem,0),util.size-Vector2(margem,0))
 var logico:=Vector2i(area.size)
 var fisico:=Vector2i((area.size*fator).round()).max(logico)
 if fisico!=size or logico!=size_2d_override:
  size= fisico
  size_2d_override=logico
 jogo.queue_redraw()

func metade() -> float:
 return area.size.x/(2.0*jogo.camera.zoom.x)

func origem() -> float:
 return jogo.camera.get_screen_center_position().x-metade()

func projetar(p: Vector2) -> Vector2:
 return (p-jogo.camera.get_screen_center_position())*jogo.camera.zoom+area.get_center()

func apresentar(no: Node2D) -> void:
 if DisplayServer.get_name()=="headless": return
 var destino:=area
 var origem_px:=Rect2(Vector2.ZERO,Vector2(size))
 if jogo.modo in ["chat","contato","ano","ajuda"] and margem<LATERAL:
  # Pausado no celular. Recortar o espaço extra à esquerda preservando o ator.
  var tira: float=LATERAL-margem
  var corte:=clampf(projetar(jogo.heroi.position).x-area.position.x-(area.size.x-tira)*0.5,0,tira)
  destino.position.x+=tira
  destino.size.x-=tira
  origem_px.position.x=corte*size.x/area.size.x
  origem_px.size.x=destino.size.x*size.x/area.size.x
 no.draw_texture_rect_region(get_texture(),destino,origem_px)
