extends RefCounted
## Legenda única de 14 x 14. O ponto é transparente, a primeira linha é o topo.
const CARVAO:=Color("130e18")
const VINHO:=Color("502437")
const ROSA:=Color("ff426e")
const LUME:=Color("ff9360")
const OSSO:=Color("ffe8d0")
const ACO:=Color("b68b91")
const PALETA:={".":Color.TRANSPARENT,"x":CARVAO,"s":VINHO,"r":ROSA,"a":LUME,"w":OSSO,"m":ACO}
const ARMAS:={0:"inglesa",2:"ioio",4:"prancha",5:"taco",6:"scanner"}
const GRADE:={
 "ioio":[
 "...........www",
 ".........ww...",
 ".......ww.....",
 "......w..rrrr.",
 ".....w.rrwwwrr",
 "...ww.rw....ar",
 "..w...rw.rr.ar",
 ".wwww.rw....ar",
 "wwrrwwwrraaar.",
 "wr..rrw.rrrr..",
 "wr.wwrw.......",
 "wr...rw.......",
 ".wwwww........",
 ".............."],
 "taco":[
 "...........ww.",
 "..........wwwa",
 ".........wwwra",
 "........wwwaa.",
 ".......wwwaa..",
 "......wwraa...",
 "......wwaa....",
 ".....wwa......",
 "....ww........",
 "...rr.........",
 "w.rr..........",
 "wwr...........",
 ".ww...........",
 "..w..........."],
 "inglesa":[
 "..............",
 ".ww..ww..ww...",
 "waawwaawwaaww.",
 "wxxwwxxwwxxwaw",
 "waawwaawwaawxw",
 ".aaaaaaaaaaaww",
 "..rrr....rrra.",
 "...r......rr..",
 "..rr......rr..",
 "..raaaaaaaar..",
 "..rwwwwwwwwr..",
 "...rrrrrrrr...",
 "..............",
 ".............."],
 "scanner":[
 "..............",
 "wwww......wwww",
 "w............w",
 "w.....rr.....w",
 "....rr..rr....",
 "...r..ww..r...",
 ".aaaarwwraaaa.",
 "...r..ww..r...",
 "....rr..rr....",
 "w.....rr.....w",
 "w............w",
 "wwww......wwww",
 "..............",
 ".............."],
 "prancha":[
 "..............","..............","..............","............ww",
 "...........wwr",".........wwwr.",".......wwwrs..",".....wwwrs.ma.",
 "..wwwwrs..aww.","w..wrs.....as.","wwwrs.........",
 ".rr..ma.......","....aww.......",".....as......."],
 "elo":[
 "..............","........wwww..",".......ww..ww.","......ww....w.",
 "......w..r..w.","......m.rr.ww.","....ww.rr.ww..","...ww.rr.ms...",
 "..ww.rr.m.....","..w..r..w.....","..w....ww.....","..ww..ww......",
 "...wwww.......",".............."],
 "tenis":[
  "..............","...www........","..wwwwm.......","..rrrraa......",
  "..rrrrawa.....","..rrrrrawa....","..rrrraaaaaa..","..rssrrrrrrra.",
  "..wrrrrrrrrrw.",".wwwwwwwwwwww.",".mmmmmmmmmmm..","..............",
  "..............",".............."],
 "punho":[
 "..............",".....ww.......","..ww.wm.ww....","..wm.wm.wm.ww.",
 "..wm.am.am.wm.","..aa.am.am.am.",".....sssssssm.",".wwwrrrrrrram.",
 ".waarrssssram.",".wmsrrrsrras..","..rssssrrrs...","...wwwwwww....",
 "...rrrrrrr....",".............."],
 "album":[
 "..............","....mmmmmmmm..","....m......m..","..wwwwwwww.m..",
 "..warrrrrw.m..","..wrrrawrw.m..","..wrrwwrrw.m..","..wrwwwrrw.m..",
 "..wrrwrrrw.m..","..wrawrrrw.m..","..wrrrrrrw.m..","..wwwwwwww....",
 "..............",".............."],
 "estrela":[
 "......w.......","......w.......","..a...ww...a..","...a..ww..a...",
 "....rwwwrr....","....rwwwr.....","awrwwwwwwwrraw","..rrrwwwrr....",
 "....rwwwrr....","...a..ww.ra...","..a...ww..a...","......w.......",
 "......a.......",".............."],
 "garra":[
 "..............","...rr.........","..rrr.........",".rrr.....rr...",
 ".rra....arrr..",".arw..ww..rra.",".ar..rw...waa.","..arrw...wwra.",
 "..sarrrawrrs..","...saarrrrs...","...rsaaaars...","....srrrrs....",
 ".....ssss.....",".............."]
}
static var atlas:ImageTexture
static var celulas:={}

static func preparar() -> void:
 if atlas:return
 var imagen:=Image.create(GRADE.size()*16,16,false,Image.FORMAT_RGBA8)
 for id in GRADE:
  var inicio:=celulas.size()*16+1
  var linhas:Array=GRADE[id]
  assert(linhas.size()==14)
  for y in 14:
   assert(linhas[y].length()==14,id+" "+str(y))
   for x in 14:imagen.set_pixel(inicio+x,1+y,PALETA[linhas[y][x]])
  celulas[id]=Rect2(inicio,1,14,14)
 atlas=ImageTexture.create_from_image(imagen)

static func pintar(no:CanvasItem,id:String,p:Vector2,tam:float) -> void:
 preparar()
 no.draw_texture_rect_region(atlas,Rect2(p,Vector2.ONE*tam),celulas[id])
