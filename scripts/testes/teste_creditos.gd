extends CasoDeTeste
## Os créditos dentro do jogo (os dois finais) creditam tudo o que docs/CREDITOS.md credita
## (polimento de 2026-11-16: os packs novos de arte). A lista abaixo é a de docs/CREDITOS.md.

func _texto() -> String:
	var partes := []
	for bloco: Array in CreditosDoJogo.blocos():
		partes.append(bloco[0])
		partes.append(bloco[1])
	return "\n".join(partes)


func teste_os_creditos_tem_cada_autor_e_pack_de_terceiros() -> void:
	var texto := _texto()
	for nome in ["Guilherme Falcucci", "Kenney", "Mini Dungeon", "Platformer Kit", "Nature Kit", "Retro Fantasy Kit",
			"Particle Pack", "Quaternius", "Animal Pack Vol.2", "Animated Monster Pack", "Natanael Gama",
			"Juan Pablo del Peral", "Freesound"]:
		verdadeiro(nome in texto, "os créditos citam %s" % nome)


func teste_os_sons_cc_by_aparecem_com_autor_e_licenca() -> void:
	var cc_by := CreditosDoJogo.sons_com_atribuicao()
	verdadeiro(not cc_by.is_empty(), "há sons CC-BY")
	var texto := _texto()
	for linha: String in cc_by:
		verdadeiro(linha in texto and "CC-BY" in linha, "crédito: %s" % linha)
