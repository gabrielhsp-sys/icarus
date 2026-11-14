extends TelaDeCeramica
## Oficina de Dédalo (docs/REWORK.md, "Fora da partida"): as melhorias permanentes, com o nível,
## o efeito e o preço em penas douradas. A regra e o arquivo são de Oficina (Partida.oficina).

var _saldo: Label
var _itens: GridContainer


func _titulo() -> String:
	return Textos.OFICINA_TITULO


func _montar(onde: VBoxContainer) -> void:
	onde.add_child(rotulo(Textos.OFICINA_FRASE, TemaDoJogo.LEGENDA))
	_saldo = rotulo("", TemaDoJogo.DESTAQUE)
	onde.add_child(_saldo)
	# duas colunas: as sete melhorias em uma coluna passavam da altura da tela (auditoria de interface)
	_itens = GridContainer.new()
	_itens.columns = 2
	_itens.add_theme_constant_override("h_separation", 12)
	_itens.add_theme_constant_override("v_separation", 8)
	onde.add_child(_itens)
	var voltar := botao(onde, Textos.VOLTAR_AO_INICIO, _voltar)
	var jogar := botao(onde, Textos.FIM_JOGAR_DE_NOVO, func() -> void: Telas.trocar_para(Telas.JOGO))
	_atualizar()
	jogar.grab_focus.call_deferred()
	voltar.focus_neighbor_top = voltar.get_path_to(_itens.get_child(_itens.get_child_count() - 1)) if _itens.get_child_count() > 0 else NodePath()


## Compra pela tela (o teste de fumaça também chama).
func comprar(id: String) -> Oficina.Resultado:
	var resultado := Partida.comprar_na_oficina(id)
	Sons.tocar("compra" if resultado == Oficina.Resultado.COMPRADA else "engenhoca_sem_alvo")
	_atualizar()
	return resultado


func _atualizar() -> void:
	_saldo.text = Textos.OFICINA_SALDO % Partida.oficina.penas_douradas
	var foco := get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	var indice_do_foco := foco.get_index() if foco != null and foco.get_parent() == _itens else -1
	for filho in _itens.get_children():
		filho.queue_free()
	for id in Oficina.MELHORIAS:
		var oficina := Partida.oficina
		var nivel := "◆".repeat(oficina.nivel(id)) + "◇".repeat(oficina.nivel_maximo(id) - oficina.nivel(id))
		var preco := oficina.preco(id)
		var texto := "%s  %s\n%s  ·  %s" % [Textos.MELHORIAS[id][0], nivel, Textos.MELHORIAS[id][1],
			Textos.OFICINA_NO_MAXIMO if preco < 0 else Textos.OFICINA_PRECO % preco]
		var novo := botao(_itens, texto, comprar.bind(id), 600.0)
		novo.add_theme_font_override("font", TemaDoJogo.FONTE_DE_TEXTO)
		novo.add_theme_font_size_override("font_size", TemaDoJogo.TEXTO)
		novo.disabled = preco < 0 or preco > oficina.penas_douradas
	if indice_do_foco >= 0:
		(func() -> void:
			var alvo := _itens.get_child(mini(indice_do_foco + Oficina.MELHORIAS.size(), _itens.get_child_count() - 1)) as Control
			if alvo != null:
				alvo.grab_focus()).call_deferred()
