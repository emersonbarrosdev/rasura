extends Button
## O botão é uma única área de toque. Os textos são Labels editáveis na cena.
const I := preload("res://game/simbolos_87.gd")
const F := preload("res://assets/fontes/Jersey10-Regular.ttf")

var item: Dictionary
var indice := 0
var loja := false
var nivel := 0
var legenda := ""
var destaque := false

func _ready() -> void:
    for estilo in ["normal","hover","pressed","focus"]:
        add_theme_stylebox_override(estilo,StyleBoxEmpty.new())

func preparar(dados: Dictionary, ordem: int, compra: bool, quantidade: int, rodape: String) -> void:
    item = dados
    indice = ordem
    loja = compra
    nivel = quantidade
    legenda = rodape
    _rotulo($TitleLabel,item.title.to_upper(),13,45,15)
    _rotulo($DescLabel,item.desc,11,59,23)
    queue_redraw()

func _rotulo(label: Label, valor: String, tam: int, y: int, altura: int) -> void:
    var largura := custom_minimum_size.x-4
    for linha in valor.split("\n"):
        while tam>8 and F.get_string_size(linha,HORIZONTAL_ALIGNMENT_LEFT,-1,tam).x>largura: tam -= 1
    label.add_theme_font_size_override("font_size",tam)
    label.add_theme_constant_override("line_spacing",-1)
    label.text = valor
    label.position = Vector2(2,y)
    label.size = Vector2(largura,altura)

func destacar(ativo: bool) -> void:
    destaque = ativo
    pivot_offset = custom_minimum_size*0.5
    scale = Vector2.ONE*(1.06 if ativo else 0.96)
    modulate = Color.WHITE if ativo else Color(0.65,0.65,0.7)
    queue_redraw()

func _texto(p: Vector2, s: String, tam: int, tinta: Color, largura := 350) -> void:
    while tam>8 and F.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,tam).x>largura: tam -= 1
    draw_string(F,(p-Vector2(largura*0.5,0)).round(),s,HORIZONTAL_ALIGNMENT_CENTER,largura,tam,tinta)

func _placa(r: Rect2, tinta: Color) -> void:
    draw_rect(Rect2(r.position+Vector2(2,0),r.size-Vector2(4,0)),tinta)
    draw_rect(Rect2(r.position+Vector2(0,2),r.size-Vector2(0,4)),tinta)

func _icone(id: String, p: Vector2) -> void:
    if id not in ["vida","reparo"]:
        I.pintar(self,id,p-Vector2(14,14),28)
        return
    var grade := ["..rr...rr..",".rwwr.rrrr.","rwwrrrrrrrr","rwrrrrrrrrr","rrrrrrrrrrr",".rrrrrrrrs.","..rrrrrrs..","...rrrrs...","....rrs....",".....s....."] if id=="vida" else ["......aw.a.",".....aw..aa",".....aw...a",".....aawwaa","....waaaaa.","...waaa....","..waaa.....",".waa.......","waa........","aa........."]
    for y in grade.size():
        for x in grade[y].length():
            var pixel: String = grade[y][x]
            if pixel!=".": draw_rect(Rect2(p+Vector2(x*2-11,y*2-10),Vector2(2,2)),I.PALETA[pixel])


func _draw() -> void:
    if item.is_empty(): return
    var r := Rect2(Vector2.ZERO,size)
    var p := Vector2(roundf(size.x*0.5),0)
    var cor := I.LUME if loja else I.ROSA
    var borda := cor if destaque else Color("8a495e")
    _placa(r.grow(1),borda)
    _placa(r,Color("341926") if destaque else Color("221420"))
    draw_rect(Rect2(2,0,size.x-4,2),borda)
    _texto(Vector2(11,14),"0%d"%(indice+1),11,cor)
    for k in 3:
        var tinta := cor if not loja or k<nivel else Color("73404b")
        draw_rect(Rect2(size.x-21+6*k,7,4,5),tinta)
    draw_circle(p+Vector2(0,26),18,I.CARVAO)
    _icone(item.icon,p+Vector2(0,26))
    if destaque: _placa(Rect2(p+Vector2(-38,85),Vector2(76,13)),cor)
    _texto(p+Vector2(0,95),legenda,11,I.CARVAO if destaque else I.OSSO,80)
