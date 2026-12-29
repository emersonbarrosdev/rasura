extends RefCounted
## Um ciclo tem dois contatos. A física e o gerador usam o mesmo avanço por apoio.
const HZ:=60.
const ESCALA:=.30
const ANDAR:=168.
const CORRER:=240.
const NORMAL:=24
const RAPIDO:=20
const ASSENTAR:=8
const PERFIL:=NORMAL+RAPIDO+ASSENTAR
const COLUNAS:=8
const SUBIDA:=1320.
const QUEDA:=1.64
const SALTO:=343.
const DUPLO:=291.

static func regiao(n:int) -> Rect2:
 return Rect2(n%COLUNAS*256,n/COLUNAS*192,256,192)

static func aplicar(cfg:Resource) -> void:
 cfg.andar=ANDAR
 cfg.correr=CORRER
 cfg.aceleracao=5400.
 cfg.gravidade=SUBIDA
 cfg.salto=SALTO
 cfg.segundo=DUPLO
 cfg.esquiva=318.
