class_name JanelaDeOpcoes
extends JanelaDeCeramica
## As opções na tela inicial (decisões I, J e K): o mesmo PainelDeOpcoes da pausa, numa janela.

var painel: PainelDeOpcoes


static func abrir(onde: Node) -> JanelaDeOpcoes:
	var janela := JanelaDeOpcoes.new()
	janela.montar(Textos.OPCOES)
	janela.painel = PainelDeOpcoes.new()
	janela.conteudo.add_child(janela.painel)
	onde.add_child(janela)
	return janela
