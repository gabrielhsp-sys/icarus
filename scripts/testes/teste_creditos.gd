extends CasoDeTeste
## Os créditos na tela (decisão 8 de Gabriel, 2026-11-27): só o grupo e os integrantes, pela divisão
## de áreas que o grupo combinou em 2026-09-25 (G-013); músicas, sons, modelos de terceiros e as
## ilustrações saem da tela e ficam no docs/CREDITOS.md, sem perder nada.

const CREDITOS_DO_REPOSITORIO := "res://docs/CREDITOS.md"


func _texto() -> String:
	var partes := []
	for bloco: Array in CreditosDoJogo.blocos():
		partes.append(bloco[0])
		partes.append(bloco[1])
	return "\n".join(partes)


func _bloco(titulo: String) -> String:
	for bloco: Array in CreditosDoJogo.blocos():
		if bloco[0] == titulo:
			return bloco[1]
	return ""


func teste_cada_area_do_grupo_com_quem_fez() -> void:
	verdadeiro("Gabriel Henrique Silva Pereira" in _bloco("Programação") and "Guilherme Falcucci" in _bloco("Programação"), "Programação")
	verdadeiro("Danilo Firme" in _bloco("Modelos 3D") and "Luiz Augusto" in _bloco("Modelos 3D")
		and "Ícaro modelado por Guilherme Falcucci" in _bloco("Modelos 3D"), "Modelos 3D (e o Ícaro do Guilherme)")
	verdadeiro("Diogo Peixoto" in _bloco("Arte 2D (fundos e telas)") and "Gabriela Caproni" in _bloco("Arte 2D (fundos e telas)"), "Arte 2D")
	verdadeiro("Gabriel Henrique Silva Pereira" in _bloco("Efeitos sonoros e música tema"), "efeitos sonoros e música tema")
	var titulo: Array = CreditosDoJogo.blocos()[0]
	verdadeiro(titulo[0] == "Icarus — um jogo do grupo" and "Computação Gráfica" in titulo[1], "o título e a disciplina")
	igual(CreditosDoJogo.LINHA_FINAL, "Créditos completos de músicas, sons e ilustrações no repositório.", "a linha final")


func teste_na_tela_nada_de_terceiros_nem_papel_fora_da_divisao() -> void:
	var texto := _texto() + "\n" + CreditosDoJogo.LINHA_FINAL
	for fora in ["Kenney", "Freesound", "Gemini", "CC-BY", "CC0", "Kevin MacLeod", "Natanael Gama", "design", "interface"]:
		verdadeiro(not (fora in texto), "a tela não cita %s" % fora)
	igual(CreditosDoJogo.blocos().size(), 5, "o título e as 4 áreas, nada além")


func teste_os_creditos_tecnicos_continuam_no_repositorio() -> void:
	var arquivo := FileAccess.open(CREDITOS_DO_REPOSITORIO, FileAccess.READ)
	verdadeiro(arquivo != null, "docs/CREDITOS.md abre")
	if arquivo == null:
		return
	var texto := arquivo.get_as_text()
	for nome in ["Guilherme Falcucci", "Kenney", "Mini Dungeon", "Particle Pack", "Input Prompts", "Natanael Gama",
			"Juan Pablo del Peral", "Freesound", "Gemini", "Kevin MacLeod", "nene", "Godot 4.7.2"]:
		verdadeiro(nome in texto, "docs/CREDITOS.md cita %s" % nome)
	# 2026-12-02 (decisão 1 do fechamento): só a candidata 1 de cada trilha ficou no jogo
	for saiu in ["Five Armies", "The Fall of Arcana", "Dreams Become Real", "Eternal Hope"]:
		verdadeiro(not saiu in texto, "docs/CREDITOS.md não cita mais \"%s\", que saiu do jogo" % saiu)
	for linha: String in CreditosDoJogo.sons_com_atribuicao():
		var titulo := linha.get_slice("\"", 1)
		verdadeiro(titulo in texto, "docs/CREDITOS.md cita o som CC-BY \"%s\"" % titulo)
