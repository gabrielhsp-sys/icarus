extends TelaDeCeramica
## As conquistas (docs/REWORK.md, "Fora da partida"): as ganhas em preto, as que faltam apagadas,
## com quantas penas douradas cada uma dá.


func _titulo() -> String:
	return Textos.CONQUISTAS_TITULO


func _montar(onde: VBoxContainer) -> void:
	onde.add_child(rotulo(Textos.CONQUISTAS_CONTAGEM % [Partida.conquistas.quantas(), Conquistas.LISTA.size()], TemaDoJogo.DESTAQUE))
	var grade := GridContainer.new()
	grade.columns = 2
	grade.add_theme_constant_override("h_separation", 34)
	grade.add_theme_constant_override("v_separation", 6)
	onde.add_child(grade)
	for conquista: Dictionary in Conquistas.LISTA:
		var ganha := Partida.conquistas.tem(conquista["id"])
		var linha := rotulo("%s %s  ·  %d penas douradas\n%s" % ["◆" if ganha else "◇", conquista["nome"], conquista["penas"], conquista["descricao"]], TemaDoJogo.LEGENDA)
		linha.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		linha.custom_minimum_size = Vector2(560, 0)
		linha.modulate.a = 1.0 if ganha else 0.55
		grade.add_child(linha)
	botao(onde, Textos.VOLTAR_AO_INICIO, _voltar).grab_focus.call_deferred()
