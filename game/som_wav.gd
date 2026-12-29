extends RefCounted
## O jogo pode continuar em silêncio se uma importação estiver incompleta.
## A auditoria de pré-exportação exige o catálogo completo.
static func carregar(id: String, repetir := false) -> AudioStreamWAV:
    var caminho := "res://assets/sons/" + id + ".wav"
    if not ResourceLoader.exists(caminho):
        return null
    var faixa := load(caminho) as AudioStreamWAV
    if not faixa or faixa.get_length() <= 0:
        return null
    if repetir:
        faixa.loop_mode = AudioStreamWAV.LOOP_FORWARD
        faixa.loop_end = roundi(faixa.get_length() * faixa.mix_rate)
    return faixa
