class_name CreditosDoJogo
extends RefCounted
## Os créditos na tela (decisão 8 de Gabriel, 2026-11-27): só o grupo e os integrantes, pela divisão de
## áreas que o grupo combinou em 2026-09-25 (G-013). Músicas, sons, modelos de terceiros, fontes e
## as ilustrações ficam no docs/CREDITOS.md (a linha final aponta para lá). Os sons e as trilhas com
## autor e licença também estão em assets/audio/sons/fontes.cfg (a galeria do F1 mostra).

const FONTES_DOS_SONS := "res://assets/audio/sons/fontes.cfg"
const LINHA_FINAL := "Créditos completos de músicas, sons e ilustrações no repositório."


## Os blocos dos créditos, em ordem: [título, texto]. O primeiro é o título do jogo.
static func blocos() -> Array:
	return [
		["Icarus — um jogo do grupo", "Computação Gráfica · UNIFAL-MG"],
		["Programação", "Gabriel Henrique Silva Pereira\nGuilherme Falcucci"],
		["Modelos 3D", "Danilo Firme\nLuiz Augusto\nÍcaro modelado por Guilherme Falcucci"],
		["Arte 2D (fundos e telas)", "Diogo Peixoto\nGabriela Caproni"],
		["Efeitos sonoros e música tema", "Gabriel Henrique Silva Pereira"],
	]


## Os autores dos sons CC0 (Freesound), em ordem, sem repetir.
static func autores_dos_sons_cc0() -> Array:
	var arquivo := ConfigFile.new()
	var autores := []
	if arquivo.load(FONTES_DOS_SONS) != OK:
		return autores
	for secao in arquivo.get_sections():
		var autor := str(arquivo.get_value(secao, "autor", ""))
		if str(arquivo.get_value(secao, "licenca", "")).begins_with("CC0") and autor != "" and not autor in autores:
			autores.append(autor)
	autores.sort_custom(func(a: String, b: String) -> bool: return a.naturalnocasecmp_to(b) < 0)
	return autores


## "Título, de autor (licença)", um por som CC-BY, sem repetir.
static func sons_com_atribuicao() -> Array:
	var arquivo := ConfigFile.new()
	var linhas := []
	if arquivo.load(FONTES_DOS_SONS) != OK:
		return linhas
	for secao in arquivo.get_sections():
		var licenca := str(arquivo.get_value(secao, "licenca", ""))
		if not licenca.begins_with("CC-BY"):
			continue
		var linha := "\"%s\", de %s (%s)" % [arquivo.get_value(secao, "titulo", secao), arquivo.get_value(secao, "autor", "?"), licenca]
		if not linha in linhas:
			linhas.append(linha)
	linhas.sort()
	return linhas


## Monta os créditos dentro de `coluna` (um VBoxContainer): o nome do jogo em TITULO, cada área em
## DESTAQUE com os nomes em TEXTO, as áreas separadas (auditoria de interface de 2026-11-28: o nome do
## jogo tinha o peso das áreas, e os blocos ficavam colados).
static func montar(coluna: VBoxContainer) -> void:
	coluna.add_theme_constant_override("separation", 28)
	var blocos_ := blocos()
	for i in blocos_.size():
		var bloco: Array = blocos_[i]
		var grupo := VBoxContainer.new()
		grupo.add_theme_constant_override("separation", 2)
		grupo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var titulo := Label.new()
		titulo.text = bloco[0]
		titulo.theme_type_variation = &"Titulo"
		titulo.add_theme_font_override("font", TemaDoJogo.FONTE_DE_TITULO)
		titulo.add_theme_font_size_override("font_size", TemaDoJogo.TITULO if i == 0 else TemaDoJogo.DESTAQUE)
		titulo.add_theme_color_override("font_color", Paleta.DOURADO_CLARO)
		titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		grupo.add_child(titulo)
		var texto := Label.new()
		texto.text = bloco[1]
		texto.add_theme_font_size_override("font_size", TemaDoJogo.TEXTO)
		texto.add_theme_color_override("font_color", Paleta.CREME)
		texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		grupo.add_child(texto)
		coluna.add_child(grupo)
