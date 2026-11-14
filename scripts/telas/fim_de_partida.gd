extends TelaDeCeramica
## Tela de fim de partida (docs/REWORK.md, "Fora da partida"; substitui a tela preta com reinício
## de G-020): até onde Ícaro chegou, o recorde, as penas douradas ganhas e as conquistas novas; e a
## escolha entre jogar de novo, ir à Oficina de Dédalo ou voltar ao menu.

var jogar_de_novo: Button


func _titulo() -> String:
	return Textos.FIM_TITULO


func _altura_do_fundo() -> float:
	return clampf(Partida.placar.altura_maxima(), 0.0, Ajustes.ALTURA_DO_CEU)


func _montar(onde: VBoxContainer) -> void:
	var altura := roundi(Partida.placar.altura_maxima())
	onde.add_child(rotulo(Textos.FIM_ALTURA % [altura, Cenarios.NOMES[Cenarios.indice(altura, Ajustes.ALTURA_DO_CEU)]] if not Partida.chegou_ao_chefe
		else Textos.FIM_NO_CHEFE, TemaDoJogo.DESTAQUE))
	if Ajustes.RECORDE:
		onde.add_child(rotulo(Textos.NOVO_RECORDE if Partida.ultima_altura_foi_recorde else Textos.RECORDE_NA_TELA_INICIAL % roundi(Partida.recorde.melhor_altura)))
	var penas := rotulo(Textos.FIM_PENAS_DOURADAS % [Partida.penas_douradas_da_partida, Partida.oficina.penas_douradas])
	onde.add_child(penas)
	for id in Partida.conquistas_da_partida:
		var conquista := Conquistas.de(id)
		onde.add_child(rotulo(Textos.FIM_CONQUISTA % [conquista["nome"], conquista["penas"]], TemaDoJogo.LEGENDA))
	var botoes := VBoxContainer.new()
	botoes.add_theme_constant_override("separation", 12)
	onde.add_child(botoes)
	jogar_de_novo = botao(botoes, Textos.FIM_JOGAR_DE_NOVO, func() -> void: Telas.trocar_para(Telas.JOGO))
	botao(botoes, Textos.OFICINA_TITULO, func() -> void: Telas.trocar_para(Telas.OFICINA))
	botao(botoes, Textos.VOLTAR_AO_INICIO, _voltar)
	jogar_de_novo.grab_focus.call_deferred()
