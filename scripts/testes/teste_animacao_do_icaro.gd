extends CasoDeTeste
## Qual clipe do modelo de Ícaro toca (G-027): no chão, Parado ou Andar; no ar, Subindo ou
## Caindo pela velocidade vertical; planando, Planar.
## clipe(no_chao, velocidade_lateral, velocidade_vertical, planando)


func teste_no_chao_parado_toca_parado() -> void:
	igual(AnimacaoDoIcaro.clipe(true, 0.0, 0.0, false), "Parado", "parado na plataforma")
	igual(AnimacaoDoIcaro.clipe(true, 0.1, 0.0, false), "Parado", "freando, quase parado")


func teste_no_chao_andando_toca_andar() -> void:
	igual(AnimacaoDoIcaro.clipe(true, 5.0, 0.0, false), "Andar", "andando para a direita")
	igual(AnimacaoDoIcaro.clipe(true, -2.0, 0.0, false), "Andar", "andando para a esquerda")


func teste_no_ar_subindo_toca_subindo() -> void:
	igual(AnimacaoDoIcaro.clipe(false, 0.0, 9.0, false), "Subindo", "logo depois do pulo")
	igual(AnimacaoDoIcaro.clipe(false, 5.0, 0.01, false), "Subindo", "quase no topo, andando")


func teste_no_ar_parado_ou_caindo_toca_caindo() -> void:
	igual(AnimacaoDoIcaro.clipe(false, 0.0, 0.0, false), "Caindo", "no topo do pulo")
	igual(AnimacaoDoIcaro.clipe(false, 3.0, -20.0, false), "Caindo", "caindo rápido")


func teste_planando_toca_planar() -> void:
	igual(AnimacaoDoIcaro.clipe(false, 0.0, -1.8, true), "Planar", "planando")
	igual(AnimacaoDoIcaro.clipe(false, 5.0, -1.0, true), "Planar", "planando e indo para o lado")
