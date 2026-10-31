class_name CatalogoDeSons
extends RefCounted
## Galeria de sons (G-027): para cada ação, os candidatos (nomes de arquivo) e a escolha de
## Gabriel. O jogo toca o escolhido; até haver escolha, o primeiro em ordem de nome.

const SECAO := "escolhas"

var _candidatos := {}
var _escolhas := {}


## candidatos: {"acao": ["arquivo", ...]}
func _init(candidatos: Dictionary) -> void:
	for acao in candidatos:
		var lista: Array = candidatos[acao].duplicate()
		lista.sort()
		_candidatos[acao] = lista


## O arquivo que toca na ação ("" se ela não tem candidatos). Uma escolha de arquivo que não
## está mais entre os candidatos é ignorada.
func arquivo_de(acao: String) -> String:
	var lista: Array = _candidatos.get(acao, [])
	if _escolhas.get(acao, "") in lista:
		return _escolhas[acao]
	return lista[0] if not lista.is_empty() else ""


func candidatos(acao: String) -> Array:
	return _candidatos.get(acao, [])


func acoes() -> Array:
	var lista := _candidatos.keys()
	lista.sort()
	return lista


func escolher(acao: String, arquivo: String) -> void:
	_escolhas[acao] = arquivo


## Gabriel já escolheu um som para esta ação?
func escolhida(acao: String) -> bool:
	return _escolhas.get(acao, "") in _candidatos.get(acao, [])


func salvar_escolhas(caminho: String) -> Error:
	var arquivo := ConfigFile.new()
	for acao in _escolhas:
		arquivo.set_value(SECAO, acao, _escolhas[acao])
	return arquivo.save(caminho)


func ler_escolhas(caminho: String) -> void:
	var arquivo := ConfigFile.new()
	if arquivo.load(caminho) != OK or not arquivo.has_section(SECAO):
		return
	for acao in arquivo.get_section_keys(SECAO):
		_escolhas[acao] = str(arquivo.get_value(SECAO, acao))
