class_name Reliquias
extends RefCounted
## Relíquias de Dédalo (G-028, docs/REWORK.md): uma na Cidade, uma na Subida e uma nas Nuvens. A
## achada fica guardada entre partidas (user://reliquias.cfg), aparece no HUD e no menu inicial e
## não volta ao caminho. Com as 3, o final secreto (etapa 3).

const TODAS := ["cidade", "subida", "nuvens"]   ## na ordem das fases 1, 2 e 3
const CAMINHO_PADRAO := "user://reliquias.cfg"
const SECAO := "reliquias"

var _achadas: Array = []


## Guarda a relíquia; devolve false se ela já estava guardada (ou não existe).
func achar(id: String) -> bool:
	if not id in TODAS or id in _achadas:
		return false
	_achadas.append(id)
	return true


func tem(id: String) -> bool:
	return id in _achadas


func quantas() -> int:
	return _achadas.size()


func guardadas() -> Array:
	return _achadas.duplicate()


## Menu de teste: esquece todas.
func zerar() -> void:
	_achadas.clear()


func salvar(caminho: String) -> Error:
	var arquivo := ConfigFile.new()
	for id in TODAS:
		arquivo.set_value(SECAO, id, id in _achadas)
	return arquivo.save(caminho)


static func ler(caminho: String) -> Reliquias:
	var reliquias := Reliquias.new()
	var arquivo := ConfigFile.new()
	if arquivo.load(caminho) != OK:
		return reliquias
	for id in TODAS:
		if arquivo.get_value(SECAO, id, false):
			reliquias.achar(id)
	return reliquias
