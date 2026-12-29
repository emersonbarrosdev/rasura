extends RefCounted
## Custos por nível. O perfil e as transações pertencem ao SaveManager.
const ITENS := [
    {"id":"bonus_hp","title":"Fôlego extra","icon":"vida","desc":"+1 de vida máxima\npor nível.","precos":[2,4,6]},
    {"id":"bonus_skate","title":"Shape duplo","icon":"prancha","desc":"+20 de resistência\npor nível.","precos":[3,5,7]},
    {"id":"emergency_repair","title":"Oficina de bolso","icon":"reparo","desc":"+1 reparo automático\npor tentativa.","precos":[4,6,8]},
]

static func preco(id: String, nivel: int) -> int:
    for item in ITENS:
        if item.id==id and nivel>=0 and nivel<item.precos.size(): return item.precos[nivel]
    return 0
