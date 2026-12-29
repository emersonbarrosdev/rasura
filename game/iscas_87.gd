extends RefCounted
## Três famílias de isca. Mesmo peixe, silhuetas e paletas de ataque distintas.
enum Tipo { ECO, ARCO, BRASA }
const PALETAS:=[
 [Color("09716a"),Color("46e8b0"),Color("e5fff2")],
 [Color("b83978"),Color("ff70ae"),Color("fff2e6")],
 [Color("c33138"),Color("ff8336"),Color("fff1ac")]]
const PONTOS:=[
 ["...1....","..121...","..2321..",".12332..",".12332..","..1232..","...12...","....1..."],
 ["....221.","...232..","..232...","..23321.","...132..","...22...","..21....",".1......"],
 ["....1...","...12...","...121..",".1.221..",".122321.",".123321.","..2332..","...22..."]]
static var atlas:ImageTexture

static func preparar() -> void:
 if atlas:return
 var pixels:=Image.create(24,8,false,Image.FORMAT_RGBA8)
 for tipo in 3:
  for y in 8:
   for x in 8:
    var cor:=int(PONTOS[tipo][y][x])
    if cor:pixels.set_pixel(8*tipo+x,y,PALETAS[tipo][cor-1])
 atlas=ImageTexture.create_from_image(pixels)

static func marca(no:Node2D,tipo:int,p:Vector2,tamanho:float,op:float) -> void:
 var lado:=Vector2.ONE*tamanho
 no.draw_texture_rect_region(atlas,Rect2((p-lado*.5).round(),lado),Rect2(tipo*8,0,8,8),Color(1.,1.,1.,op))

static func mostrar(peixe,tipo:int,reduzido:bool) -> void:
 preparar()
 var frente:=Vector2(peixe.sentido,0.)
 var aviso:bool=peixe.estado=="aviso"
 var acao:bool=peixe.estado=="bote"
 var t:float=peixe.idade
 var cores:Array=PALETAS[tipo]
 var isca:=frente*14.+Vector2(0,-6)
 if peixe.estado in ["ferido","queda"]:return
 if aviso:
  var carga:=clampf(peixe.tempo/.60,0.,1.)
  marca(peixe,tipo,isca,7.+carga*4.,1.)
  for k in 4:
   var eixo:=Vector2.RIGHT.rotated(k*PI/2.)
   var p:=isca+eixo*(12.-5.*carga)
   peixe.draw_line(p.round(),(p+eixo*3).round(),cores[2],1.35)
 if reduzido:return
 # As partículas de antecipação ficam junto da isca. Só a bola e o bote têm dano.
 var n:=5 if aviso or acao else 2
 for i in n:
  var fase:=fposmod(t*(2.9 if acao else 1.26)+i/float(n),1.)
  var p:Vector2
  if aviso:
   p=isca+Vector2.RIGHT.rotated(i*2.4+t)*lerpf(18.,4.,fase)
  else:
   p=-frente*(12.+fase*(27. if acao else 13.))
   p.y=sin(fase*5.+i*2.)*3.-fase*(12. if tipo!=Tipo.ARCO else 4.)
  marca(peixe,tipo,p,5. if aviso or acao else 4.,1.-fase*.78)

static func projetil(peixe,bola:Vector2) -> void:
 var dir:=signf(peixe.velocidade.x)
 for n in range(5,0,-1):
  marca(peixe,Tipo.BRASA,bola-Vector2(dir*(n*3+2),sin(n+peixe.idade*20.)*2.),10.-n,1.-n*.12)
 peixe.draw_rect(Rect2(bola.round()-Vector2(5,4),Vector2(10,8)),Color("e33429"))
 marca(peixe,Tipo.BRASA,bola,14.,1.)
