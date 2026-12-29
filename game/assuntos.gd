extends RefCounted
## Só o mundo oferece assuntos. O relógio pode adiar ou descartar uma fala.
const REACOES := {
 "livro":[1,"Era pra minha irmã dormir. Eu que acordei em 1987."],
 "cartao":[5,"Minha irmã vai querer essa pra coleção dela."],
 "cidade":[2,"1987? Meu relógio vai pedir demissão."],
 "ponte":[2,"Até o trem daqui anda nas nuvens."],
 "flor":[3,"Outra lasca da página!"],
 "saida":[4,"A página tá dobrando sozinha. Aponta pro trem!"]
}
var fila:Array[Dictionary]=[]
var vistos:Dictionary={}
var silencio:=0.0
var sossego:=0.0
var exibindo:=0.0
var atual:=""
var ditas:Array[String]=[]

func notar(id:String) -> void:
 if vistos.has(id) or not REACOES.has(id): return
 vistos[id]=true
 fila.append({"id":id,"peso":REACOES[id][0],"prazo":3.6})
 fila.sort_custom(func(a,b):return a.peso>b.peso)
 if fila.size()>2: fila.pop_back()

func decidir(dt:float,perigo:bool,repouso:bool) -> String:
 silencio=maxf(0,silencio-dt)
 exibindo=maxf(0,exibindo-dt)
 for i in range(fila.size()-1,-1,-1):
  fila[i].prazo-=dt
  if fila[i].prazo<=0: fila.remove_at(i)
 if perigo:
  exibindo=0
  sossego=0
  atual=""
  return ""
 sossego=sossego+dt if repouso else 0.0
 if exibindo<=0: atual=""
 if fila.is_empty() or ditas.size()>=2 or silencio>0 or sossego<0.48: return ""
 var id:String=fila.front().id
 fila.clear()
 atual=REACOES[id][1]
 ditas.append(id)
 silencio=14.0
 exibindo=3.15
 sossego=0
 return atual
