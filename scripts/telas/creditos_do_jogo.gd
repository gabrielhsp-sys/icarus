class_name CreditosDoJogo
extends RefCounted
## O texto dos créditos dentro do jogo (os dois finais usam), com o que está em
## docs/CREDITOS.md: quem fez, os assets de terceiros e, por obrigação da licença, cada som
## CC-BY com título, autor e licença, lidos de assets/audio/sons/fontes.cfg (a mesma fonte da
## galeria). Ninguém é creditado pelo que não fez.

const FONTES_DOS_SONS := "res://assets/audio/sons/fontes.cfg"


## Os blocos dos créditos, em ordem: [título, texto].
static func blocos() -> Array:
	var lista := [
		["Icarus", "Um jogo de Gabriel Henrique Silva Pereira:\ndesign, programação, modelos, interface e música tema"],
		["Ícaro", "Modelo de Guilherme Falcucci"],
		["Ilustrações", "Ilustrações das cutscenes geradas com Gemini (Google) a partir de prompts de Gabriel"],
		["Começo", "O jogo nasceu como trabalho de grupo da disciplina de Computação Gráfica,\ncom Danilo, Luiz, Diogo, Gabriela, Gabriel e Guilherme Falcucci"],
		["Modelos e efeitos de terceiros", "Kenney (CC0): Mini Dungeon (guarda e baú),\nParticle Pack (o medalhão das conquistas),\nInput Prompts (as teclas A, D, Q, E e o mouse)"],
		["Fontes", "Cinzel, de Natanael Gama (SIL OFL 1.1)\nAlegreya Sans, de Juan Pablo del Peral e Huerta Tipográfica (SIL OFL 1.1)"],
	]
	var cc0 := autores_dos_sons_cc0()
	if not cc0.is_empty():   # todos, como em docs/CREDITOS.md (2026-11-17: "tudo de CREDITOS.md")
		lista.append(["Sons (Freesound.org, CC0 1.0)", ", ".join(cc0)])
	var cc_by := sons_com_atribuicao()
	if not cc_by.is_empty():
		lista.append(["Sons com atribuição (CC-BY)", "\n".join(cc_by)])
	lista.append(["Feito com", "Godot 4.7.2 e Blender\nComputação Gráfica, UNIFAL-MG"])
	return lista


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


## Monta os créditos dentro de `rolo` (um VBoxContainer), com os tamanhos do tema.
## Os textos têm contorno de figura negra: rolam sobre o céu, sem painel por trás (2026-11-16).
static func montar(rolo: Container, cor_do_titulo := Paleta.DOURADO_CLARO) -> void:
	for bloco: Array in blocos():
		var titulo := Label.new()
		titulo.add_theme_color_override("font_outline_color", Paleta.FIGURA_NEGRA)
		titulo.add_theme_constant_override("outline_size", TemaDoJogo.CONTORNO_DO_TEXTO)
		titulo.text = bloco[0]
		titulo.theme_type_variation = &"Titulo"
		titulo.add_theme_font_size_override("font_size", TemaDoJogo.SUBTITULO)
		titulo.add_theme_color_override("font_color", cor_do_titulo)
		titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		titulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # sem quebra, o título alargava o rolo e cortava o texto
		rolo.add_child(titulo)
		var texto := Label.new()
		texto.add_theme_color_override("font_outline_color", Paleta.FIGURA_NEGRA)
		texto.add_theme_constant_override("outline_size", TemaDoJogo.CONTORNO_DO_TEXTO)
		texto.text = bloco[1]
		texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rolo.add_child(texto)
