class_name ComoJogar
extends JanelaDeCeramica
## A tela "Como jogar" (decisão I de 2026-11-16), aberta pela tela inicial e pela pausa: os controles
## e o jogo em quadros curtos, um ícone (tecla, mouse ou desenho de cerâmica) e uma linha cada.
## Quem nunca jogou entende pelo desenho; a frase só confirma.


static func abrir(onde: Node) -> ComoJogar:
	var janela := ComoJogar.new()
	janela.montar(Textos.COMO_JOGAR)
	janela._preencher()
	onde.add_child(janela)
	return janela


func _preencher() -> void:
	var colunas := HBoxContainer.new()
	colunas.add_theme_constant_override("separation", 48)
	conteudo.add_child(colunas)
	colunas.add_child(_coluna(Textos.COMO_JOGAR_CONTROLES, Textos.COMO_JOGAR_LINHAS_DOS_CONTROLES, true))
	colunas.add_child(_coluna(Textos.COMO_JOGAR_O_JOGO, Textos.COMO_JOGAR_LINHAS_DO_JOGO, false))


func _coluna(titulo: String, linhas: Array, sao_teclas: bool) -> VBoxContainer:
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 8)
	var rotulo := Label.new()
	rotulo.text = titulo
	rotulo.theme_type_variation = &"TintaDeTitulo"
	rotulo.add_theme_font_size_override("font_size", TemaDoJogo.DESTAQUE)
	coluna.add_child(rotulo)
	for par: Array in linhas:
		var icones: Array = IconesDeEntrada.da_acao(par[0]) if sao_teclas else [par[0]]
		coluna.add_child(JanelaDeCeramica.linha_com_icones(icones, par[1], 56.0, par[0] in IconesDeEntrada.SEGURAR, par[0] in IconesDeEntrada.DOBRAR))
	return coluna
