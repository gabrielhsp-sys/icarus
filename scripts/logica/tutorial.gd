class_name Tutorial
extends RefCounted
## O que o tutorial já ensinou (docs/REWORK.md, Tutorial dentro do jogo). Cada lição tem um nome
## ("dash", "asas", "planar", "fio", "engenhoca", "altar"; "sombra" só na batalha do chefe, G-030); aparece até Ícaro usar a
## mecânica e fica guardada num arquivo do computador de quem joga (user://tutorial.cfg, na
## mesma pasta do recorde). Ajustes.REFAZER_TUTORIAL = true ensina tudo de novo.

const CAMINHO_PADRAO := "user://tutorial.cfg"
const SECAO := "tutorial"

var _aprendidas := {}


func precisa_ensinar(licao: String) -> bool:
	return not _aprendidas.has(licao)


func aprendeu(licao: String) -> void:
	_aprendidas[licao] = true


func salvar(caminho := CAMINHO_PADRAO) -> Error:
	var arquivo := ConfigFile.new()
	arquivo.set_value(SECAO, "aprendidas", _aprendidas.keys())
	return arquivo.save(caminho)


## refazer = true ignora o arquivo e ensina tudo de novo.
static func ler(caminho := CAMINHO_PADRAO, refazer := false) -> Tutorial:
	var tutorial := Tutorial.new()
	var arquivo := ConfigFile.new()
	if refazer or arquivo.load(caminho) != OK:
		return tutorial
	for licao in arquivo.get_value(SECAO, "aprendidas", []):
		tutorial.aprendeu(licao)
	return tutorial
