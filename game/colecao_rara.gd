extends RefCounted
## Arquivo separado da retomada, para que recomeçar a fase preserve as fitas.
var perfil: Node

func usar_perfil(save_manager: Node) -> void:
    perfil = save_manager
    ids = perfil.collected_tapes
    arquivo = ""

var arquivo := ""
var ids: Array[String] = []
var leitura_ok := true

func tem(id: String) -> bool:
    return id in ids

func carregar(caminho: String) -> void:
    perfil = null
    arquivo = caminho
    ids = []
    leitura_ok = true
    if arquivo.is_empty() or not FileAccess.file_exists(arquivo): return
    var cfg := ConfigFile.new()
    leitura_ok = cfg.load(arquivo)==OK and cfg.get_value("colecao","versao",0)==1
    if not leitura_ok: return
    for item in cfg.get_section_keys("raros") if cfg.has_section("raros") else []:
        if cfg.get_value("raros",item,false)==true: ids.append(item)

func coletar(id: String) -> bool:
    if perfil: return perfil.register_tape(id,3)
    if not id.is_valid_identifier() or tem(id) or not leitura_ok: return false
    if not arquivo.is_empty():
        var cfg := ConfigFile.new()
        cfg.set_value("colecao","versao",1)
        for valor in ids: cfg.set_value("raros",valor,true)
        cfg.set_value("raros",id,true)
        var temp := arquivo+".tmp"
        if cfg.save(temp)!=OK or DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(arquivo))!=OK:
            push_warning("Não foi possível guardar a fita. A coleta continua disponível.")
            return false
    ids.append(id)
    return true
