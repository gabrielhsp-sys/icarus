extends CasoDeTeste
## Qual animação do modelo de Ícaro toca: subindo ou caindo, pela velocidade vertical.


func teste_subindo_toca_a_animacao_de_subida() -> void:
	igual(AnimacaoDoIcaro.clipe(12.0), "Subindo", "logo depois do salto")
	igual(AnimacaoDoIcaro.clipe(0.01), "Subindo", "quase no topo do salto")


func teste_parado_ou_caindo_toca_a_animacao_de_queda() -> void:
	igual(AnimacaoDoIcaro.clipe(0.0), "Caindo", "no topo do salto, parado no ar")
	igual(AnimacaoDoIcaro.clipe(-0.01), "Caindo", "começando a cair")
	igual(AnimacaoDoIcaro.clipe(-20.0), "Caindo", "caindo rápido")
